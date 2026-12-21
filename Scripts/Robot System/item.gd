extends Resource
class_name Item

var name : String

## The picture that represents this item in menus, or null when it has none.
## The attachment icons are white, so a TextureRect's Modulate can tint them any color.
@export var icon : Texture2D
