extends Control
class_name PreFightMenu
## The screen where the player accepts or denies a fight.
##
## From your code:
##     pre_fight_menu.fight_accepted.connect(tell_opponent)
##     pre_fight_menu.show_opponent_accepted()     # the opponent accepted first
##
## Accepting doesn't start the fight: NetworkingHandler.both_players_accepted does.

#region For your code
@onready var own_title: Label = $Margin/Columns/YourBot/StatsPanel/Content/Title
@onready var own_stats: Label = $Margin/Columns/YourBot/StatsPanel/Content/Stats

@onready var opponent_stats: Label = $Margin/Columns/OpponentBot/StatsPanel/Content/Stats
@onready var opponent_title: Label = $Margin/Columns/OpponentBot/StatsPanel/Content/Title

## The drawings of both bots. Each one is colored with its bot's tint when the screen opens.
@onready var own_figure: RobotFigure = $Margin/Columns/YourBot/BotButton/Robot
@onready var opponent_figure: RobotFigure = $Margin/Columns/OpponentBot/BotButton/Robot

@onready var accept_button: Button = $Margin/Columns/Actions/AcceptButton
## Shown when the opponent accepted first. Its text is set in the scene.
@onready var opponent_accepted_label: Label = $Margin/OpponentAcceptedLabel
## Shown when this player accepted first. Its text is set in the scene.
@onready var waiting_label: Label = $Margin/WaitingLabel

## The player pressed Accept Fight.
signal fight_accepted
## The player pressed Deny Fight.
signal fight_denied

func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)

## Tells the player that the opponent has already accepted the fight.
func show_opponent_accepted() -> void:
	opponent_accepted_label.show()

func populate_stats():
	own_stats.text = "
	Health: %d \n
	Attack Power: %d \n
	Armor: %d \n
	Accuracy: %d \n
	Speed: %d \n
	Dodge: %d
	" % [GameManager.own_bot.health,
	GameManager.own_bot.attack_power,
	GameManager.own_bot.armor, 
	GameManager.own_bot.accuracy, 
	GameManager.own_bot.speed,
	GameManager.own_bot.dodge]
	
	opponent_stats.text = "
	Health: %d \n
	Attack Power: %d \n
	Armor: %d \n
	Accuracy: %d \n
	Speed: %d \n
	Dodge: %d
	" % [GameManager.opponent_bot.health,
	GameManager.opponent_bot.attack_power,
	GameManager.opponent_bot.armor, 
	GameManager.opponent_bot.accuracy, 
	GameManager.opponent_bot.speed,
	GameManager.opponent_bot.dodge]
	pass
#endregion

#region Internal: button handlers connected in the scene

## Each time the screen opens, show the new stats and clear the last match's notices.
func _on_visibility_changed() -> void:
	if not visible: return
	
	accept_button.disabled = false
	opponent_accepted_label.hide()
	waiting_label.hide()
	populate_stats()
	own_figure.show_robot(GameManager.own_bot)
	opponent_figure.show_robot(GameManager.opponent_bot)


func _on_accept_button_pressed() -> void:
	accept_button.disabled = true
	# If the opponent already accepted, the fight starts right away: nothing to wait for.
	waiting_label.visible = not opponent_accepted_label.visible
	fight_accepted.emit()


func _on_deny_button_pressed() -> void:
	fight_denied.emit()

#endregion
