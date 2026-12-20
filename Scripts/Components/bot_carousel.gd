extends Control
class_name BotCarousel
## Swipes sideways between pages, one bot per page. The pages are laid out in the scene.
##
## From your code:
##     bot_carousel.page_changed.connect(_on_page_changed)
##     bot_carousel.show_page(0)     # jump to the first page
##
## To add a page, duplicate one under Pages and place it right after the last one.

#region For your code

## The player swiped to another page. [param page_index] starts at 0.
signal page_changed(page_index: int)

## How far to swipe before the page changes, in menu units. A shorter swipe slides back.
@export var swipe_distance: float = 80.0
## Seconds a page takes to slide into place.
@export var slide_seconds: float = 0.2


## Jumps to the page at [param page_index], without sliding or emitting [signal page_changed].
## An index past either end shows the nearest page.
func show_page(page_index: int) -> void:
	_current_page = clampi(page_index, 0, get_page_count() - 1)
	_stop_sliding()
	_pages.position.x = _get_page_offset()


## Returns how many pages the carousel has.
func get_page_count() -> int:
	return _pages.get_child_count()

#endregion

#region Internal

@onready var _pages: Control = $Pages

var _current_page: int = 0
var _is_dragging: bool = false
# How far the finger has moved since the swipe began.
var _drag_distance: float = 0.0
var _slide_tween: Tween


func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)


# Touches arrive here as mouse events too, so this covers phones and desktop.
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_stop_sliding()
			_is_dragging = true
			_drag_distance = 0.0
		elif _is_dragging:
			_finish_swipe()
	elif event is InputEventMouseMotion and _is_dragging:
		_drag_distance += event.relative.x
		_pages.position.x = _get_page_offset() + _drag_distance


# Drops a swipe that was cut off by the menu closing.
func _on_visibility_changed() -> void:
	if not is_visible_in_tree():
		_is_dragging = false
		show_page(_current_page)


func _finish_swipe() -> void:
	_is_dragging = false
	var new_page := _current_page
	if absf(_drag_distance) >= swipe_distance:
		# Swiping left brings in the next page.
		new_page = clampi(_current_page - int(signf(_drag_distance)), 0, get_page_count() - 1)
	
	var page_was_changed := new_page != _current_page
	_current_page = new_page
	_slide_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_slide_tween.tween_property(_pages, ^"position:x", _get_page_offset(), slide_seconds)
	if page_was_changed:
		page_changed.emit(_current_page)


func _stop_sliding() -> void:
	if _slide_tween:
		_slide_tween.kill()


func _get_page_offset() -> float:
	return -(_pages.get_child(_current_page) as Control).position.x

#endregion
