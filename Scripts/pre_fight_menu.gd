extends Control
class_name PreFightMenu
## The screen where the player accepts or denies a fight.
##
## From your code:
##     pre_fight_menu.fight_accepted.connect(start_fight)

#region For your code

## The player pressed Accept Fight.
signal fight_accepted
## The player pressed Deny Fight.
signal fight_denied

#endregion

#region Internal: button handlers connected in the scene

func _on_accept_button_pressed() -> void:
	fight_accepted.emit()


func _on_deny_button_pressed() -> void:
	fight_denied.emit()

#endregion
