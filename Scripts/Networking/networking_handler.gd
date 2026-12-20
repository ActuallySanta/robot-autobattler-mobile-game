extends Node
class_name NetworkingHandler

@export var client : TubeClient
@export var flow : MenuFlow

signal entry_recieved(entry_text: String)
## The opponent accepted the fight and is waiting for this player.
signal opponent_accepted
## Both players accepted, so the fight can start. Emitted once per match, on both devices.
signal both_players_accepted
## The other player ended the fight. [param player_won] is the result for this player.
signal fight_result_received(player_won: bool)

# The menus that need the other player. Losing the connection on any other menu changes nothing.
const CONNECTED_MENUS : Array[NodePath] = [^"MatchMenu", ^"PreFightMenu", ^"FightMenu"]

# Who has accepted the current match. Reset when a new opponent's robot arrives.
var _own_player_accepted : bool = false
var _opponent_player_accepted : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	client.peer_connected.connect(join_session_as_host)
	client.session_joined.connect(join_session_as_client)
	client.session_left.connect(return_to_match_menu)
	client.peer_disconnected.connect(return_to_match_menu)
	pass # Replace with function body.


func join_session():
	get_opponent_robot.rpc(GameManager.own_bot.robot_to_dict())
	

func join_session_as_client():
	join_session()
	print("JOINED SESSION AS CLIENT: " + str(client.peer_id))
	pass

func join_session_as_host(_peer_id: int):
	join_session()
	print("JOINED SESSION AS HOST: " + str(client.peer_id))
	client.refuse_new_connections = true
	pass

@rpc("any_peer", "call_remote","reliable")
func get_opponent_robot(_robot_dict: Dictionary[String,String]):
	GameManager.opponent_bot = Robot.robot_from_dict(_robot_dict)
	print("RECIEVED BOT: " + GameManager.opponent_bot.name)
	#New match, so nobody has accepted yet
	_own_player_accepted = false
	_opponent_player_accepted = false
	flow.show_menu("PreFightMenu")

@rpc("authority","call_local","reliable")
func get_action_entry(_entry_text : String):
	entry_recieved.emit(_entry_text)
	pass

## Tells this device that the other player accepted the fight
@rpc("any_peer", "call_remote", "reliable")
func _receive_opponent_accepted() -> void:
	_opponent_player_accepted = true
	if(_own_player_accepted):
		both_players_accepted.emit()
	else:
		opponent_accepted.emit()

func _on_pre_fight_menu_fight_accepted() -> void:
	if(_own_player_accepted): return
	
	_own_player_accepted = true
	_receive_opponent_accepted.rpc()
	if(_opponent_player_accepted):
		both_players_accepted.emit()

func _on_pre_fight_menu_fight_denied() -> void:
	client.leave_session()

func _on_fight_menu_round_complete(entry_text:String) -> void:
	get_action_entry.rpc(entry_text)

## Tells the other device how the fight ended. [param _player_won] is the receiving player's result
@rpc("any_peer", "call_remote", "reliable")
func _receive_fight_result(_player_won : bool) -> void:
	fight_result_received.emit(_player_won)

func _on_fight_menu_finish_requested(player_won: bool) -> void:
	_receive_fight_result.rpc(not player_won)

## Goes back to Find a Match after losing the other player. Does nothing once the fight is over,
## so the result screens stay open. [param _id] is unused: only some of the signals send it.
func return_to_match_menu(_id : int = 0):
	if(not CONNECTED_MENUS.any(flow.is_menu_open)): return
	
	#Re allow new connections if the last player left
	if(client.is_server):
		client.refuse_new_connections = false
	
	flow.show_menu("MatchMenu")
