extends Resource
class_name Robot

## The least damage a landed attack can do, however high the defender's armor is.
## Keeps two heavily armored bots from fighting forever.
const MIN_HIT_DAMAGE : int = 1

var name : String

var health : int
var armor: int

var attack_power : int

##Percent chance for an attack to hit, clamped to 100
var accuracy:int:
	#Clamp accuracy to 100
	set(val):
		accuracy = clampi(val,0,100)
	get: return accuracy
var speed : int

enum AffectedStat{
	HEALTH,
	ATTACK_POWER,
	ARMOR,
	ACCURACY,
	SPEED
}

var attachments : AttachmentLoadout


func _init(_name: String, _attachments : AttachmentLoadout) -> void:
	name = _name
	attachments = _attachments
	calculate_stats()

## Sets every stat to the total bonus from the attachments. A stat that no attachment raises is 0,
## with two exceptions: a chassis keeps health at [constant AttachmentChassis.MINIMUM_HEALTH] or more,
## and a cortex keeps accuracy at its personality's [constant AttachmentCortex.MINIMUM_ACCURACY] or more.
## Call it after changing [member attachments]. It also restores health lost in a fight,
## and sets [member Attachment.attached_robot] to this robot on every equipped attachment.
func calculate_stats() -> void:
	var _equipped : Array[Attachment] = [attachments.cortex, attachments.chassis, attachments.movement]
	_equipped.append_array(attachments.weapons)
	
	var _totals : Dictionary[AffectedStat,int] = {}
	for _attachment in _equipped:
		#Skip empty slots
		if(not _attachment): continue
		_attachment.attached_robot = self
		for _stat in _attachment.stat_effects:
			_totals[_stat] = _totals.get(_stat, 0) + _attachment.stat_effects[_stat]
	
	health = _totals.get(AffectedStat.HEALTH, 0)
	if(attachments.chassis):
		health = maxi(health, AttachmentChassis.MINIMUM_HEALTH)
	attack_power = _totals.get(AffectedStat.ATTACK_POWER, 0)
	armor = _totals.get(AffectedStat.ARMOR, 0)
	accuracy = _totals.get(AffectedStat.ACCURACY, 0)
	if(attachments.cortex):
		accuracy = maxi(accuracy, attachments.cortex.get_minimum_accuracy())
	speed = _totals.get(AffectedStat.SPEED, 0)

## Puts [param _attachment] on this robot, in the slot for its type, sets its
## [member Attachment.attached_robot] to this robot and recalculates stats with [method calculate_stats].
## If the slot already holds an attachment, that one is unequipped first and stays in the inventory.
## If [param _attachment] is on another robot, it is unequipped from that robot first.
## Weapons: [param _weapon_slot_index] picks which weapon to replace. Leave it at -1 to add the weapon
## in a free slot; with all [constant AttachmentLoadout.WEAPON_COUNT] slots full, nothing changes.
## Returns false, and changes nothing, if the attachment is already on this robot, has no slot type
## (a plain [Attachment]), or there is no free weapon slot.
## Example: [code]GameManager.own_bot.equip_attachment(InventoryManager.items[0])[/code]
func equip_attachment(_attachment : Attachment, _weapon_slot_index : int = -1) -> bool:
	if(not _attachment or _attachment.attached_robot == self): return false

	#Find what the attachment would replace, and refuse before changing anything
	var _replaced : Attachment = null
	if(_attachment is AttachmentCortex):
		_replaced = attachments.cortex
	elif(_attachment is AttachmentChassis):
		_replaced = attachments.chassis
	elif(_attachment is AttachmentMovementEnabler):
		_replaced = attachments.movement
	elif(_attachment is AttachmentWeapon):
		if(_weapon_slot_index >= 0 and _weapon_slot_index < attachments.weapons.size()):
			_replaced = attachments.weapons[_weapon_slot_index]
		elif(attachments.weapons.size() >= AttachmentLoadout.WEAPON_COUNT):
			return false
	else:
		return false

	if(_attachment.attached_robot):
		_attachment.attached_robot.unequip_attachment(_attachment)
	if(_replaced):
		_replaced.attached_robot = null

	if(_attachment is AttachmentCortex):
		attachments.cortex = _attachment
	elif(_attachment is AttachmentChassis):
		attachments.chassis = _attachment
	elif(_attachment is AttachmentMovementEnabler):
		attachments.movement = _attachment
	elif(_replaced):
		attachments.weapons[attachments.weapons.find(_replaced)] = _attachment
	else:
		attachments.weapons.append(_attachment)

	calculate_stats()
	return true

