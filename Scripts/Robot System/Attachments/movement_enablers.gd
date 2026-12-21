extends Attachment
class_name AttachmentMovementEnabler

func _init() -> void:
	attachment_names = [
		"Tank Treads",
		"Supersonic Thrusters",
		"Piston Actuated Articulation Joints",
		"Used 2002 Toyota Camry"
	]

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
