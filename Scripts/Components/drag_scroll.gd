extends RefCounted
class_name DragScroll
## Lets the player scroll a list by dragging from anywhere on it, buttons included.
## Same logic as DragScroll in Fantasy Guild Manager.
##
## From your code:
##     DragScroll.fix_tree(self)     # after adding slots, cards or buttons to a ScrollContainer
##
## Why: buttons and panels use Mouse Filter Stop by default, so a touch that starts on one
## never reaches the ScrollContainer and the list doesn't move.

#region For your code

## A press that moves further than this is a scroll, not a tap. In menu units.
const TAP_MOVE_LIMIT : float = 24.0


## Fixes everything inside every ScrollContainer under [param root], or inside [param root] if it
## is one. Changes Mouse Filter from Stop to Pass, and makes buttons drop their press once the
## finger has moved further than [constant TAP_MOVE_LIMIT]. Safe to call again on the same nodes.
static func fix_tree(root: Node) -> void:
	_fix_children(root, root is ScrollContainer)

#endregion

#region Internal

# Set on a button once its input is watched, so calling fix_tree again doesn't connect it twice.
const _WATCHED_META : StringName = &"drag_scroll_watched"
# Where the button's current press started.
const _PRESS_META : StringName = &"drag_scroll_press"


static func _fix_children(node: Node, is_inside_scroll: bool) -> void:
	for child in node.get_children():
		if is_inside_scroll and child is Control:
			_fix_control(child)
		_fix_children(child, is_inside_scroll or child is ScrollContainer)


static func _fix_control(control: Control) -> void:
	if control.mouse_filter == Control.MOUSE_FILTER_STOP:
		control.mouse_filter = Control.MOUSE_FILTER_PASS
	# Buttons already set to Pass in their scene need their press watched too
	if control is BaseButton and not control.has_meta(_WATCHED_META):
		control.set_meta(_WATCHED_META, true)
		control.gui_input.connect(_on_button_input.bind(control))


# Drops the button's press once it turns into a scroll. The list still gets every event.
static func _on_button_input(event: InputEvent, button: BaseButton) -> void:
	var press := event as InputEventMouseButton
	if press and press.button_index == MOUSE_BUTTON_LEFT and press.pressed:
		button.set_meta(_PRESS_META, press.global_position)
		return
	
	var motion := event as InputEventMouseMotion
	if not motion or not (motion.button_mask & MOUSE_BUTTON_MASK_LEFT): return
	if not button.has_meta(_PRESS_META) or button.disabled: return
	
	var press_position: Vector2 = button.get_meta(_PRESS_META)
	if motion.global_position.distance_to(press_position) < TAP_MOVE_LIMIT: return
	
	button.remove_meta(_PRESS_META)
	# Disabling a button drops its press, so letting go doesn't count as a tap
	button.disabled = true
	button.disabled = false

#endregion
