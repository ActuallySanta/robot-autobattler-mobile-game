extends Resource
class_name Robot

var name : String

var health : int
var armor: int

var attack_power : int

##Percent chance for an attack to hit, clamped to 100
var accuracy:int:
	#Clamp accuracy to 100
	set(val):
		accuracy = clampi(val,0,100)
	get: return accuracy
var speed : int

func _init(_name: String, _health :int, _armor:int, _accuracy :int ,_speed:int,_attack_power:int) -> void:
	name = _name
	health = _health
	armor = _armor
	accuracy = _accuracy
	speed = _speed
	attack_power = _attack_power


func robot_to_dict()->Dictionary[String,String]:
	#Return an empty dict as a default
	var _dict : Dictionary[String,String] = {}
	
	_dict["health"] = str(health)
	_dict["armor"] = str(armor)
	_dict["accuracy"] = str(accuracy)
	_dict["speed"] = str(speed)
	
	return _dict

##Do an attack with this robot as the attack and the opponent as the defender.
## Returns a dictionary with the results of the attack
func attack_bot(_opponent:Robot)->Dictionary:
	
	var _results : Dictionary = {}
	
	var _hit : bool = randi_range(0,100) < accuracy
	
	if(_hit):
		_results["attack_landed"] = true
		_results["damage_taken"] = attack_power-_opponent.armor
	else:
		_results["attack_landed"] = false
		_results["damage_taken"] = 0
	return _results
	
## Generate a robot with a random name and stats for testing
static func generate_random() ->Robot:
	return Robot.new("ROBOT " + str(randi()),randi(),randi(),randi(),randi(),randi())

static func robot_from_dict(_dict:Dictionary[String,String])->Robot:
	var _bot = Robot.generate_random()
	
	_bot.health = _dict["health"] as int
	_bot.armor = _dict["armor"] as int
	_bot.accuracy = _dict["accuracy"] as int
	_bot.speed = _dict["speed"] as int

	return _bot
