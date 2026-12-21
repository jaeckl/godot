@tool
extends OptionButton
class_name Win11ComboBox

## WinUI ComboBox.


func _ready() -> void:
	custom_minimum_size = Vector2(maxf(custom_minimum_size.x, 200.0), maxf(custom_minimum_size.y, 32.0))
	if item_count == 0:
		add_item("Blue")
		add_item("Green")
		add_item("Red")
		add_item("Yellow")
