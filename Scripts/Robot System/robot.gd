extends Resource
class_name Robot

## The least damage a landed attack can do, however high the defender's armor is.
## Keeps two heavily armored bots from fighting forever.
const MIN_HIT_DAMAGE : int = 1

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

enum AffectedStat{
	HEALTH,
	ATTACK_POWER,
	ARMOR,
	ACCURACY,
	SPEED
}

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
	
	_dict["name"] = name
	_dict["health"] = str(health)
	_dict["armor"] = str(armor)
	_dict["accuracy"] = str(accuracy)
	_dict["speed"] = str(speed)
	_dict["attack_power"] = str(attack_power)
	
	return _dict

## Returns a separate robot with the same stats, so changing one doesn't change the other.
func copy()->Robot:
	return Robot.new(name,health,armor,accuracy,speed,attack_power)

##Do an attack with this robot as the attack and the opponent as the defender.
## A landed attack lowers [param _opponent]'s health, down to 0 at most.
## Returns a dictionary with the results of the attack:
## "attack_landed" (bool) and "damage_taken" (int)
func attack_bot(_opponent:Robot)->Dictionary:
	
	var _results : Dictionary = {}
	
	var _hit : bool = randi_range(0,100) < accuracy
	
	if(_hit):
		_results["attack_landed"] = true
		_results["damage_taken"] = maxi(attack_power-_opponent.armor, MIN_HIT_DAMAGE)
		_opponent.health = maxi(_opponent.health-_results["damage_taken"], 0)
	else:
		_results["attack_landed"] = false
		_results["damage_taken"] = 0
	return _results
	
## Generate a robot with a random name and stats for testing
static func generate_random() ->Robot:
	return Robot.new("ROBOT " + str(randi()),randi_range(0,100),randi_range(0,100),randi_range(0,100),randi_range(0,100),randi_range(0,100))

static func robot_from_dict(_dict:Dictionary[String,String])->Robot:
	var _bot = Robot.generate_random()
	
	_bot.name = _dict.get("name", _bot.name)
	_bot.health = _dict["health"] as int
	_bot.armor = _dict["armor"] as int
	_bot.accuracy = _dict["accuracy"] as int
	_bot.speed = _dict["speed"] as int
	_bot.attack_power = _dict.get("attack_power", str(_bot.attack_power)) as int

	return _bot
