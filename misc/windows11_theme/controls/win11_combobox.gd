@tool
extends OptionButton
class_name Win11ComboBox

## WinUI ComboBox.


func _ready() -> void:
	# ComboBoxThemeMinWidth 64, ComboBoxMinHeight 32.
	custom_minimum_size = Vector2(maxf(custom_minimum_size.x, 64.0), maxf(custom_minimum_size.y, 32.0))
	size_flags_horizontal = SIZE_SHRINK_BEGIN
	if item_count == 0:
		add_item("Blue")
		add_item("Green")
		add_item("Red")
		add_item("Yellow")
