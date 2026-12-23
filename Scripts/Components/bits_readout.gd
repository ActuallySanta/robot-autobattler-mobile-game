extends PanelContainer
class_name BitsReadout
## Shows how many bits the player has, next to the bits icon. It keeps itself up to date.
##
## To use it, add bits_readout.tscn to any menu. To change the number from your code:
##     InventoryManager.add_bits(50)     # every readout updates by itself

#region For your code

## Shows [param new_total] as the number of bits. Runs by itself when the player's bits change.
func show_bits(new_total: int) -> void:
	_amount_label.text = str(new_total)

#endregion

#region Internal

@onready var _amount_label: Label = $Content/Amount


func _ready() -> void:
	InventoryManager.bits_changed.connect(show_bits)
	show_bits(InventoryManager.bits)

#endregion
