extends Control
class_name FightModeMenu
## The screen where the player picks between PVP and an offline fight.
##
## From your code:
##     fight_mode_menu.offline_fight_pressed.connect(start_offline_fight)
##
## PVP and Back are connected in game.tscn. Offline Fight just emits its signal so far.

#region For your code

## The player pressed PVP.
signal pvp_pressed
## The player pressed Offline Fight. Placeholder: not connected yet.
signal offline_fight_pressed
## The player pressed Back.
signal back_pressed

#endregion

#region Internal: button handlers connected in the scene

func _on_pvp_button_pressed() -> void:
	pvp_pressed.emit()


func _on_offline_fight_button_pressed() -> void:
	offline_fight_pressed.emit()


func _on_back_button_pressed() -> void:
	back_pressed.emit()

#endregion
