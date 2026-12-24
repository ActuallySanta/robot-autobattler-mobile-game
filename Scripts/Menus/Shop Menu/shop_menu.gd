extends Control

signal item_bought(_item:Item)

##The amount of time since the last refresh, in seconds
const TIME_BETWEEN_REFRESHES : float = 1.0

const SAVE_PATH = "user://timer_save.cfg"



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visibility_changed.connect(check_to_update_shop)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func check_to_update_shop():
	var config = ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		#This is the first time they've ever openned the shop
		var _curr_time:float = Time.get_unix_time_from_system()
		config.set_value("Timers","start_time",_curr_time)
		update_shop()
	else:
		#Check if enough time has passed to refresh the shop
		var _curr_time:float = Time.get_unix_time_from_system()
		var start_time:float = config.get_value("Timers", "start_time", 0.0)
		
		if(start_time + TIME_BETWEEN_REFRESHES <= _curr_time):
			config.set_value("Timers","start_time",_curr_time)
			update_shop()
		
	pass

func update_shop():
	pass
