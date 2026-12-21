extends Label
class_name BuildInfoLabel
## Shows which build of the game is running, like "Build ab12cd3 · 2026-12-20 20:55 UTC".
## It lets a phone show whether it's on the latest web build or an old cached one.
##
## From your code:
##     var build_name := BuildInfoLabel.get_build_name()     # "ab12cd3 · 2026-12-20 20:55 UTC"
##
## The words around the name come from the label's text in the scene. "{build}" is replaced.
## The deploy workflow (.github/workflows/deploy-web.yml) writes the name into build_info.txt.
## Git ignores that file, so running from the editor shows "Build dev".

#region For your code

## Returns the commit and date this build was made from, or "dev" when not running a deployed build.
static func get_build_name() -> String:
	if not FileAccess.file_exists(BUILD_INFO_PATH): return DEV_BUILD_NAME
	
	var build_name := FileAccess.get_file_as_string(BUILD_INFO_PATH).strip_edges()
	return build_name if build_name else DEV_BUILD_NAME

#endregion

#region Internal

# A plain text file has no UID, so this has to be a path. The Web export preset includes it.
const BUILD_INFO_PATH : String = "res://build_info.txt"
# Shown when there is no build_info.txt.
const DEV_BUILD_NAME : String = "dev"


func _ready() -> void:
	text = text.format({"build": get_build_name()})

#endregion
