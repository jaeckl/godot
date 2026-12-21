@tool
extends CheckBox
class_name Win11CheckBox

## WinUI CheckBox.


func _ready() -> void:
	# CheckBoxHeight 32, CheckBoxMinWidth 120, CheckBoxSize 20.
	custom_minimum_size = Vector2(maxf(custom_minimum_size.x, 120.0), maxf(custom_minimum_size.y, 32.0))
	if text.is_empty():
		text = "CheckBox"
