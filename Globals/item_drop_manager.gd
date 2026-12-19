extends Node

enum Rarity{
	COMMON,
	UNCOMMON,
	RARE,
	VERY_RARE,
	VERY_VERY_RARE,
	MYTHIC,
	LEGENDARY,
	UBER_LEGENDARY,
	TURBO_LEGENDARY,
}

var rarity_weights : Dictionary[Rarity,int] ={
	Rarity.COMMON : 5000,
	Rarity.UNCOMMON:2000,
	Rarity.RARE:1500,
	Rarity.VERY_RARE:1000,
	Rarity.VERY_VERY_RARE:800,
	Rarity.MYTHIC:400,
	Rarity.LEGENDARY:100,
	Rarity.UBER_LEGENDARY:60,
	Rarity.TURBO_LEGENDARY:20,
}

var curr_pity_count : int = 0
var soft_pity_increase:int = 6
var hard_pity_count : int = 90

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func get_rarity()-> Rarity:
	
	var _weight_sum : int = 0
	
	for weight in rarity_weights:
		rarity_weights[weight]+=_weight_sum
	
	#Get a random number within the total weight
	var _roll : int = randi() % _weight_sum
	
	#Get all the raritys, starting with the smallest number
	var _keys := rarity_weights.keys()
	_keys.reverse()
	
	var _current_weight : int = 0
	
	#Add every weight together, and check if the new weight contains the roll
	for key in _keys:
		_current_weight += rarity_weights[key]
		if(_roll < _current_weight):
			return key
	
	return Rarity.COMMON
