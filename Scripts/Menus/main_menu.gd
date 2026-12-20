extends Control
class_name MainMenu
## The first screen. Shows the player's bots and leads to the other menus.
## The bot on screen is the one that fights. Editing the name field renames it.
##
## From your code:
##     main_menu.shop_pressed.connect(open_shop)
##     main_menu.refresh_bot()     # after changing GameManager.own_bot
##
## Only Fight leads somewhere so far. The other buttons just emit their signal.

#region For your code

## The player pressed Inventory. Placeholder: not connected yet.
signal inventory_pressed
## The player pressed Trade. Placeholder: not connected yet.
signal trade_pressed
## The player pressed Fight.
signal fight_pressed
## The player pressed Shop. Placeholder: not connected yet.
signal shop_pressed
## The player pressed Settings. Placeholder: not connected yet.
signal settings_pressed


## Updates the name, part titles and stats to match the selected bot, GameManager.own_bot.
## Runs by itself when the screen opens and after each swipe.
func refresh_bot() -> void:
	var bot: Robot = GameManager.own_bot
	_robot_name.text = bot.name
	_page_label.text = _page_template.format({
		"page": GameManager.own_bot_index + 1,
		"count": GameManager.own_bots.size(),
	})
	
	var loadout := bot.attachments
	_cortex_title.text = _get_title(loadout.cortex)
	_weapon_1_title.text = _get_title(_get_weapon(loadout, 0))
	_weapon_2_title.text = _get_title(_get_weapon(loadout, 1))
	_chassis_title.text = _get_title(loadout.chassis)
	_movement_title.text = _get_title(loadout.movement)
	
	_health_value.text = str(bot.health)
	_attack_value.text = str(bot.attack_power)
	_armor_value.text = str(bot.armor)
	_accuracy_value.text = str(bot.accuracy)
	_speed_value.text = str(bot.speed)

#endregion

#region Internal

# Shown for a slot without an attachment.
const EMPTY_SLOT_TEXT : String = "None"

@onready var _robot_name: LineEdit = $Margin/Content/NamePanel/RobotName

@onready var _carousel: BotCarousel = $Margin/Content/BotArea/BotView/Carousel
@onready var _page_label: Label = $Margin/Content/BotArea/BotView/PageLabel
# The text set in the scene, kept so it can be filled in again for the next bot.
@onready var _page_template: String = _page_label.text

@onready var _cortex_title: Label = $Margin/Content/BotArea/BotView/CortexPanel/Title
@onready var _weapon_1_title: Label = $Margin/Content/BotArea/BotView/Weapon1Panel/Title
@onready var _weapon_2_title: Label = $Margin/Content/BotArea/BotView/Weapon2Panel/Title
@onready var _chassis_title: Label = $Margin/Content/BotArea/BotView/ChassisPanel/Title
@onready var _movement_title: Label = $Margin/Content/BotArea/BotView/MovementPanel/Title

@onready var _health_value: Label = $Margin/Content/StatsPanel/Stats/Health/Value
@onready var _attack_value: Label = $Margin/Content/StatsPanel/Stats/Attack/Value
@onready var _armor_value: Label = $Margin/Content/StatsPanel/Stats/Armor/Value
@onready var _accuracy_value: Label = $Margin/Content/StatsPanel/Stats/Accuracy/Value
@onready var _speed_value: Label = $Margin/Content/StatsPanel/Stats/Speed/Value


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


func _get_title(attachment: Attachment) -> String:
	return attachment.title if attachment else EMPTY_SLOT_TEXT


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
