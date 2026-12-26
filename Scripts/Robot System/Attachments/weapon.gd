extends Attachment
class_name AttachmentWeapon

## The attack power every weapon gives, on top of its rarity value.
const BASE_ATTACK_POWER : int = 5

func _init() -> void:
	attachment_names = [
		"Electro Sword",
		"Power Saw",
		"Just a Gun",
		"Penis Blaster 9000",
		"Power Axe",
		"Acid Gauntlet"
	]

## Recalculates [member Attachment.stat_effects] like every attachment, then adds this type's own attack power:
## [constant BASE_ATTACK_POWER] plus the rarity value. Attack power from prefixes is added on top.
func calculate_stat_addition() -> Dictionary[Robot.AffectedStat,int]:
	super()
	var _prefix_attack_power : int = stat_effects.get(Robot.AffectedStat.ATTACK_POWER, 0)
	stat_effects[Robot.AffectedStat.ATTACK_POWER] = BASE_ATTACK_POWER + get_rarity_value(Robot.AffectedStat.ATTACK_POWER) + _prefix_attack_power
	return stat_effects

## Returns a weapon with a random rarity and a random name.
static func generate_random_attachment() -> AttachmentWeapon:
	return generate_set_rarity_attachment(ItemDropManager.get_rarity())

## Returns a weapon of rarity [param _rarity] with a random name.
## It is also added to the inventory.
static func generate_set_rarity_attachment(_rarity : ItemDropManager.Rarity) -> AttachmentWeapon:
	var _attachment := AttachmentWeapon.new()
	_attachment.rarity = _rarity
	_attachment.name = _attachment.attachment_names.pick_random()
	_attachment.update_icon()
	_attachment.add_random_prefixes()
	InventoryManager.add_item_to_inventory(_attachment)
	return _attachment
