extends CanvasLayer
class_name MenuFlow
## Switches between the menus that are children of this layer.
## Which menu leads where is set by the signal connections in game.tscn.

@export var post_match_menu: ResultMenu
@export var item_transfer_menu: ResultMenu


func show_menu(menu_path: NodePath) -> void:
	var target := get_node(menu_path)
	for menu: Control in get_children():
		menu.visible = menu == target


func _on_fight_finished(player_won: bool) -> void:
	post_match_menu.show_result(player_won)
	item_transfer_menu.show_result(player_won)
	show_menu(get_path_to(post_match_menu))
