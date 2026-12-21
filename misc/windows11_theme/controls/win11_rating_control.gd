@tool
extends HBoxContainer
class_name Win11RatingControl

## WinUI RatingControl. Click a star to set the rating.

signal value_changed(value: int)

@export var max_rating: int = 5
@export var value: int = 0:
	set(v):
		value = clampi(v, 0, max_rating)
		_refresh()
		value_changed.emit(value)

var _caption: Label
var _stars: Array[Button] = []


func _ready() -> void:
	# RatingControlItemSpacing 8; star font size 32.
	add_theme_constant_override("separation", 8)
	_caption = Label.new()
	_caption.text = "Rating"
	add_child(_caption)
	for i in max_rating:
		var star := Button.new()
		star.theme_type_variation = "SubtleButton"
		star.custom_minimum_size = Vector2(32, 32)
		star.add_theme_font_size_override("font_size", 32)
		star.focus_mode = FOCUS_ALL
		star.pressed.connect(_on_star.bind(i + 1))
		add_child(star)
		_stars.append(star)
	_refresh()


func _on_star(rating: int) -> void:
	value = 0 if value == rating else rating


func _refresh() -> void:
	for i in _stars.size():
		_stars[i].text = "★" if i < value else "☆"
		_stars[i].modulate = Color(1, 1, 1, 1) if i < value else Color(1, 1, 1, 0.72)
