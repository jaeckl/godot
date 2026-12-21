@tool
extends CheckBox
class_name Win11RadioButton

## WinUI RadioButton. Uses a shared ButtonGroup so only one option stays selected.


func _ready() -> void:
	# RadioButton min width 120; glyph row height 32; ellipse 20.
	custom_minimum_size = Vector2(maxf(custom_minimum_size.x, 120.0), maxf(custom_minimum_size.y, 32.0))
	if text.is_empty():
		text = "RadioButton"
