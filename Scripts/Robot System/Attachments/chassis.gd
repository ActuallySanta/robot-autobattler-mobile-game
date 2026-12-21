extends Attachment
class_name AttachmentChassis

## The least health a robot with a chassis can have at full health.
## Health bonuses only show once their total is higher than this.
const MINIMUM_HEALTH : int = 10

func _init() -> void:
	attachment_names = [
		"Multi-Threaded Kevlar Chumple",
		"Anti-Magnetic Thimblewomper",
		"X-4500 Smart Cringledingy",
		"Heavy Plated Modular Egringchidler",
	]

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
