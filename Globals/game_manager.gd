extends Node

## How many bots the player has. The main menu's carousel needs one page for each.
const OWN_BOT_COUNT : int = 1

## Every bot the player can pick from. Random for now.
var own_bots : Array[Robot] = []
## Position of [member own_bot] in [member own_bots]. Change it with [method select_own_bot].
var own_bot_index : int = 0
## The bot that fights, picked in the main menu.
var own_bot:Robot
var opponent_bot : Robot

func _ready() -> void:
	for i in OWN_BOT_COUNT:
		own_bots.append(Robot.generate_set_rarity(ItemDropManager.Rarity.COMMON))
	select_own_bot(0)

## Makes the bot at [param bot_index] in [member own_bots] the one that fights.
func select_own_bot(bot_index: int) -> void:
	own_bot_index = bot_index
	own_bot = own_bots[bot_index]
