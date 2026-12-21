extends RefCounted
class_name WebTextField
## Makes text fields work like normal phone text fields in the web build.
##
## Godot's web keyboard types into an invisible text box as big as the screen, so the phone draws
## its cursor in the middle, and selecting or dragging the space bar does nothing in the game.
## This puts that box exactly over the LineEdit being edited and lets the phone draw the text.
##
## From your code: nothing to call. KeyboardSlide runs it for every LineEdit in the game.
## Another node could run it like this:
##     var web_text_field := WebTextField.new()     # in a variable, so it stays alive
##     func _process(_delta): web_text_field.update(get_viewport().gui_get_focus_owner())
##
## Does nothing outside the web build, or on a device without a touchscreen.

#region For your code

## Keeps the phone's text box over [param focused_control]. Call it every frame with the control
## that has focus. Anything but a LineEdit (or null) is ignored.
## Once the player closes the keyboard, this releases the field's focus, which ends the editing.
func update(focused_control: Control) -> void:
	if not _browser_box: return
	
	if _is_box_open and focused_control is LineEdit:
		_cover(focused_control)
		_browser_box.holdStill()
	elif not _is_box_open and _covered_field:
		_uncover()


## How much of the bottom of the game the phone's keyboard covers, in screen pixels like
## DisplayServer.virtual_keyboard_get_height(). 0 while it's closed, and outside the web build.
func get_keyboard_height() -> float:
	return _browser_box.getKeyboardHeight() if _browser_box and _is_box_open else 0.0

#endregion

#region Internal

# The LineEdit's own text and cursor, hidden while the phone draws them.
const HIDDEN_COLORS : Array[StringName] = [
	&"font_color", &"font_selected_color", &"caret_color", &"selection_color",
]
const CSS_ALIGNMENTS : Dictionary[HorizontalAlignment, String] = {
	HORIZONTAL_ALIGNMENT_LEFT: "left",
	HORIZONTAL_ALIGNMENT_CENTER: "center",
	HORIZONTAL_ALIGNMENT_RIGHT: "right",
	HORIZONTAL_ALIGNMENT_FILL: "left",
}
# Godot adds its text box right before the canvas (library_godot_display.js, GodotDisplayVK).
# It resets the box's size each time the keyboard opens, so place() runs on every focus.
# Below 16 px, iPhones zoom the page in when a field gets focus.
# iPhones also scroll the page to a field the keyboard would cover, and go too far. KeyboardSlide
# moves the menu instead, so the box starts at the top, where there is nothing to scroll to, and
# update() puts it over the field a frame later. holdStill() undoes any scrolling that's left.
const BROWSER_CODE : String = """
(function () {
	const canvas = document.querySelector('canvas');
	const box = canvas.parentElement.querySelector(':scope > input');
	if (!box) return;
	for (const name of ['autocomplete', 'autocorrect', 'autocapitalize']) box.setAttribute(name, 'off');
	box.spellcheck = false;
	Object.assign(box.style, {
		zIndex: '1', boxSizing: 'border-box', borderRadius: '0', webkitAppearance: 'none',
		fontFamily: '"Open Sans", "Noto Sans", sans-serif', touchAction: 'auto',
	});
	window.robotTextBox = {
		listen(onOpenChanged) {
			box.addEventListener('focus', () => onOpenChanged(true));
			box.addEventListener('blur', () => onOpenChanged(false));
		},
		place(x, y, width, height, padding, fontSize, alignment, color, maxLength) {
			const page = canvas.getBoundingClientRect();
			const scale = page.width / canvas.width;
			Object.assign(box.style, {
				left: `${page.left + window.scrollX + x * scale}px`,
				top: `${page.top + window.scrollY + y * scale}px`,
				width: `${width * scale}px`,
				height: `${height * scale}px`,
				padding: `0 ${padding * scale}px`,
				fontSize: `${Math.max(fontSize * scale, 16)}px`,
				textAlign: alignment,
				color: color,
				caretColor: color,
			});
			if (maxLength > 0) box.maxLength = maxLength;
			else box.removeAttribute('maxlength');
		},
		moveToTop() { box.style.top = `${canvas.getBoundingClientRect().top + window.scrollY}px`; },
		holdStill() {
			const view = window.visualViewport;
			if (window.scrollX || window.scrollY || (view && view.offsetTop > 0)) window.scrollTo(0, 0);
		},
		getKeyboardHeight() {
			const view = window.visualViewport;
			if (!view) return 0;
			const page = canvas.getBoundingClientRect();
			const covered = page.bottom - view.offsetTop - view.height * view.scale;
			// Less than this is one of the browser's bars, not a keyboard.
			return covered < 100 ? 0 : covered * canvas.height / page.height;
		},
	};
})();
"""

