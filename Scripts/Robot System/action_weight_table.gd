extends Resource
class_name ActionWeightTable

enum Actions{
	BLOCK,
	DODGE,
	ATTACK,
	NOTHING
}

var action_weights : Dictionary[Actions,int]

func _init(_block_weight:int,_dodge_weight:int,_attack_weight:int) -> void:
	action_weights[Actions.BLOCK] = _block_weight
	action_weights[Actions.DODGE] = _dodge_weight
	action_weights[Actions.ATTACK] = _attack_weight

func _get_action()->Actions:
	
	var _weight_sum : int = 0
	
	for weight in action_weights:
		_weight_sum += action_weights[weight]
	
	#Get a random number within the total weight
	var _roll : int = randi() % _weight_sum
	
	#Get all the raritys, starting with the smallest number
	var _keys := action_weights.keys()
	_keys.reverse()
	
	var _current_weight : int = 0
	
	#Add every weight together, and check if the new weight contains the roll
	for key in _keys:
		_current_weight += action_weights[key]
		if(_roll < _current_weight):
			return key

	return Actions.NOTHING
