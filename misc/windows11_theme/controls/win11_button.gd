@tool
extends Button
class_name Win11Button

## WinUI Button. Standard, accent, or subtle.


enum Kind { STANDARD, ACCENT, SUBTLE }

@export var kind: Kind = Kind.STANDARD:
	set(value):
		kind = value
		_apply_kind()


func _ready() -> void:
	# Button content plus ButtonPadding 11,5,11,6 is 32 px tall. Short labels use the 120 px guidance.
	custom_minimum_size.y = maxf(custom_minimum_size.y, 32.0)
	custom_minimum_size.x = maxf(custom_minimum_size.x, 120.0)
	size_flags_horizontal = SIZE_SHRINK_BEGIN
	_apply_kind()


func _apply_kind() -> void:
	match kind:
		Kind.ACCENT:
			theme_type_variation = "AccentButton"
		Kind.SUBTLE:
			theme_type_variation = "SubtleButton"
		_:
			theme_type_variation = ""
