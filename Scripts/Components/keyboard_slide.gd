extends Node
class_name KeyboardSlide
## Slides a whole CanvasLayer up while the phone's on-screen keyboard would
## cover the focused text field. Works for any text field on that layer.
##
## From your code: nothing to call. Put a LineEdit or TextEdit in any menu and it
## is covered. To try it on desktop, set Preview Keyboard Height in the Inspector.

#region For your code

## Layer to slide, with every menu on it.
@export var layer: CanvasLayer
## Space kept visible below the field. The default also fits a button under it.
@export var clearance: float = 112.0
## Space kept between the field and the top of the screen.
@export var top_margin: float = 24.0
## Slide speed, in menu units per second.
@export var slide_speed: float = 2400.0
## Pretend keyboard height for trying this on desktop, in menu units. Phones ignore it.
@export var preview_keyboard_height: float = 0.0


## How far up to move so the field clears the keyboard. 0 if it isn't covered.
## [param field] is the text field's rectangle before any slide, [param view_height] the
## screen height, and [param space_below] and [param space_above] the gaps to keep around
## the field. All in menu units.
static func get_slide(field: Rect2, view_height: float, keyboard_height: float, space_below: float, space_above: float) -> float:
	if keyboard_height <= 0.0:
		return 0.0
	var covered := field.end.y + space_below - (view_height - keyboard_height)
	var highest := maxf(field.position.y - space_above, 0.0)
	return clampf(covered, 0.0, highest)

#endregion

#region Internal

# In the web build, lines up the phone's text box and measures its keyboard.
@onready var _web_text_field := WebTextField.new()


func _process(delta: float) -> void:
	_web_text_field.update(get_viewport().gui_get_focus_owner())
	
	# Moving a button under a held finger would cancel the tap.
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		return
	layer.offset.y = move_toward(layer.offset.y, -_get_target_slide(), slide_speed * delta)


func _get_target_slide() -> float:
	var field := get_viewport().gui_get_focus_owner()
	if not (field is LineEdit or field is TextEdit) or not field.is_visible_in_tree():
		return 0.0
	var view_height := get_viewport().get_visible_rect().size.y
	return get_slide(field.get_global_rect(), view_height, _get_keyboard_height(), clearance, top_margin)


func _get_keyboard_height() -> float:
	var screen_height := 0.0
	if OS.has_feature("web"):
		screen_height = _web_text_field.get_keyboard_height()
	elif OS.has_feature("mobile"):
		screen_height = DisplayServer.virtual_keyboard_get_height()
	else:
		return preview_keyboard_height
	# The system reports screen pixels, the menus use scaled units.
	return screen_height / get_viewport().get_final_transform().get_scale().y

#endregion
