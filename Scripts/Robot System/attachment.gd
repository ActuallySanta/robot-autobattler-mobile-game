extends Item
class_name Attachment

## How many random prefixes a generated attachment gets.
const MIN_PREFIX_COUNT : int = 2

enum Prefixes{
	SHARP,
	HEAVY,
	QUICK,
	DURABLE,
	PRECISE,
	SLIPPERY,
}

## The asset for each prefix, in Resources/Attachment System/Prefixes.
## Open them in the Inspector to change a prefix's name or the stats it raises.
const PREFIX_PATHS : Dictionary[Prefixes,String] = {
	Prefixes.SHARP: "uid://dcoiekcr6tgms",
	Prefixes.HEAVY: "uid://bn0e586tikd46",
	Prefixes.QUICK: "uid://c78s2raeqjb4l",
	Prefixes.DURABLE: "uid://cvbe2t641xbnn",
	Prefixes.PRECISE: "uid://dsxspvatkucav",
	Prefixes.SLIPPERY: "uid://dslpq3ry7fxm2",
}

## The asset that pairs each attachment name with its icon.
## Open Resources/Attachment System/attachment_icons.tres in the Inspector to change an icon.
const ICON_SET_PATH : String = "uid://d4wnnxrbn832"

## How much one bonus adds to health, attack power, armor or speed, for each rarity.
## Each rarity is about 1.2 times the one before it.
const RARITY_VALUES : Dictionary[ItemDropManager.Rarity,int] = {
	ItemDropManager.Rarity.COMMON: 10,
	ItemDropManager.Rarity.UNCOMMON: 12,
	ItemDropManager.Rarity.RARE: 14,
	ItemDropManager.Rarity.VERY_RARE: 17,
	ItemDropManager.Rarity.VERY_VERY_RARE: 21,
	ItemDropManager.Rarity.MYTHIC: 25,
	ItemDropManager.Rarity.LEGENDARY: 30,
	ItemDropManager.Rarity.UBER_LEGENDARY: 36,
	ItemDropManager.Rarity.TURBO_LEGENDARY: 43,
}

## How many percentage points one bonus adds to the stats in [constant PERCENT_STATS], for each rarity.
## Smaller than [constant RARITY_VALUES], because these stats have a maximum
## ([constant Robot.MAX_ACCURACY] and [constant Robot.MAX_DODGE]).
const PERCENT_RARITY_VALUES : Dictionary[ItemDropManager.Rarity,int] = {
	ItemDropManager.Rarity.COMMON: 2,
	ItemDropManager.Rarity.UNCOMMON: 3,
	ItemDropManager.Rarity.RARE: 4,
	ItemDropManager.Rarity.VERY_RARE: 5,
	ItemDropManager.Rarity.VERY_VERY_RARE: 6,
	ItemDropManager.Rarity.MYTHIC: 7,
	ItemDropManager.Rarity.LEGENDARY: 8,
	ItemDropManager.Rarity.UBER_LEGENDARY: 9,
	ItemDropManager.Rarity.TURBO_LEGENDARY: 10,
}

## The stats that are a percent chance, so they use [constant PERCENT_RARITY_VALUES].
const PERCENT_STATS : Array[Robot.AffectedStat] = [
	Robot.AffectedStat.ACCURACY,
	Robot.AffectedStat.DODGE,
]

var attachment_names : Array[String]

var attached_prefixes : Array[AttachmentPrefix] = []


var rarity : ItemDropManager.Rarity

## The robot this attachment is equipped on, or null when it is only in the inventory.
## [method Robot.calculate_stats] sets it for every equipped attachment.
## Set it to null when you take the attachment off a robot.
var attached_robot : Robot:
	get:
		return _attached_robot_reference.get_ref() if _attached_robot_reference else null
	set(value):
		_attached_robot_reference = weakref(value) if value else null

# Held as a weak reference: the robot already holds this attachment, and two
# resources holding each other would never be freed.
var _attached_robot_reference : WeakRef = null