# The browser's side of this, null when it isn't needed.
var _browser_box : JavaScriptObject
# Kept because the browser can't call it once it's freed.
var _open_changed_callback : JavaScriptObject
var _is_box_open : bool = false
var _covered_field : LineEdit
# The color overrides set in the scene, to put back afterwards.
var _scene_colors : Dictionary[StringName, Color] = {}
var _text_color : Color


func _init() -> void:
	if not OS.has_feature("web"): return
	if not DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD): return
	
	JavaScriptBridge.eval(BROWSER_CODE, true)
	_browser_box = JavaScriptBridge.get_interface("robotTextBox")
	if not _browser_box: return
	
	_open_changed_callback = JavaScriptBridge.create_callback(_on_open_changed)
	_browser_box.listen(_open_changed_callback)


# Runs during the tap that opens the keyboard, so the box is ready before the phone looks at it.
# Closing waits for update(), because Godot closes and reopens the box while opening the keyboard.
func _on_open_changed(arguments: Array) -> void:
	_is_box_open = arguments[0]
	if not _is_box_open: return
	
	var tree := Engine.get_main_loop() as SceneTree
	var field := tree.root.gui_get_focus_owner() as LineEdit
	if field:
		_cover(field)
		_browser_box.moveToTop()


func _cover(field: LineEdit) -> void:
	if field != _covered_field:
		_show_field_text()
		_covered_field = field
		_hide_field_text()
	
	var to_screen := field.get_viewport().get_final_transform() * field.get_global_transform_with_canvas()
	var screen_rect := to_screen * Rect2(Vector2.ZERO, field.size)
	var screen_scale := to_screen.get_scale().y
	_browser_box.place(
		screen_rect.position.x, screen_rect.position.y, screen_rect.size.x, screen_rect.size.y,
		field.get_theme_stylebox(&"normal").get_margin(SIDE_LEFT) * screen_scale,
		field.get_theme_font_size(&"font_size") * screen_scale,
		CSS_ALIGNMENTS[field.alignment], "#" + _text_color.to_html(false), field.max_length)


func _uncover() -> void:
	var field := _covered_field
	_show_field_text()
	_covered_field = null
	_browser_box.holdStill()
	if is_instance_valid(field) and field.has_focus():
		field.release_focus()


func _hide_field_text() -> void:
	_text_color = _covered_field.get_theme_color(&"font_color")
	for color_name in HIDDEN_COLORS:
		if _covered_field.has_theme_color_override(color_name):
			_scene_colors[color_name] = _covered_field.get_theme_color(color_name)
		_covered_field.add_theme_color_override(color_name, Color.TRANSPARENT)


func _show_field_text() -> void:
	if is_instance_valid(_covered_field):
		for color_name in HIDDEN_COLORS:
			if _scene_colors.has(color_name):
				_covered_field.add_theme_color_override(color_name, _scene_colors[color_name])
			else:
				_covered_field.remove_theme_color_override(color_name)
	_scene_colors.clear()

#endregion
