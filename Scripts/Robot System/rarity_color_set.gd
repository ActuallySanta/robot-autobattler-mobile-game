extends Resource
class_name RarityColorSet
## Pairs each rarity with the color that represents it in menus.
##
## Edit the colors in the Inspector: Resources/Attachment System/rarity_colors.tres.
## From your code:
##     var gold : Color = rarity_colors.get_color(ItemDropManager.Rarity.VERY_RARE)

#region For your code

## The color for each rarity.
@export var colors : Dictionary[ItemDropManager.Rarity,Color] = {}

## Returns the color for [param rarity], or white if it has none.
func get_color(rarity : ItemDropManager.Rarity) -> Color:
	return colors.get(rarity, Color.WHITE)
#endregion
