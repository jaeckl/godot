@tool
extends LinkButton
class_name Win11HyperlinkButton

## WinUI HyperlinkButton. Looks like a link and is used for navigation.


func _ready() -> void:
	theme_type_variation = "HyperlinkButton"
	underline = UNDERLINE_MODE_ON_HOVER
	custom_minimum_size.y = maxf(custom_minimum_size.y, 32.0)
	if text.is_empty():
		text = "HyperlinkButton"
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
