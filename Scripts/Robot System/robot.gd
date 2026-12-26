extends Resource
class_name Robot

## The least damage a landed attack can do, even with no attack power.
const MIN_HIT_DAMAGE : int = 1

## The share of the attacker's attack power that always gets through armor, rounded up.
## Keeps two heavily armored bots from fighting forever.
const MIN_HIT_POWER_SHARE : float = 0.2

## The highest [member accuracy] can go, so attacks can always miss.
const MAX_ACCURACY : int = 80

## The highest [member dodge] can go, so fights still end.
const MAX_DODGE : int = 60

## How many times higher the dodge chance is after the Dodge action.
const DODGE_ACTION_MULTIPLIER : int = 2

## The highest dodge chance after the Dodge action.
const MAX_DODGE_ACTION_CHANCE : int = 90

## The share of a hit's damage that still gets through a block, rounded up.
const BLOCK_DAMAGE_SHARE : float = 0.5

## How strong a random tint's color is, from 0 (white) to 1 (pure color).
## Kept low enough that the figure's light and dark parts stay readable.
const TINT_SATURATION : float = 0.5

## How bright a random tint is, from 0 (black) to 1.
const TINT_BRIGHTNESS : float = 1.0

var name : String

## The color this robot is drawn in. Random for each new robot, and sent to the other player.
## After changing it, call [method RobotFigure.show_robot] on the figures that show this robot.
var tint : Color

var health : int
var armor: int

var attack_power : int

## Percent chance for an attack to hit, clamped to [constant MAX_ACCURACY].
var accuracy:int:
	set(val):
		accuracy = clampi(val,0,MAX_ACCURACY)
	get: return accuracy
var speed : int

## Percent chance to avoid an attack that would have hit, clamped to [constant MAX_DODGE].
var dodge : int:
	set(val):
		dodge = clampi(val,0,MAX_DODGE)

## True after the Dodge action, until the next attack against this robot or its next action.
## While true, [method get_dodge_chance] is higher.
var is_dodging : bool = false

## True after the Block action, until a hit lands on this robot. That hit does less damage
## ([constant BLOCK_DAMAGE_SHARE]), and this robot strikes back.
var is_blocking : bool = false

## Prefix assets save these as numbers, so add new ones at the end.
enum AffectedStat{
	HEALTH,
	ATTACK_POWER,
	ARMOR,
	ACCURACY,
	SPEED,
	DODGE,
}

var attachments : AttachmentLoadout


func _init(_name: String, _attachments : AttachmentLoadout) -> void:
	name = _name
	attachments = _attachments
	tint = generate_random_tint()
	calculate_stats()

## Sets every stat to the total bonus from the attachments. A stat that no attachment raises is 0,
## with two exceptions: a chassis keeps health at [constant AttachmentChassis.MINIMUM_HEALTH] or more,
## and a cortex adds its personality's [constant AttachmentCortex.BASE_ACCURACY] to accuracy.
## Accuracy and dodge stop at [constant MAX_ACCURACY] and [constant MAX_DODGE].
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
	#Add everything up before setting accuracy, because setting it applies the maximum
	var _total_accuracy : int = _totals.get(AffectedStat.ACCURACY, 0)
	if(attachments.cortex):
		_total_accuracy += attachments.cortex.get_base_accuracy()
	accuracy = _total_accuracy
	speed = _totals.get(AffectedStat.SPEED, 0)
	dodge = _totals.get(AffectedStat.DODGE, 0)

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


