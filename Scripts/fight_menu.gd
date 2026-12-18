extends Control
class_name FightMenu
## The screen shown while a fight is in progress.
##
## From your code:
##     fight_menu.finish_fight(true)     # end the fight, the player won

#region For your code

## The fight ended. [param player_won] is false if the player lost or surrendered.
signal fight_finished(player_won: bool)


## Ends the fight and moves on to the result screens.
## Placeholder use in the scene: Surrender passes false, tapping the battle log passes true.
func finish_fight(player_won: bool) -> void:
	fight_finished.emit(player_won)

#endregion
