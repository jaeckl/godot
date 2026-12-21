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
	# ToggleSwitch track is 40x20; min width 48; row height follows the 32 px control target.
	custom_minimum_size = Vector2(maxf(custom_minimum_size.x, 48.0), maxf(custom_minimum_size.y, 32.0))
	_refresh_text()
	toggled.connect(func(_on: bool) -> void: _refresh_text())


func _refresh_text() -> void:
	var state := "On" if button_pressed else "Off"
	text = ("%s  %s" % [header, state]).strip_edges() if not header.is_empty() else state
