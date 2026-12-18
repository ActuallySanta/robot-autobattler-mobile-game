extends Control
class_name FightMenu

signal fight_finished(player_won: bool)


## Placeholder ending: Surrender passes false, tapping the battle log passes true.
func finish_fight(player_won: bool) -> void:
	fight_finished.emit(player_won)
