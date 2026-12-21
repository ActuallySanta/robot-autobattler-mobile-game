extends Button
class_name AttachmentSlotButton
## An invisible button that covers a part panel and says which slot was tapped.
##
## Put attachment_slot_button.tscn inside a panel and pick its Slot in the Inspector.
## From your code:
##     slot_button.slot_pressed.connect(_on_slot_pressed)     # func _on_slot_pressed(slot: AttachmentLoadout.Slot)

#region For your code

## The player tapped this button. [param pressed_slot] is [member slot].
signal slot_pressed(pressed_slot: AttachmentLoadout.Slot)

## The robot slot this button stands for.
@export var slot: AttachmentLoadout.Slot
## How far outside the button a tap still counts, in menu units.
## Matches the panel's inner margin, so the whole panel can be tapped.
@export var tap_margin: float = 16.0

#endregion

#region Internal

func _has_point(point: Vector2) -> bool:
	return Rect2(Vector2.ZERO, size).grow(tap_margin).has_point(point)


func _on_pressed() -> void:
	slot_pressed.emit(slot)

#endregion
