extends Attachment
class_name AttachmentMovementEnabler

## The dodge (percent chance) every movement enabler gives, on top of its rarity value.
const BASE_DODGE : int = 10

## How many times over a prefix's dodge bonus counts on a movement enabler.
const DODGE_PREFIX_MULTIPLIER : int = 2

func _init() -> void:
	attachment_names = [
		"Tank Treads",
		"Supersonic Thrusters",
		"Piston Actuated Articulation Joints",
		"Used 2002 Toyota Camry"
	]

## Recalculates [member Attachment.stat_effects] like every attachment, then adds this type's own dodge:
## [constant BASE_DODGE] plus the rarity value. Dodge from prefixes counts [constant DODGE_PREFIX_MULTIPLIER] times.
func calculate_stat_addition() -> Dictionary[Robot.AffectedStat,int]:
	super()
	var _prefix_dodge : int = stat_effects.get(Robot.AffectedStat.DODGE, 0)
	stat_effects[Robot.AffectedStat.DODGE] = BASE_DODGE + get_rarity_value(Robot.AffectedStat.DODGE) + _prefix_dodge * DODGE_PREFIX_MULTIPLIER
	return stat_effects

## Returns a movement enabler with a random rarity and a random name.
static func generate_random_attachment() -> AttachmentMovementEnabler:
	return generate_set_rarity_attachment(ItemDropManager.get_rarity())

## Returns a movement enabler of rarity [param _rarity] with a random name.
## It is also added to the inventory.
static func generate_set_rarity_attachment(_rarity : ItemDropManager.Rarity) -> AttachmentMovementEnabler:
	var _attachment := AttachmentMovementEnabler.new()
	_attachment.rarity = _rarity
	_attachment.name = _attachment.attachment_names.pick_random()
	_attachment.update_icon()
	_attachment.add_random_prefixes()
	InventoryManager.add_item_to_inventory(_attachment)
	return _attachment
