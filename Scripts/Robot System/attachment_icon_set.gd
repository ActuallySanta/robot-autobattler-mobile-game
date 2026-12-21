extends Resource
class_name AttachmentIconSet
## Pairs each attachment name with the icon that represents it.
##
## Edit the pairs in the Inspector: Resources/Attachment System/attachment_icons.tres.
## From your code:
##     var tank_icon : Texture2D = icon_set.get_icon("Tank Treads")

#region For your code

## The icon for each attachment name. A key must match the attachment's name exactly,
## without its rarity or prefixes.
@export var icons : Dictionary[String,Texture2D] = {}

## Returns the icon for [param attachment_name], or null if it has none.
func get_icon(attachment_name : String) -> Texture2D:
	return icons.get(attachment_name)
#endregion
