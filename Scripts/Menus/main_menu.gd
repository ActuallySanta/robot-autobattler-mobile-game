extends Control
class_name MainMenu
## The first screen. Shows the player's bots and leads to the other menus.
## The bot on screen is the one that fights. Editing the name field renames it.
##
## From your code:
##     main_menu.shop_pressed.connect(open_shop)
##     main_menu.refresh_bot()     # after changing GameManager.own_bot
##
## Fight and Inventory lead to their menus. The other buttons just emit their signal.
## Tapping a part panel lists the items that fit it. The first tap on an item shows its stats,
## and a second tap equips it.

#region For your code

## The player pressed Inventory.
signal inventory_pressed
## The player pressed Trade. Placeholder: not connected yet.
signal trade_pressed
## The player pressed Fight.
signal fight_pressed
## The player pressed Shop. Placeholder: not connected yet.
signal shop_pressed
## The player pressed Settings. Placeholder: not connected yet.
signal settings_pressed
## The player tapped a part panel. [param slot] says which one.
## The popup with the items that fit it is already open.
signal attachment_slot_pressed(slot: AttachmentLoadout.Slot)

## The part icons' tint for each rarity.
@export var rarity_colors: RarityColorSet

## The popup that lists the items for a slot. Its [signal SlotItemsPopup.item_confirmed]
## runs [method _on_slot_items_popup_item_confirmed], which equips the item.
@onready var slot_items_popup: SlotItemsPopup = $SlotItemsPopup


## Updates the name, robot tints, part icons, part titles and stats to match the selected bot, GameManager.own_bot.
## Runs by itself when the screen opens and after each swipe.
func refresh_bot() -> void:
	var bot: Robot = GameManager.own_bot
	_robot_name.text = bot.name
	_page_label.text = _page_template.format({
		"page": GameManager.own_bot_index + 1,
		"count": GameManager.own_bots.size(),
	})
	
	# Every page, because the neighbors are visible during a swipe.
	for i in _robot_figures.size():
		_robot_figures[i].show_robot(GameManager.own_bots[i])
	
	var loadout := bot.attachments
	_show_part(_cortex_part, loadout.cortex)
	_show_part(_weapon_1_part, _get_weapon(loadout, 0))
	_show_part(_weapon_2_part, _get_weapon(loadout, 1))
	_show_part(_chassis_part, loadout.chassis)
	_show_part(_movement_part, loadout.movement)
	
	_health_value.text = str(bot.health)
	_attack_value.text = str(bot.attack_power)
	_armor_value.text = str(bot.armor)
	_accuracy_value.text = str(bot.accuracy)
	_speed_value.text = str(bot.speed)
	_dodge_value.text = str(bot.dodge)


func _on_slot_items_popup_item_confirmed(attachment: Attachment, slot: AttachmentLoadout.Slot) -> void:
	# Returns false if the part is already on this bot
	if GameManager.own_bot.equip_attachment(attachment, AttachmentLoadout.get_weapon_index(slot)):
		refresh_bot()
		slot_items_popup.hide()
#endregion

#region Internal

# Shown for a slot without an attachment.
const EMPTY_SLOT_TEXT : String = "None"

@onready var _robot_name: LineEdit = $Margin/Content/HBoxContainer/NamePanel/RobotName

@onready var _carousel: BotCarousel = $Margin/Content/BotArea/BotView/Carousel
# One per carousel page, in the same order as GameManager.own_bots.
@onready var _robot_figures: Array[RobotFigure] = [
	$Margin/Content/BotArea/BotView/Carousel/Pages/Bot1/Robot,
	$Margin/Content/BotArea/BotView/Carousel/Pages/Bot2/Robot,
	$Margin/Content/BotArea/BotView/Carousel/Pages/Bot3/Robot,
]
@onready var _page_label: Label = $Margin/Content/BotArea/BotView/PageLabel
# The text set in the scene, kept so it can be filled in again for the next bot.
@onready var _page_template: String = _page_label.text

@onready var _cortex_part: Control = $Margin/Content/BotArea/BotView/CortexPanel/Part
@onready var _weapon_1_part: Control = $Margin/Content/BotArea/BotView/Weapon1Panel/Part
@onready var _weapon_2_part: Control = $Margin/Content/BotArea/BotView/Weapon2Panel/Part
@onready var _chassis_part: Control = $Margin/Content/BotArea/BotView/ChassisPanel/Part
@onready var _movement_part: Control = $Margin/Content/BotArea/BotView/MovementPanel/Part

@onready var _health_value: Label = $Margin/Content/StatsPanel/Stats/Health/Value
@onready var _attack_value: Label = $Margin/Content/StatsPanel/Stats/Attack/Value
@onready var _armor_value: Label = $Margin/Content/StatsPanel/Stats/Armor/Value
@onready var _accuracy_value: Label = $Margin/Content/StatsPanel/Stats/Accuracy/Value
@onready var _speed_value: Label = $Margin/Content/StatsPanel/Stats/Speed/Value
@onready var _dodge_value: Label = $Margin/Content/StatsPanel/Stats/Dodge/Value


func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)
	_on_visibility_changed()


func _on_visibility_changed() -> void:
	if not visible: return
	
	_carousel.show_page(GameManager.own_bot_index)
	refresh_bot()


func _on_carousel_page_changed(page_index: int) -> void:
	GameManager.select_own_bot(page_index)
	refresh_bot()


# Renames the bot once the player stops typing: Enter, a tap elsewhere, a swipe or leaving the menu.
# An empty name is ignored, so the old one stays.
func _on_robot_name_editing_toggled(is_editing: bool) -> void:
	if is_editing: return
	
	var new_name := _robot_name.text.strip_edges()
	if new_name:
		GameManager.own_bot.name = new_name
	_robot_name.text = GameManager.own_bot.name


# Returns null if the loadout has no weapon at that position.
func _get_weapon(loadout: AttachmentLoadout, weapon_index: int) -> AttachmentWeapon:
	return loadout.weapons[weapon_index] if weapon_index < loadout.weapons.size() else null


# Fills one panel's icon and title. An empty slot, or an attachment without an icon, shows only text.
func _show_part(part: Control, attachment: Attachment) -> void:
	var title: Label = part.get_node(^"Title")
	title.text = attachment.title if attachment else EMPTY_SLOT_TEXT
	
	var icon: TextureRect = part.get_node(^"Icon")
	icon.visible = attachment != null and attachment.icon != null
	if icon.visible:
		icon.texture = attachment.icon
		icon.self_modulate = rarity_colors.get_color(attachment.rarity)


func _on_slot_button_slot_pressed(slot: AttachmentLoadout.Slot) -> void:
	slot_items_popup.show_items_for_slot(slot)
	attachment_slot_pressed.emit(slot)


func _on_inventory_button_pressed() -> void:
	inventory_pressed.emit()


func _on_trade_button_pressed() -> void:
	trade_pressed.emit()


func _on_fight_button_pressed() -> void:
	fight_pressed.emit()


func _on_shop_button_pressed() -> void:
	shop_pressed.emit()


func _on_settings_button_pressed() -> void:
	settings_pressed.emit()


#endregion
