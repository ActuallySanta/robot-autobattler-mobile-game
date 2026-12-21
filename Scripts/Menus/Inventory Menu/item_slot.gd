extends Control
class_name ItemSlot
## One square in the inventory. Shows the icon of the item it holds, tinted by rarity.
##
## From your code:
##     slot.item.append(some_item)     # before adding the slot to the scene
##     slot.pressed.connect(show_item)

#region For your code

## The icon tint for each rarity. Set in item_slot.tscn.
@export var rarity_colors : RarityColorSet

var slot_index : int

## The items in this slot. The first one's icon is shown.
var item : Array[Item]

## The player tapped the slot. [param _item] is [member item].
signal pressed (_item : Array[Item])

## Shows the first item's icon, in its rarity's color if it is an [Attachment]. Runs by itself when the slot enters the scene;
## call it again after changing [member item]. Without an item or an icon,
## the picture set in item_slot.tscn stays.
func update_icon() -> void:
	if(item and item[0].icon):
		_icon_picture.texture = item[0].icon
	if(item and item[0] is Attachment and rarity_colors):
		_icon_picture.self_modulate = rarity_colors.get_color(item[0].rarity)
#endregion

#region Internal

@onready var _icon_picture : TextureRect = $MarginContainer/TextureRect


func _ready() -> void:
	update_icon()


func _on_button_pressed() -> void:
	pressed.emit(item)
#endregion