#region Actions
##Do an attack with this robot as the attack and the opponent as the defender.
## A landed attack lowers [param _opponent]'s health, down to 0 at most.
## Accuracy is rolled first. If the attack would hit, [param _opponent] can still dodge it.
## Either way, it uses up [param _opponent]'s Dodge action.
## A landed attack on a blocking [param _opponent] does less damage and ends the block. If
## [param _opponent] survives, it strikes back with an attack of its own, which can lower this robot's health.
## [param _is_counterattack] is true for that strike, so it can't be answered with another one.
## Returns a dictionary with the results of the attack:
## "action" ("attack"), "attack_landed" (bool), "attack_dodged" (bool), "attack_blocked" (bool),
## "damage_taken" (int) and "counterattack" (the same kind of dictionary, or empty if there was none)
func attack_bot(_opponent:Robot, _is_counterattack : bool = false)->Dictionary:
	
	var _results : Dictionary = {}
	
	_results["action"] = "attack"
	
	var _hit : bool = randi_range(0,100) < accuracy
	
	var _dodged : bool = _hit and randi_range(1,100) <= _opponent.get_dodge_chance()
	_opponent.is_dodging = false
	_results["attack_dodged"] = _dodged
	_results["attack_blocked"] = false
	_results["counterattack"] = {}
	
	if(_hit and not _dodged):
		_results["attack_landed"] = true
		_results["damage_taken"] = get_hit_damage(_opponent)
		if(_opponent.is_blocking):
			_opponent.is_blocking = false
			_results["attack_blocked"] = true
			_results["damage_taken"] = ceili(_results["damage_taken"] * BLOCK_DAMAGE_SHARE)
		_opponent.health = maxi(_opponent.health-_results["damage_taken"], 0)
		
		if(_results["attack_blocked"] and not _is_counterattack and _opponent.health > 0):
			_results["counterattack"] = _opponent.attack_bot(self, true)
	else:
		_results["attack_landed"] = false
		_results["damage_taken"] = 0
	return _results

## Does the Block action: weakens the next hit that lands on this robot and answers it with a
## counterattack, by setting [member is_blocking]. Returns a dictionary with "action" set to "block".
func block_bot(_opponent:Robot)->Dictionary:
	is_blocking = true
	
	var _results : Dictionary = {}
	
	_results["action"] = "block"
	
	return _results

## Returns the damage a landed attack does to [param _opponent]: attack power minus armor,
## but at least [constant MIN_HIT_POWER_SHARE] of attack power and [constant MIN_HIT_DAMAGE].
func get_hit_damage(_opponent:Robot) -> int:
	var _least_damage : int = maxi(ceili(attack_power * MIN_HIT_POWER_SHARE), MIN_HIT_DAMAGE)
	return maxi(attack_power - _opponent.armor, _least_damage)

## Returns the percent chance to avoid an attack right now: [member dodge], or
## [constant DODGE_ACTION_MULTIPLIER] times that after the Dodge action,
## up to [constant MAX_DODGE_ACTION_CHANCE].
func get_dodge_chance() -> int:
	if(not is_dodging): return dodge
	return mini(dodge * DODGE_ACTION_MULTIPLIER, MAX_DODGE_ACTION_CHANCE)

## Does the Dodge action: raises this robot's dodge chance against the next attack, by setting
## [member is_dodging]. Returns a dictionary with "action" set to "dodge".
func dodge_bot(_opponent:Robot)->Dictionary:
	is_dodging = true
	
	var _results : Dictionary = {}
	
	_results["action"] = "dodge"
	
	return _results

## Does one random action against [param _opponent], picked with the cortex's action weights.
## Ends a Dodge action from this robot's last turn. Returns the action's results.
func do_action(_opponent : Robot)->Dictionary:
	is_dodging = false
	var action : ActionWeightTable.Actions = attachments.cortex.action_weights._get_action()
	
	match action:
		ActionWeightTable.Actions.ATTACK:
			return attack_bot(_opponent)
		ActionWeightTable.Actions.DODGE:
			return dodge_bot(_opponent)
		ActionWeightTable.Actions.BLOCK:
			return block_bot(_opponent)
	
	return {}
#endregion

#region Robot Generators
## Returns a random hue with [constant TINT_SATURATION] and [constant TINT_BRIGHTNESS].
## Example: [code]GameManager.own_bot.tint = Robot.generate_random_tint()[/code]
static func generate_random_tint() -> Color:
	return Color.from_hsv(randf(), TINT_SATURATION, TINT_BRIGHTNESS)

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
	#Without a valid tint, the robot keeps the random one it was created with
	_bot.tint = Color.from_string(_dict.get("tint", ""), _bot.tint)
	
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


## Returns the robot as text values, so it can be sent to the other player.
## "attachments" holds the whole loadout as JSON. Read it back with [method robot_from_dict].
## Stats are left out, because they are calculated from the attachments.
func robot_to_dict()->Dictionary[String,String]:
	#Return an empty dict as a default
	var _dict : Dictionary[String,String] = {}
	
	_dict["name"] = name
	_dict["tint"] = tint.to_html(false)
	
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

## Returns a separate robot with the same stats, tint and attachments, so changing one doesn't change the other.
func copy()->Robot:
	var _copy := Robot.robot_from_dict(robot_to_dict())
	#Health can be lower than what the attachments give, after taking damage
	_copy.health = health
	return _copy
#endregion
