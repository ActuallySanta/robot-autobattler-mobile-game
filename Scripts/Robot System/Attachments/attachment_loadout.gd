extends Resource
class_name AttachmentLoadout

## How many weapons a generated loadout has.
const WEAPON_COUNT : int = 2

var cortex : AttachmentCortex
var weapons : Array[AttachmentWeapon]
var movement : AttachmentMovementEnabler
var chassis : AttachmentChassis

## Returns a loadout with every slot filled, each attachment with its own random rarity.
static func generate_random_loadout()->AttachmentLoadout:
	var _loadout := AttachmentLoadout.new()
	
	_loadout.cortex = AttachmentCortex.generate_random_attachment()
	_loadout.chassis = AttachmentChassis.generate_random_attachment()
	for i in WEAPON_COUNT:
		_loadout.weapons.append(AttachmentWeapon.generate_random_attachment())
	_loadout.movement = AttachmentMovementEnabler.generate_random_attachment()
	
	return _loadout

## Returns a loadout with every slot filled by attachments of rarity [param _rarity].
static func generate_set_rarity_loadout(_rarity:ItemDropManager.Rarity) -> AttachmentLoadout:
	var _loadout := AttachmentLoadout.new()
	
	_loadout.cortex = AttachmentCortex.generate_set_rarity_attachment(_rarity)
	_loadout.chassis = AttachmentChassis.generate_set_rarity_attachment(_rarity)
	for i in WEAPON_COUNT:
		_loadout.weapons.append(AttachmentWeapon.generate_set_rarity_attachment(_rarity))
	_loadout.movement = AttachmentMovementEnabler.generate_set_rarity_attachment(_rarity)
	
	return _loadout
