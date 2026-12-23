extends Attachment
class_name AttachmentCortex

enum Personality{
	AGGRESSIVE = 0,
	DEFENSIVE = 1,
	EVASIVE = 2,
	UNPREDICTABLE = 3,
}

## The least accuracy (percent chance to hit) a robot has with each personality.
## Accuracy bonuses only show once their total is higher than this.
const MINIMUM_ACCURACY : Dictionary[Personality,int] = {
	Personality.AGGRESSIVE: 40,
	Personality.DEFENSIVE: 50,
	Personality.EVASIVE: 60,
	Personality.UNPREDICTABLE: 30,
}

var curr_personality : Personality

var action_weights : ActionWeightTable

func _init() -> void:
	curr_personality = Personality[Personality.keys().pick_random()]
	
	match curr_personality:
		Personality.AGGRESSIVE:
			name = "Berserker Cortex"
		Personality.DEFENSIVE:
			name = "Warden Cortex"
		Personality.EVASIVE:
			name = "Strategist Cortex"
		Personality.UNPREDICTABLE:
			name = "Rogue Cortex"
	
	update_action_weights()
	update_icon()

## Sets [member action_weights] to match [member curr_personality].
## Call it after changing the personality.
func update_action_weights() -> void:
	match curr_personality:
		Personality.AGGRESSIVE:
			action_weights = ActionWeightTable.new(1,1,2)
		Personality.DEFENSIVE:
			action_weights = ActionWeightTable.new(2,1,1)
		Personality.EVASIVE:
			action_weights = ActionWeightTable.new(1,2,1)
		Personality.UNPREDICTABLE:
			action_weights = ActionWeightTable.new(1,1,1)

## Returns a cortex with a random rarity and a random personality, which decides its name.
static func generate_random_attachment() -> AttachmentCortex:
	return generate_set_rarity_attachment(ItemDropManager.get_rarity())

## Returns a cortex of rarity [param _rarity] with a random personality, which decides its name.
## It is also added to the inventory.
static func generate_set_rarity_attachment(_rarity : ItemDropManager.Rarity) -> AttachmentCortex:
	var _attachment := AttachmentCortex.new()
	_attachment.rarity = _rarity
	_attachment.add_random_prefixes()
	InventoryManager.add_item_to_inventory(_attachment)
	return _attachment

## Returns the least accuracy a robot with this cortex can have, set by its personality.
func get_minimum_accuracy() -> int:
	return MINIMUM_ACCURACY.get(curr_personality, 0)

func attachment_to_dict() -> Dictionary:
	var _dict := super()
	_dict["personality"] = curr_personality
	return _dict

func load_from_dict(_dict : Dictionary) -> void:
	super(_dict)
	curr_personality = int(_dict.get("personality", curr_personality)) as Personality
	update_action_weights()
