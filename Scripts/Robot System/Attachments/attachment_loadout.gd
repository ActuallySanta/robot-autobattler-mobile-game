extends Resource
class_name AttachmentLoadout

## How many weapons a generated loadout has.
const WEAPON_COUNT : int = 2

## Every place on a robot that holds an attachment. Scenes save these as numbers, so add new ones at the end.
enum Slot{
	CORTEX,
	WEAPON_1,
	WEAPON_2,
	CHASSIS,
	MOVEMENT,
}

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

## Returns the attachment class that fits [param _slot].
## Example: [code]InventoryManager.get_all_items_of_type(AttachmentLoadout.get_slot_type(_slot))[/code]
static func get_slot_type(_slot : Slot) -> GDScript:
	match _slot:
		Slot.CORTEX: return AttachmentCortex
		Slot.CHASSIS: return AttachmentChassis
		Slot.MOVEMENT: return AttachmentMovementEnabler
		_: return AttachmentWeapon

## Returns the position in [member weapons] that [param _slot] stands for, or -1 if it isn't a weapon slot.
## Pass it to [method Robot.equip_attachment] as the weapon slot index.
static func get_weapon_index(_slot : Slot) -> int:
	match _slot:
		Slot.WEAPON_1: return 0
		Slot.WEAPON_2: return 1
		_: return -1
