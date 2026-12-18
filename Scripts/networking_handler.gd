extends Node
class_name NetworkingHandler

@export var client : TubeClient
@export var flow : MenuFlow
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	client.peer_connected.connect(join_session_as_host)
	client.session_joined.connect(join_session_as_client)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func join_session():
	get_opponent_robot.rpc(GameManager.own_bot.robot_to_dict())
	flow.show_menu("PreFightMenu")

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
func get_opponent_robot(_robot_dict: Dictionary[String,String])-> Robot:
	GameManager.opponent_bot = Robot.robot_from_dict(_robot_dict)
	print("RECIEVED BOT: " + GameManager.opponent_bot.name)
	return null
