extends ColorRect
class_name BotBreakdownPopup
## A popup that lists the attachments of one or both bots in the current match.
##
## From your code:
##     bot_breakdown_popup.show_both_bots()
##     bot_breakdown_popup.show_own_bot()     # only this player's bot
##
## The wording is set in the scene, in the text of each Parts label. {cortex}, {chassis},
## {weapons} and {movement} are replaced with the bot's attachments when the popup opens.

#region For your code

## Opens the popup with the attachments of both bots.
func show_both_bots() -> void:
	_open(true, true)


## Opens the popup with only this player's bot.
func show_own_bot() -> void:
	_open(true, false)


## Opens the popup with only the opponent's bot.
func show_opponent_bot() -> void:
	_open(false, true)

#endregion

#region Internal

# Shown for a slot without an attachment.
const EMPTY_SLOT_TEXT : String = "None"

@onready var _own_section: Control = $Center/Panel/Content/OwnBot
@onready var _own_parts: Label = $Center/Panel/Content/OwnBot/Parts
@onready var _opponent_section: Control = $Center/Panel/Content/OpponentBot
@onready var _opponent_parts: Label = $Center/Panel/Content/OpponentBot/Parts

# The text set in the scene, kept so it can be filled in again for the next bot.
@onready var _own_template: String = _own_parts.text
@onready var _opponent_template: String = _opponent_parts.text


func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)


# Closes the popup along with its menu, so it doesn't reopen with the last match's bots.
func _on_visibility_changed() -> void:
	if visible and not is_visible_in_tree():
		hide.call_deferred()


func _open(show_own: bool, show_opponent: bool) -> void:
	_own_section.visible = show_own
	_opponent_section.visible = show_opponent
	_own_parts.text = _describe_attachments(GameManager.own_bot, _own_template)
	_opponent_parts.text = _describe_attachments(GameManager.opponent_bot, _opponent_template)
	show()


# Returns the template with its placeholders replaced by the robot's attachments.
func _describe_attachments(robot: Robot, template: String) -> String:
	var loadout : AttachmentLoadout = robot.attachments if robot else AttachmentLoadout.new()
	
	var weapon_titles : PackedStringArray = []
	for weapon in loadout.weapons:
		weapon_titles.append(_get_title(weapon))
	
	return template.format({
		"cortex": _get_title(loadout.cortex),
		"chassis": _get_title(loadout.chassis),
		"weapons": "\n".join(weapon_titles) if weapon_titles else EMPTY_SLOT_TEXT,
		"movement": _get_title(loadout.movement),
	})


func _get_title(attachment: Attachment) -> String:
	return attachment.title if attachment else EMPTY_SLOT_TEXT

#endregion
