extends Control
class_name FightMenu
## The screen shown while a fight is in progress.
##
## The host runs the fight and decides the result. The client only shows what the host sends,
## so both players see the same fight.
##
## From your code:
##     fight_menu.finish_fight(true)     # end the fight, the player won

#region For your code

## Seconds between rounds. In each round, both bots attack once.
@export var max_time_per_action : float = 2.0

## The fight ended on this device. [param player_won] is false if the player lost or surrendered.
signal fight_finished(player_won: bool)

## One attack was made. Only emitted on the host, once per attack.
## [param entry_text] is the battle log line for it.
signal round_complete(entry_text : String)

## This device wants the fight to end. NetworkingHandler tells the other player.
## [param player_won] is the result for this player.
signal finish_requested(player_won: bool)


## Adds a line with [param _contents] to the battle log on this device only, and scrolls down to it.
func generate_action_entry(_contents:String):
	var _label = Label.new()
	_label.text = "> " + _contents
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_content.add_child(_label)
	_log_entries.append(_label)


## Ends the fight for both players and moves on to the result screens.
## [param player_won] is the result for this player: the opponent gets the opposite one.
## On the client, the fight ends once the host confirms it. Does nothing if no fight is running.
## The Surrender button passes false.
## The winner gets [constant InventoryManager.FIGHT_WIN_BITS] bits.
func finish_fight(player_won: bool) -> void:
	if not _fight_running: return
	
	finish_requested.emit(player_won)
	if(multiplayer.is_server()):
		_end_fight(player_won)

#endregion

#region Internal

@onready var log_scroll: ScrollContainer = $Margin/Content/BattleLogPanel/ScrollContainer
@onready var log_content: VBoxContainer = $Margin/Content/BattleLogPanel/ScrollContainer/Content
@onready var round_timer: Timer = $"Round Timer"

var _fight_running : bool = false
# Copies of both bots, so the damage only lasts for this fight. Only used on the host.
var _own_fighter : Robot
var _opponent_fighter : Robot
# The battle log lines added during this fight.
var _log_entries : Array[Label] = []


func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)
	# The scroll bar's range changes once a new log line has its final size.
	# Deferred, so the log finishes its layout before it scrolls.
	log_scroll.get_v_scroll_bar().changed.connect(_scroll_log_to_bottom, CONNECT_DEFERRED)
	round_timer.wait_time = max_time_per_action
	round_timer.timeout.connect(_fight_round)


func _on_visibility_changed() -> void:
	if visible:
		_start_fight()
	else:
		# The fight is over, or the opponent disconnected.
		_fight_running = false
		round_timer.stop()


func _scroll_log_to_bottom() -> void:
	log_scroll.scroll_vertical = int(log_scroll.get_v_scroll_bar().max_value)


func _start_fight() -> void:
	for _entry in _log_entries:
		_entry.queue_free()
	_log_entries.clear()
	_fight_running = true
	
	#Only the host runs the fight
	if(not multiplayer.is_server()): return
	
	_own_fighter = GameManager.own_bot.copy()
	_opponent_fighter = GameManager.opponent_bot.copy()
	round_timer.start()
	_fight_round()


func _fight_round() -> void:
	#Check if either bot is dead
	if(_opponent_fighter.health <= 0):
		finish_fight(true)
		return
	elif(_own_fighter.health <= 0):
		finish_fight(false)
		return
	
	
	
	#The faster bot attacks first
	var _first : Robot = _own_fighter
	var _second : Robot = _opponent_fighter
	if(_opponent_fighter.speed > _own_fighter.speed):
		_first = _opponent_fighter
		_second = _own_fighter
	
	_do_attack(_first, _second)
	#A destroyed bot can't act, and a counterattack can destroy the first bot. The next round ends the fight.
	if(_first.health > 0 and _second.health > 0):
		_do_attack(_second, _first)


## Makes one attack and logs it for both players.
func _do_attack(_attacker: Robot, _defender: Robot) -> void:
	var _result : Dictionary = _attacker.do_action(_defender)
	
	var entry : String = ""
	
	match _result["action"]:
		"attack":
			entry = "%s attacked %s" % [_attacker.name, _defender.name]
			if(_result["attack_blocked"]):
				entry += " but %s blocked! Dealt %d damage, %d health left." % [_defender.name, _result["damage_taken"], _defender.health]
				entry += _describe_counterattack(_result["counterattack"], _attacker, _defender)
			elif(_result["attack_landed"]):
				entry += " and the attack landed! Dealt %d damage, %d health left." % [_result["damage_taken"], _defender.health]
			elif(_result["attack_dodged"]):
				entry += " but %s dodged!" % _defender.name
			else:
				entry += " and the attack missed!"
		"dodge":
			entry = "%s gets ready to dodge the next attack!" % _attacker.name
		"block":
			entry = "%s braces to block the next hit!" % _attacker.name
	generate_action_entry(entry)
	round_complete.emit(entry)


## Returns the log text for the strike a blocking bot answers with, or "" if there was none.
## [param _attacker] is the bot that made the first attack, and [param _defender] the one striking back.
func _describe_counterattack(_counterattack: Dictionary, _attacker: Robot, _defender: Robot) -> String:
	if(_counterattack.is_empty()): return ""
	
	if(_counterattack["attack_dodged"]):
		return " %s struck back, but %s dodged!" % [_defender.name, _attacker.name]
	if(not _counterattack["attack_landed"]):
		return " %s struck back and missed!" % _defender.name
	
	var _verb : String = "blocked" if _counterattack["attack_blocked"] else "was hit"
	return " %s struck back and %s %s! Dealt %d damage, %d health left." % [_defender.name, _attacker.name, _verb, _counterattack["damage_taken"], _attacker.health]


func _end_fight(player_won: bool) -> void:
	_fight_running = false
	round_timer.stop()
	# Runs once per fight on each device, so only the winner is paid, and only once.
	if player_won:
		InventoryManager.add_bits(InventoryManager.FIGHT_WIN_BITS)
	fight_finished.emit(player_won)


func _on_networking_handler_entry_recieved(entry_text: String) -> void:
	#Ensure only clients do this
	if(multiplayer.is_server()): return
	
	generate_action_entry(entry_text)


## The other player ended the fight. [param player_won] is the result for this player.
func _on_networking_handler_fight_result_received(player_won: bool) -> void:
	if(multiplayer.is_server()):
		#The client asked to end the fight: confirm it, unless it already ended
		finish_fight(player_won)
	elif(_fight_running):
		_end_fight(player_won)

#endregion
