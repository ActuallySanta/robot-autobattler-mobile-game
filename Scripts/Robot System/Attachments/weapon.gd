extends Attachment
class_name AttachmentWeapon

func _init() -> void:
	attachment_names = [
		"Electro Sword",
		"Power Saw",
		"Just a Gun",
		"Penis Blaster 9000",
		"Power Axe",
		"Acid Gauntlet"
	]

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
