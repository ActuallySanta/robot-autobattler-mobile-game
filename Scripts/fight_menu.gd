extends Control
class_name FightMenu
## The screen shown while a fight is in progress.
##
## From your code:
##     fight_menu.finish_fight(true)     # end the fight, the player won

#region For your code
@onready var log_content: VBoxContainer = $Margin/Content/BattleLogPanel/ScrollContainer/Content

@export var max_time_per_action : float = 2.0

## The fight ended. [param player_won] is false if the player lost or surrendered.
signal fight_finished(player_won: bool)

signal round_complete(entry_text : String)

func _ready() -> void:
	visibility_changed.connect(start_fight)

func start_fight():
	fight_round()
	pass

func fight_round():
	var bot_order : Array[Robot] = []
	
	if GameManager.own_bot.speed >= GameManager.opponent_bot.speed:
		bot_order.append(GameManager.own_bot)
		bot_order.append(GameManager.opponent_bot)
	else:
		bot_order.append(GameManager.opponent_bot)
		bot_order.append(GameManager.own_bot)
		
	#Do each bot's attack on a random bot and log the result
	
	var _bot : Robot = bot_order.pop_front()
	var _defending_bot : Robot = bot_order.pop_back()
	
	var _result: Dictionary = _bot.attack_bot(_defending_bot)

	var entry : String = "" 
	
	entry = "%s attacked %s"%[_bot.name,_defending_bot.name]
	if(_result["attack_landed"]):
		entry += " and the attack landed!"
	else:
		entry += " and the attack missed!"
	
	entry+= "Dealt %d damage" % _result["damage_taken"]
	
	if(multiplayer.is_server()):
		generate_action_entry(entry)
	
	round_complete.emit(entry)
	
	
	pass



func generate_action_entry(_contents:String):
	var _label = Label.new()
	_label.text = "> " + _contents
	
	log_content.add_child(_label)
	pass

## Ends the fight and moves on to the result screens.
## Placeholder use in the scene: Surrender passes false, tapping the battle log passes true.
func finish_fight(player_won: bool) -> void:
	fight_finished.emit(player_won)

#endregion

func _on_networking_handler_entry_recieved(entry_text: String) -> void:
	#Ensure only clients do this
	if(multiplayer.is_server()): return
	
	generate_action_entry(entry_text)