var title : String:
	get:
		var _title := name
		
		for prefix in attached_prefixes:
			_title = prefix.name + " " + _title
		
		_title = str(ItemDropManager.Rarity.find_key(rarity)).to_lower().capitalize() + " "+ _title
		return _title
	#Make it read only
	set(_value):
		push_warning("Attempted to modify read-only property 'title'")

var stat_effects : Dictionary[Robot.AffectedStat,int] = {}

## Returns a plain attachment without a name. Each attachment type overrides this to return its own type.
## The rarity is random.
static func generate_random_attachment() -> Attachment:
	return generate_set_rarity_attachment(ItemDropManager.get_rarity())

## Returns a plain attachment without a name. Each attachment type overrides this to return its own type.
## The rarity is [param _rarity]. It is also added to the inventory.
static func generate_set_rarity_attachment(_rarity : ItemDropManager.Rarity) -> Attachment:
	var _attachment := Attachment.new()
	_attachment.rarity = _rarity
	_attachment.add_random_prefixes()
	InventoryManager.add_item_to_inventory(_attachment)
	return _attachment

## Adds [constant MIN_PREFIX_COUNT] random prefixes, then updates [member stat_effects].
## The same prefix can be picked more than once, and its bonus then counts each time.
func add_random_prefixes() -> void:
	for i in MIN_PREFIX_COUNT:
		attached_prefixes.append(load(PREFIX_PATHS[PREFIX_PATHS.keys().pick_random()]))
	calculate_stat_addition()

## Sets [member Item.icon] to the icon paired with this attachment's name, or null if it has none.
## Call it after changing the name.
func update_icon() -> void:
	var _icon_set : AttachmentIconSet = load(ICON_SET_PATH)
	icon = _icon_set.get_icon(name)

## Returns this attachment's data using only types that can be turned into JSON.
func attachment_to_dict() -> Dictionary:
	var _prefixes : Array = []
	for prefix in attached_prefixes:
		_prefixes.append({"name": prefix.name, "affected_stats": prefix.affected_stats})
	
	return {"name": name, "rarity": rarity, "prefixes": _prefixes}

## Replaces this attachment's data with [param _dict], made by [method attachment_to_dict].
## Missing fields keep their current value, except prefixes, which are cleared.
func load_from_dict(_dict : Dictionary) -> void:
	name = _dict.get("name", name)
	update_icon()
	#JSON turns every number into a float, so convert them back
	rarity = int(_dict.get("rarity", rarity)) as ItemDropManager.Rarity
	
	attached_prefixes.clear()
	for _prefix_dict : Dictionary in _dict.get("prefixes", []):
		var _prefix := AttachmentPrefix.new()
		_prefix.name = _prefix_dict.get("name", "")
		for _stat in _prefix_dict.get("affected_stats", []):
			_prefix.affected_stats.append(int(_stat) as Robot.AffectedStat)
		attached_prefixes.append(_prefix)
	
	calculate_stat_addition()

## Returns how much one bonus to [param _stat] is worth at this attachment's rarity:
## percentage points for accuracy and dodge, plain points for every other stat.
## Example: [code]weapon.get_rarity_value(Robot.AffectedStat.ATTACK_POWER)[/code]
func get_rarity_value(_stat : Robot.AffectedStat) -> int:
	if(_stat in PERCENT_STATS): return PERCENT_RARITY_VALUES[rarity]
	return RARITY_VALUES[rarity]

## Recalculates [member stat_effects] from the attached prefixes and the rarity, and returns it.
func calculate_stat_addition() -> Dictionary[Robot.AffectedStat,int]:
	#Start over, so calling this twice doesn't add everything twice
	stat_effects.clear()
	#Loop through every attachment's prefix
	for prefix in attached_prefixes:
		#If the prefix affects multiple stats, loop through all of
		for _stat in prefix.affected_stats:
			#Get the stat and add the amount of weight 
			#that the attachment's rarity can contribute
			stat_effects[_stat] = stat_effects.get(_stat, 0) + get_rarity_value(_stat)
	
	return stat_effects
