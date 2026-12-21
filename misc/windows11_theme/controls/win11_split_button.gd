@tool
extends HBoxContainer
class_name Win11SplitButton

## WinUI SplitButton. The main half runs an action; the chevron opens a flyout.

signal pressed

@export var text: String = "SplitButton":
	set(value):
		text = value
		if _action:
			_action.text = text

var _action: Button
var _drop: MenuButton


func _ready() -> void:
	add_theme_constant_override("separation", 1)
	size_flags_horizontal = SIZE_SHRINK_BEGIN
	_action = Button.new()
	_action.text = text
	# SplitButtonPrimaryButtonSize 35, secondary column 35.
	_action.custom_minimum_size = Vector2(120, 32)
	_action.theme_type_variation = "SplitButtonPrimary"
	_action.pressed.connect(func() -> void: pressed.emit())
	add_child(_action)

	_drop = MenuButton.new()
	_drop.custom_minimum_size = Vector2(35, 32)
	_drop.theme_type_variation = "SplitButtonDrop"
	_drop.tooltip_text = "More options"
	_drop.icon = _chevron()
	var popup := _drop.get_popup()
	popup.add_item("Reset")
	popup.add_item("Repeat")
	popup.add_separator()
	popup.add_item("Delete")
	add_child(_drop)


func get_popup() -> PopupMenu:
	return _drop.get_popup()


func _chevron() -> ImageTexture:
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var color := get_theme_color("font_color", "Button") if is_inside_tree() else Color(0.1, 0.1, 0.1, 0.9)
	for i in 5:
		img.set_pixel(3 + i, 4 + i, color)
		img.set_pixel(9 - i, 4 + i, color)
	return ImageTexture.create_from_image(img)
