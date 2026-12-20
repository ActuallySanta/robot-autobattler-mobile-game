extends Resource
class_name Attachment

enum Prefixes{
	SHARP,
	HEAVY,
	QUICK,
	DURABLE,
	PRECISE,
}


var attached_prefixes : Array[AttachmentPrefix] = []

var name : String
var rarity : ItemDropManager.Rarity

var title : String:
	get:
		var _title := name
		for prefix in attached_prefixes:
			_title += prefix.name + " " + _title
		return _title
	#Make it read only
	set(_value):
		push_warning("Attempted to modify read-only property 'health'")

var stat_effects : Dictionary[Robot.AffectedStat,int] = {}

var rarity_values : Dictionary[ItemDropManager.Rarity,int] ={
	ItemDropManager.Rarity.COMMON : 1,
	ItemDropManager.Rarity.UNCOMMON:2,
	ItemDropManager.Rarity.RARE:4,
	ItemDropManager.Rarity.VERY_RARE:8,
	ItemDropManager.Rarity.VERY_VERY_RARE:16,
	ItemDropManager.Rarity.MYTHIC:32,
	ItemDropManager.Rarity.LEGENDARY:64,
	ItemDropManager.Rarity.UBER_LEGENDARY:128,
	ItemDropManager.Rarity.TURBO_LEGENDARY:256,
}



func _init() -> void:
	rarity = ItemDropManager.get_rarity()
	calculate_stat_addition()
	pass

func calculate_stat_addition() -> Dictionary[Robot.AffectedStat,int]:
	#Loop through every attachment's prefix
	for prefix in attached_prefixes:
		#If the prefix affects multiple stats, loop through all of
		for _stat in prefix.affected_stats:
			#Get the stat and add the amount of weight 
			#that the attachment's rarity can contribute
			stat_effects[_stat] += rarity_values[rarity]
	
	return stat_effects
