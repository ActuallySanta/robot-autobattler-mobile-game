extends CanvasLayer
class_name MenuFlow
## Shows one menu at a time. The menus are the children of this layer.
##
## From your code:
##     menu_flow.show_menu(^"FightMenu")     # open any menu by its node name
##     menu_flow.show_fight_result(true)     # go to Post Match as a win
##
## Which button leads where is set by the signal connections in game.tscn.

#region For your code

## Screen shown after a fight.
@export var post_match_menu: ResultMenu
## Screen shown after Post Match.
@export var item_transfer_menu: ResultMenu


## Shows the menu at [param menu_path] (relative to this node) and hides the rest.
func show_menu(menu_path: NodePath) -> void:
	var menu_to_show := get_node(menu_path)
	for menu: Control in get_children():
		if menu != menu_to_show:
			menu.hide()
	# Shown last, because opening a menu can switch to another one right away:
	# a fight with a destroyed bot ends as soon as it opens.
	menu_to_show.show()


## Returns whether the menu at [param menu_path] (relative to this node) is the one on screen.
func is_menu_open(menu_path: NodePath) -> bool:
	return (get_node(menu_path) as Control).visible


## Sets both result screens to their win or lose version, then opens Post Match.
func show_fight_result(player_won: bool) -> void:
	post_match_menu.show_result(player_won)
	item_transfer_menu.show_result(player_won)
	show_menu(get_path_to(post_match_menu))

#endregion


func _on_main_menu_inventory_pressed() -> void:
	show_menu("InventoryMenu")
