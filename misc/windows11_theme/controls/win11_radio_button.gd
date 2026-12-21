@tool
extends CheckBox
class_name Win11RadioButton

## WinUI RadioButton. Uses a shared ButtonGroup so only one option stays selected.


func _ready() -> void:
	if text.is_empty():
		text = "RadioButton"
