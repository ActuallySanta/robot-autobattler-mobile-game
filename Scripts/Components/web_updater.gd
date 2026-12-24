extends Node
class_name WebUpdater
## Finds out whether the website has a newer build than the one running, and switches to it.
##
## From your code:
##     web_updater.update_starting.connect(save_game)     # runs before the page reloads
##     web_updater.check_finished.connect(_on_check_finished)
##     web_updater.check_for_update()
##     web_updater.start_update()                         # after UPDATE_AVAILABLE
##
## Why it's needed: phones keep the web build in two caches, the service worker's and the browser's own,
## and an ordinary page reload can keep running the old copy from either one.
## The deploy workflow (.github/workflows/deploy-web.yml) publishes build_info.txt next to the game,
## and the check compares it with the copy inside this build.

#region For your code

## What [method check_for_update] found.
enum CheckResult {
	UP_TO_DATE, ## The website has this same build.
	UPDATE_AVAILABLE, ## The website has a different build, so a newer one.
	NOT_WEB, ## The game isn't running in a browser, so there is nothing to update.
	FAILED, ## The website didn't answer, for example because the phone is offline.
}

## [method check_for_update] is done. [param latest_build] is the website's build name,
## or empty when [param result] is NOT_WEB or FAILED.
signal check_finished(result: CheckResult, latest_build: String)
## An update is about to start, and the page will reload once it's downloaded. Save the player's progress here.
signal update_starting
## The update couldn't be downloaded. The current build keeps running.
signal update_failed


## Asks the website which build it has. The answer arrives through [signal check_finished].
## Does nothing if a check is already running.
func check_for_update() -> void:
	if _is_checking: return

	if not OS.has_feature("web"):
		check_finished.emit(CheckResult.NOT_WEB, "")
		return

	_is_checking = true
	if _request.request(_get_latest_build_url()) != OK:
		_finish_check(CheckResult.FAILED, "")


## Emits [signal update_starting], downloads the newest build and reloads the page into it.
## Emits [signal update_failed] instead of reloading if the download fails.
## Does nothing outside the web version or while an update is already running.
func start_update() -> void:
	if not OS.has_feature("web") or _is_updating: return
	
	_is_updating = true
	update_starting.emit()
	JavaScriptBridge.eval(UPDATE_SCRIPT % UPDATE_TIMEOUT_MILLISECONDS)

#endregion

#region Internal

# How long the download may take before it counts as failed. Long, because the build is about 30 MB.
const UPDATE_TIMEOUT_MILLISECONDS : int = 180000
# Published by the deploy workflow next to index.html. The time added to the end
# makes every address new, so no cache can answer with an old copy.
const LATEST_BUILD_URL_SCRIPT : String = "new URL('build_info.txt?t=' + Date.now(), window.location.href).href"
# Deletes this game's service worker caches, downloads every file again and reloads the page.
# Only caches holding this page's own index.js are touched, because other games on the same
# website keep theirs in the same place. "reload" skips the browser's own cache and refreshes it.
# Without that, the old index.pck would be stored again as if it were the new build.
const UPDATE_SCRIPT : String = """
(async () => {
	try {
		const files = new Set(['index.html', 'index.js', 'index.wasm', 'index.pck'].map((file) => new URL(file, location.href).href));
		files.add(location.href.split('#')[0]);
		if (window.caches) {
			for (const name of await caches.keys()) {
				const cache = await caches.open(name);
				if (!await cache.match('index.js')) continue;
				for (const request of await cache.keys()) files.add(request.url);
				await caches.delete(name);
			}
		}
		const signal = AbortSignal.timeout(%d);
		await Promise.all([...files].map(async (file) => {
			const response = await fetch(file, {cache: 'reload', signal});
			if (!response.ok) throw new Error(file + ' answered ' + response.status);
			await response.arrayBuffer();
		}));
		location.reload();
	} catch (error) {
		console.error('Update failed:', error);
		window.onWebUpdateFailed();
	}
})();
"""
const HTTP_OK : int = 200

# Its timeout, set in the scene, is how long a check waits for the website.
@onready var _request: HTTPRequest = $Request

var _is_checking : bool = false
var _is_updating : bool = false
# Kept in a variable, because JavaScript can only call it while something here holds on to it.
var _update_failed_callback: JavaScriptObject


func _ready() -> void:
	if OS.has_feature("web"):
		_update_failed_callback = JavaScriptBridge.create_callback(_on_update_failed)
		JavaScriptBridge.get_interface("window").onWebUpdateFailed = _update_failed_callback


# Called by UPDATE_SCRIPT. JavaScript always passes its arguments as one array.
func _on_update_failed(_arguments: Array) -> void:
	_is_updating = false
	update_failed.emit()


func _get_latest_build_url() -> String:
	return str(JavaScriptBridge.eval(LATEST_BUILD_URL_SCRIPT))


func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var latest_build := body.get_string_from_utf8().strip_edges()
	if result != HTTPRequest.RESULT_SUCCESS or response_code != HTTP_OK or not latest_build:
		_finish_check(CheckResult.FAILED, "")
	elif latest_build == BuildInfoLabel.get_build_name():
		_finish_check(CheckResult.UP_TO_DATE, latest_build)
	else:
		_finish_check(CheckResult.UPDATE_AVAILABLE, latest_build)


func _finish_check(result: CheckResult, latest_build: String) -> void:
	_is_checking = false
	check_finished.emit(result, latest_build)

#endregion
