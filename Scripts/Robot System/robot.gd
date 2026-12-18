extends Resource
class_name Robot

var name : String

var health : int
var armor: int
var accuracy:int
var speed : int
func _init(_name: String, _health :int, _armor:int, _accuracy :int ,_speed:int) -> void:
	name = _name
	health = _health
	armor = _armor
	accuracy = _accuracy
	speed = _speed


func robot_to_dict()->Dictionary[String,String]:
	#Return an empty dict as a default
	var _dict : Dictionary[String,String] = {}
	
	_dict["health"] = str(health)
	_dict["armor"] = str(armor)
	_dict["accuracy"] = str(accuracy)
	_dict["speed"] = str(speed)
	
	return _dict

## Generate a robot with a random name and stats for testing
static func generate_random() ->Robot:
	return Robot.new("ROBOT " + str(randi()),randi(),randi(),randi(),randi())

static func robot_from_dict(_dict:Dictionary[String,String])->Robot:
	var _bot = Robot.generate_random()
	
	_bot.health = _dict["health"] as int
	_bot.armor = _dict["armor"] as int
	_bot.accuracy = _dict["accuracy"] as int
	_bot.speed = _dict["speed"] as int

	return _bot
