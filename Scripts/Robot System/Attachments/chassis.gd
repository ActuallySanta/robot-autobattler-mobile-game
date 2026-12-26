extends Attachment
class_name AttachmentChassis

## The least health a robot with a chassis can have at full health.
## Health bonuses only show once their total is higher than this.
const MINIMUM_HEALTH : int = 40

## The armor every chassis gives, on top of its rarity value.
const BASE_ARMOR : int = 0

func _init() -> void:
	attachment_names = [
		"Multi-Threaded Kevlar Chumple",
		"Anti-Magnetic Thimblewomper",
		"X-4500 Smart Cringledingy",
		"Heavy Plated Modular Egringchidler",
	]

## Recalculates [member Attachment.stat_effects] like every attachment, then adds this type's own armor:
## [constant BASE_ARMOR] plus the rarity value. Armor from prefixes is added on top.
func calculate_stat_addition() -> Dictionary[Robot.AffectedStat,int]:
	super()
	var _prefix_armor : int = stat_effects.get(Robot.AffectedStat.ARMOR, 0)
	stat_effects[Robot.AffectedStat.ARMOR] = BASE_ARMOR + get_rarity_value(Robot.AffectedStat.ARMOR) + _prefix_armor
	return stat_effects

## Returns a chassis with a random rarity and a random name.
static func generate_random_attachment() -> AttachmentChassis:
	return generate_set_rarity_attachment(ItemDropManager.get_rarity())

## Returns a chassis of rarity [param _rarity] with a random name.
## It is also added to the inventory.
static func generate_set_rarity_attachment(_rarity : ItemDropManager.Rarity) -> AttachmentChassis:
	var _attachment := AttachmentChassis.new()
	_attachment.rarity = _rarity
	_attachment.name = _attachment.attachment_names.pick_random()
	_attachment.update_icon()
	_attachment.add_random_prefixes()
	InventoryManager.add_item_to_inventory(_attachment)
	return _attachment
