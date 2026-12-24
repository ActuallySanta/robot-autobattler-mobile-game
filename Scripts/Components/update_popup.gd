extends ColorRect
class_name UpdatePopup
## A popup that says a newer build is out and asks whether to update.
##
## From your code:
##     update_popup.update_confirmed.connect(web_updater.start_update)
##     update_popup.show_builds("ab12cd3", "ef45ab6")
##
## The wording is set in the scene. In the Builds label, {current} and {latest} are replaced.

#region For your code

## The player pressed Update. The popup has already closed.
signal update_confirmed


## Opens the popup. [param current_build] is the build running now, and
## [param latest_build] is the one on the website.
func show_builds(current_build: String, latest_build: String) -> void:
	_builds_label.text = _builds_template.format({"current": current_build, "latest": latest_build})
	show()

#endregion

#region Internal

@onready var _builds_label: Label = $Center/Panel/Content/Builds
# The text set in the scene, kept so it can be filled in again next time.
@onready var _builds_template: String = _builds_label.text


func _on_update_button_pressed() -> void:
	hide()
	update_confirmed.emit()

#endregion