## Takes [param _attachment] off this robot: empties its slot, sets its
## [member Attachment.attached_robot] to null and recalculates stats with [method calculate_stats].
## The attachment stays in the inventory.
## Returns false, and changes nothing, if the attachment isn't equipped on this robot.
## Example: [code]GameManager.own_bot.unequip_attachment(GameManager.own_bot.attachments.weapons[0])[/code]
func unequip_attachment(_attachment : Attachment) -> bool:
	if(not _attachment): return false

	if(attachments.cortex == _attachment):
		attachments.cortex = null
	elif(attachments.chassis == _attachment):
		attachments.chassis = null
	elif(attachments.movement == _attachment):
		attachments.movement = null
	#The weapons array only accepts weapons, so check the type before searching it
	elif(_attachment is AttachmentWeapon and _attachment in attachments.weapons):
		attachments.weapons.erase(_attachment)
	else:
		return false

	_attachment.attached_robot = null
	calculate_stats()
	return true


## Returns the robot as text values, so it can be sent to the other player.
## "attachments" holds the whole loadout as JSON. Read it back with [method robot_from_dict].
## Stats are left out, because they are calculated from the attachments.
func robot_to_dict()->Dictionary[String,String]:
	#Return an empty dict as a default
	var _dict : Dictionary[String,String] = {}
	
	_dict["name"] = name
	
	#Empty slots are left out
	var _loadout_dict : Dictionary = {"weapons": []}
	if(attachments.cortex):
		_loadout_dict["cortex"] = attachments.cortex.attachment_to_dict()
	if(attachments.chassis):
		_loadout_dict["chassis"] = attachments.chassis.attachment_to_dict()
	for _weapon in attachments.weapons:
		_loadout_dict["weapons"].append(_weapon.attachment_to_dict())
	if(attachments.movement):
		_loadout_dict["movement"] = attachments.movement.attachment_to_dict()
	_dict["attachments"] = JSON.stringify(_loadout_dict)
	
	return _dict

## Returns a separate robot with the same stats and attachments, so changing one doesn't change the other.
func copy()->Robot:
	var _copy := Robot.robot_from_dict(robot_to_dict())
	#Health can be lower than what the attachments give, after taking damage
	_copy.health = health
	return _copy

##Do an attack with this robot as the attack and the opponent as the defender.
## A landed attack lowers [param _opponent]'s health, down to 0 at most.
## Returns a dictionary with the results of the attack:
## "attack_landed" (bool) and "damage_taken" (int)
func attack_bot(_opponent:Robot)->Dictionary:
	
	var _results : Dictionary = {}
	
	var _hit : bool = randi_range(0,100) < accuracy
	
	if(_hit):
		_results["attack_landed"] = true
		_results["damage_taken"] = maxi(attack_power-_opponent.armor, MIN_HIT_DAMAGE)
		_opponent.health = maxi(_opponent.health-_results["damage_taken"], 0)
	else:
		_results["attack_landed"] = false
		_results["damage_taken"] = 0
	return _results
	
## Generate a robot with a random name and attachments for testing. Its stats come from the attachments
static func generate_random() ->Robot:
	return Robot.new("ROBOT " + str(randi_range(0,100)),AttachmentLoadout.generate_random_loadout())

static func generate_empty() ->Robot:
	return Robot.new("ROBOT",AttachmentLoadout.new())

static func generate_set_rarity(_rarity:ItemDropManager.Rarity)-> Robot:
	return Robot.new("ROBOT " + str(randi_range(0,100)),AttachmentLoadout.generate_set_rarity_loadout(_rarity))

## Returns a new robot from [param _dict], made by [method robot_to_dict].
## Its stats are calculated from the attachments. A missing loadout is empty, so every stat is 0.
static func robot_from_dict(_dict:Dictionary[String,String])->Robot:
	var _bot = Robot.generate_empty()
	
	_bot.name = _dict.get("name", _bot.name)
	
	var _loadout_dict = JSON.parse_string(_dict.get("attachments", "{}"))
	if(not _loadout_dict is Dictionary):
		return _bot
	
	if(_loadout_dict.has("cortex")):
		_bot.attachments.cortex = AttachmentCortex.new()
		_bot.attachments.cortex.load_from_dict(_loadout_dict["cortex"])
	
	if(_loadout_dict.has("chassis")):
		_bot.attachments.chassis = AttachmentChassis.new()
		_bot.attachments.chassis.load_from_dict(_loadout_dict["chassis"])
	
	for _weapon_dict : Dictionary in _loadout_dict.get("weapons", []):
		var _weapon := AttachmentWeapon.new()
		_weapon.load_from_dict(_weapon_dict)
		_bot.attachments.weapons.append(_weapon)
	
	if(_loadout_dict.has("movement")):
		_bot.attachments.movement = AttachmentMovementEnabler.new()
		_bot.attachments.movement.load_from_dict(_loadout_dict["movement"])
	
	_bot.calculate_stats()
	return _bot
