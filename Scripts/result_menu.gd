extends Control
class_name ResultMenu
## A screen with a win and a lose version, both laid out in its scene.

signal continued

## Nodes shown only when the player won.
@export var win_nodes: Array[Control] = []
## Nodes shown only when the player lost.
@export var lose_nodes: Array[Control] = []


func show_result(player_won: bool) -> void:
	for node in win_nodes:
		node.visible = player_won
	for node in lose_nodes:
		node.visible = not player_won


func _on_continue_button_pressed() -> void:
	continued.emit()
