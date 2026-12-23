extends ColorRect
class_name SlotItemsPopup
## A popup that lists the inventory items that fit one robot slot. The first tap on an item shows
## its name and stats, and a second tap on the same item confirms it.
## It only shows items: it never changes a robot or the inventory.
##
## From your code:
##     slot_items_popup.show_items_for_slot(AttachmentLoadout.Slot.WEAPON_1)
##     slot_items_popup.item_confirmed.connect(_on_item_confirmed)     # equips it in main_menu.gd
##
## The titles are set in the Inspector, and the other wording in the labels of slot_items_popup.tscn.

#region For your code

## The player tapped an item for the first time, or switched to it from another one.
## [param attachment] is the item and [param slot] is the slot the popup was opened for.
## The item's name and stats are already on screen.
signal item_selected(attachment: Attachment, slot: AttachmentLoadout.Slot)
## The player tapped the selected item again, to use it. The parameters are the same as in
## [signal item_selected]. Also sent for an item that is already on this bot. The popup stays open.
signal item_confirmed(attachment: Attachment, slot: AttachmentLoadout.Slot)

## The popup's title for each slot.
@export var slot_titles: Dictionary[AttachmentLoadout.Slot, String] = {}
## The tint of the other items while one is selected, so the selected one stands out.
@export var unselected_tint: Color = Color(1, 1, 1, 0.4)

## The slot the popup was last opened for.
var current_slot: AttachmentLoadout.Slot
## The item whose stats are on screen, or null if none was tapped since the list was filled.
var selected_attachment: Attachment


## Opens the popup with every inventory item that fits [param slot], equipped ones included.
## Clears [member selected_attachment]. Call it again to refill the list after changing the inventory.
func show_items_for_slot(slot: AttachmentLoadout.Slot) -> void:
	current_slot = slot
	selected_attachment = null
	_title.text = slot_titles.get(slot, "")
	_fill_list(InventoryManager.get_all_items_of_type(AttachmentLoadout.get_slot_type(slot)))
	_hint.visible = not _empty_label.visible
	_details.hide()
	show()

#endregion

#region Internal

const ITEM_SLOT = preload("uid://djcu7771e51yw")

@onready var _title: Label = $Center/Panel/Content/Title
@onready var _scroll: ScrollContainer = $Center/Panel/Content/ItemArea/Scroll
@onready var _item_grid: GridContainer = $Center/Panel/Content/ItemArea/Scroll/ItemGrid
@onready var _empty_label: Label = $Center/Panel/Content/ItemArea/EmptyLabel
@onready var _hint: Label = $Center/Panel/Content/InfoPanel/Hint
@onready var _details: Control = $Center/Panel/Content/InfoPanel/Details
@onready var _item_name: Label = $Center/Panel/Content/InfoPanel/Details/ItemName
@onready var _item_stats: Label = $Center/Panel/Content/InfoPanel/Details/ItemStats
@onready var _equipped_label: Label = $Center/Panel/Content/InfoPanel/Details/EquippedLabel
@onready var _confirm_hint: Label = $Center/Panel/Content/InfoPanel/Details/ConfirmHint
# The text set in the scene, kept so it can be filled in again for the next item.
@onready var _equipped_template: String = _equipped_label.text


func _fill_list(items: Array) -> void:
	for old_slot in _item_grid.get_children():
		_item_grid.remove_child(old_slot)
		old_slot.queue_free()
	
	for item: Item in items:
		var item_slot: ItemSlot = ITEM_SLOT.instantiate()
		item_slot.item.append(item)
		_item_grid.add_child(item_slot)
		item_slot.pressed.connect(_on_item_slot_pressed)
	
	_empty_label.visible = items.is_empty()
	_scroll.scroll_vertical = 0
	# The slots are new, so let touches that start on them scroll the list
	DragScroll.fix_tree(self)


func _on_item_slot_pressed(slot_items: Array[Item]) -> void:
	var tapped_attachment := slot_items[0] as Attachment
	if tapped_attachment == selected_attachment:
		item_confirmed.emit(selected_attachment, current_slot)
		return
	
	selected_attachment = tapped_attachment
	for item_slot: ItemSlot in _item_grid.get_children():
		item_slot.modulate = Color.WHITE if item_slot.item[0] == selected_attachment else unselected_tint
	_show_details(selected_attachment)
	item_selected.emit(selected_attachment, current_slot)


func _show_details(attachment: Attachment) -> void:
	_item_name.text = attachment.title
	
	var stat_lines: PackedStringArray = []
	for stat in attachment.stat_effects:
		var stat_name: String = Robot.AffectedStat.find_key(stat)
		stat_lines.append("%s: +%d" % [stat_name.capitalize(), attachment.stat_effects[stat]])
	_item_stats.text = "\n".join(stat_lines)
	
	var robot := attachment.attached_robot
	_equipped_label.visible = robot != null
	if robot:
		_equipped_label.text = _equipped_template.format({"bot": robot.name})
	
	# A part that is already on this bot can't be equipped on it again
	_confirm_hint.visible = robot != GameManager.own_bot
	
	_hint.hide()
	_details.show()

#endregion
