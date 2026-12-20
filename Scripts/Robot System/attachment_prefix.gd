extends Resource
class_name AttachmentPrefix

## The word shown in front of the attachment's name.
@export var name: String

## The robot stats this prefix raises. How much depends on the attachment's rarity.
@export var affected_stats : Array[Robot.AffectedStat] = []
