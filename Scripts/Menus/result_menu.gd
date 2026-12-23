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
## Optional. Tells the winner how many bits they got.
## "{bits}" in its text is replaced with [constant InventoryManager.FIGHT_WIN_BITS].
@export var bits_reward_label: Label


## Switches to the win or lose version. Doesn't open the screen: see [MenuFlow].
func show_result(player_won: bool) -> void:
	for node in win_nodes:
		node.visible = player_won
	for node in lose_nodes:
		node.visible = not player_won

#endregion

#region Internal

func _ready() -> void:
	if bits_reward_label:
		bits_reward_label.text = bits_reward_label.text.format({"bits": InventoryManager.FIGHT_WIN_BITS})


# Connected in the scene.
func _on_continue_button_pressed() -> void:
	continued.emit()

#endregion
