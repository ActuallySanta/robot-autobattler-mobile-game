extends Control

## For your code: the player pressed Next. Placeholder until a real connection moves on.
signal next_pressed
## For your code: the player pressed Back. This also leaves the session, see game.tscn.
signal back_pressed

@export var client : TubeClient

@onready var join_code_label: Label = %JoinCodeLabel
@onready var join_code_edit: LineEdit = %JoinCodeEdit
@onready var code_window: PanelContainer = $Margin/Menu/BottomArea/CodeWindow

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	client.error_raised.connect(display_error)
	#The join code stops working once the session is over
	client.session_left.connect(code_window.hide)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

## Make this client the server/host
func _on_host_button_pressed() -> void:
	client.create_session()
	join_code_label.text = client.session_id


func _on_join_session_button_pressed() -> void:
	client.join_session(join_code_edit.text)
	print("ATTEMPTED TO JOIN")

## Placeholder: moves on without a connection
func _on_next_button_pressed() -> void:
	next_pressed.emit()

func _on_back_button_pressed() -> void:
	back_pressed.emit()

func display_error(_code: TubeClient.SessionError, message: String):
	%StatusLabel.text = "ERROR: " + message
	pass
