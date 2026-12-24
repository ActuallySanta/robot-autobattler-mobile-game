extends Control
class_name SettingsMenu
## The settings screen. Shows which build is running and lets the player update to a newer one.
##
## From your code:
##     settings_menu.web_updater.update_starting.connect(save_game)     # before an update reloads the page
##
## Back is connected in game.tscn. The messages are set in the Inspector.

#region For your code

## The player pressed Back.
signal back_pressed

@export_group("Update Messages")
## The button's text while the website is being asked.
@export var checking_text: String
## Shown when this is the newest build.
@export_multiline var up_to_date_text: String
## Shown when the website didn't answer.
@export_multiline var check_failed_text: String
## Shown outside the web version, which can't update itself.
@export_multiline var not_web_text: String
## Shown from pressing Update until the page reloads.
@export_multiline var updating_text: String
## Shown when the update couldn't be downloaded.
@export_multiline var update_failed_text: String

## Does the checking and updating. Connect to its [signal WebUpdater.update_starting] to save first.
@onready var web_updater: WebUpdater = $WebUpdater

#endregion

#region Internal

@onready var _update_button: Button = $Margin/Content/Options/UpdateButton
# The text set in the scene, put back after a check.
@onready var _update_button_text: String = _update_button.text
@onready var _status_label: Label = $Margin/Content/Options/Status
@onready var _update_popup: UpdatePopup = $UpdatePopup


func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)
	_status_label.text = ""


# Clears the last answer when the screen closes. While a check or an update runs, the button is off
# and the message stays.
func _on_visibility_changed() -> void:
	if is_visible_in_tree() or _update_button.disabled: return

	_status_label.text = ""
	_update_popup.hide.call_deferred()


func _on_update_button_pressed() -> void:
	_status_label.text = ""
	_update_button.disabled = true
	_update_button.text = checking_text
	web_updater.check_for_update()


func _on_web_updater_check_finished(result: WebUpdater.CheckResult, latest_build: String) -> void:
	_update_button.disabled = false
	_update_button.text = _update_button_text
	# The player may have left the screen while the website was being asked.
	if not is_visible_in_tree(): return

	match result:
		WebUpdater.CheckResult.UP_TO_DATE:
			_status_label.text = up_to_date_text
		WebUpdater.CheckResult.UPDATE_AVAILABLE:
			_update_popup.show_builds(BuildInfoLabel.get_build_name(), latest_build)
		WebUpdater.CheckResult.NOT_WEB:
			_status_label.text = not_web_text
		WebUpdater.CheckResult.FAILED:
			_status_label.text = check_failed_text


func _on_update_popup_update_confirmed() -> void:
	_update_button.disabled = true
	_status_label.text = updating_text
	web_updater.start_update()


func _on_web_updater_update_failed() -> void:
	_update_button.disabled = false
	_status_label.text = update_failed_text


func _on_back_button_pressed() -> void:
	back_pressed.emit()

#endregion
