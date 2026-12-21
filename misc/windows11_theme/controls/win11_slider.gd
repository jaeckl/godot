@tool
extends HSlider
class_name Win11Slider

## WinUI Slider.


func _ready() -> void:
	min_value = 0
	max_value = 100
	step = 1
	# SliderHorizontalHeight 32.
	custom_minimum_size = Vector2(maxf(custom_minimum_size.x, 200.0), maxf(custom_minimum_size.y, 32.0))
	size_flags_horizontal = SIZE_EXPAND_FILL
