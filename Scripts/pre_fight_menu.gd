extends Control
class_name PreFightMenu

signal fight_accepted
signal fight_denied


func _on_accept_button_pressed() -> void:
	fight_accepted.emit()


func _on_deny_button_pressed() -> void:
	fight_denied.emit()
