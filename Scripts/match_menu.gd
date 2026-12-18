extends Control

@export var client : TubeClient

@onready var join_code_label: Label = %JoinCodeLabel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

## Make this client the server/host
func _on_host_button_pressed() -> void:
	client.create_session()
	join_code_label.text = client.session_id
