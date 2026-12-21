@tool
extends CheckButton
class_name Win11ToggleSwitch

## WinUI ToggleSwitch. Flipping it applies immediately.

@export var header: String = "":
	set(value):
		header = value
		_refresh_text()


func _init() -> void:
	theme_type_variation = "ToggleSwitch"


func _ready() -> void:
	_refresh_text()
	toggled.connect(func(_on: bool) -> void: _refresh_text())


func _refresh_text() -> void:
	var state := "On" if button_pressed else "Off"
	text = ("%s  %s" % [header, state]).strip_edges() if not header.is_empty() else state
