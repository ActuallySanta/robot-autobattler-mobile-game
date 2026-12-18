extends Node

var own_bot:Robot
var opponent_bot : Robot

func _ready() -> void:
	own_bot = Robot.generate_random()
