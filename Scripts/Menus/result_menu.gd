extends Control
class_name ResultMenu
## A screen with a win and a lose version, both laid out in its scene.
## Used by Post Match and Item Transfer.
##
## From your code:
##     result_menu.show_result(true)     # switch to the win version

#region For your code

## The player pressed Continue.
signal continued

## Nodes shown only when the player won.
@export var win_nodes: Array[Control] = []
## Nodes shown only when the player lost.
@export var lose_nodes: Array[Control] = []


## Switches to the win or lose version. Doesn't open the screen: see [MenuFlow].
func show_result(player_won: bool) -> void:
	for node in win_nodes:
		node.visible = player_won
	for node in lose_nodes:
		node.visible = not player_won

#endregion

#region Internal: button handlers connected in the scene

func _on_continue_button_pressed() -> void:
	continued.emit()

#endregion
