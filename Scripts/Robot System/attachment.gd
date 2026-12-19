extends Resource
class_name Attachment

enum Prefixes{
	SHARP,
	HEAVY,
	QUICK,
	DURABLE,
	PRECISE,
}

enum Rarity{
	COMMON,
	UNCOMMON,
	RARE,
	VERY_RARE,
	VERY_VERY_RARE,
	MYTHIC,
	LEGENDARY,
	UBER_LEGENDARY,
	TURBO_LEGENDARY,
}

var attached_prefixes : Array[Prefixes] = []

var name : String
var rarity : Rarity

var stat_effects : Dictionary[Robot.AffectedStat,int] = {}

func calculate_stat_addition() -> int:
	return 0
