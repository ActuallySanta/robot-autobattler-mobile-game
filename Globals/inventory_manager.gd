extends Node

var items : Array[Item] = []

signal item_added(_item: Item)
signal item_removed(_item:Item)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func add_item_to_inventory(_item:Item)->bool:
	items.append(_item)
	item_added.emit(_item)
	return true

func remove_item_from_inventory(_item:Item)->bool:
	var item_to_remove : Item = items.pop_at(items.find(_item))
	if(item_to_remove):
		item_removed.emit(item_to_remove)
		return true
	else: return false

func get_all_items_of_type(_classType : GDScript)->Array:
	var matches = []
	
	#Loop through every item and check if it is of the correct type for the call
	for item in items:
		if(is_instance_of(item,_classType)):
			matches.append(item)
	
	return matches
