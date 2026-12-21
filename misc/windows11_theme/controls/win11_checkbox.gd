@tool
extends CheckBox
class_name Win11CheckBox

## WinUI CheckBox.


func _ready() -> void:
	if text.is_empty():
		text = "CheckBox"
