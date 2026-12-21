extends Control
class_name InventoryMenu
## The screen that lists every item the player owns, one slot per item.
##
## From your code:
##     inventory_menu.repopulate_menu()     # after changing the inventory while it is open
##
## Back and Fight are connected in game.tscn. Trade, Shop and Settings do nothing yet.

#region For your code

## The player pressed Back.
signal back_pressed
#endregion

@onready var item_container: GridContainer = $"Margin/Content/ScrollContainer/Item Container"

@onready var item_info_label: Label = $"Margin/Content/Info Panel/Stats/Item Info Label"
@onready var part_stat_info_label: Label = $"Margin/Content/Info Panel/Stats/Part Stat Info Label"

const ITEM_SLOT = preload("uid://djcu7771e51yw")


func _ready() -> void:
	visibility_changed.connect(repopulate_menu)

## Rebuilds the slots from InventoryManager.items. Runs by itself when the screen opens.
func repopulate_menu():
	# Also called when the menu closes, where there is nothing to show
	if not visible: return
	
	#Clear all the children in the inventory
	for child in item_container.get_children():
		child.queue_free()
	
	for item in InventoryManager.items:
		var _slot : ItemSlot = ITEM_SLOT.instantiate()
		_slot.item.append(item)
		item_container.add_child(_slot)
		_slot.pressed.connect(show_info_readout)
	
	# The slots are new, so let touches that start on them scroll the list
	DragScroll.fix_tree(self)

func show_info_readout(_item:Array[Item]):
	if(_item[0] is Attachment):
		item_info_label.text = _item[0].title
		var attachment : Attachment = _item[0] as Attachment
		part_stat_info_label.text = ""
		for stat in attachment.stat_effects:
			part_stat_info_label.text += Robot.AffectedStat.find_key(stat) + ": +" + str(attachment.stat_effects[stat]) + "\n"
	else : item_info_label.text = _item[0].name
	pass

#region Internal: button handlers connected in the scene

func _on_back_button_pressed() -> void:
	back_pressed.emit()
#endregion
