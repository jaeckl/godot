@tool
extends Button
class_name Win11ToggleButton

## WinUI ToggleButton. Stays pressed while on.


func _init() -> void:
	toggle_mode = true
	theme_type_variation = "ToggleButton"


func _ready() -> void:
	custom_minimum_size.y = maxf(custom_minimum_size.y, 32.0)
	custom_minimum_size.x = maxf(custom_minimum_size.x, 120.0)
	size_flags_horizontal = SIZE_SHRINK_BEGIN
	if text.is_empty():
		text = "ToggleButton"
