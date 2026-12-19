extends Node
class_name NetworkingHandler

@export var client : TubeClient
@export var flow : MenuFlow

signal entry_recieved(entry_text: String)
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
	flow.show_menu("PreFightMenu")

@rpc("authority","call_local","reliable")
func get_action_entry(_entry_text : String):
	entry_recieved.emit(_entry_text)
	pass

func _on_pre_fight_menu_fight_denied() -> void:
	client.leave_session()

func _on_fight_menu_round_complete(entry_text:String) -> void:
	get_action_entry.rpc(entry_text)

func return_to_match_menu(_id : int):
	#Re allow new connections if the last player left
	if(multiplayer.is_server()):
		client.refuse_new_connections = false
	
	flow.show_menu("MatchMenu")
