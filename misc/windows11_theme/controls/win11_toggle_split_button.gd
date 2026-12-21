@tool
extends HBoxContainer
class_name Win11ToggleSplitButton

## WinUI ToggleSplitButton. The main half toggles; the chevron opens a flyout.

signal toggled(toggled_on: bool)

@export var text: String = "ToggleSplitButton":
	set(value):
		text = value
		if _action:
			_action.text = text

var button_pressed: bool = false:
	set(value):
		button_pressed = value
		if _action:
			_action.set_pressed_no_signal(value)

var _action: Button
var _drop: MenuButton


func _ready() -> void:
	add_theme_constant_override("separation", 1)
	size_flags_horizontal = SIZE_SHRINK_BEGIN
	_action = Button.new()
	_action.text = text
	_action.toggle_mode = true
	_action.theme_type_variation = "ToggleButton"
	_action.custom_minimum_size = Vector2(120, 32)
	_action.set_pressed_no_signal(button_pressed)
	_action.toggled.connect(_on_toggled)
	add_child(_action)

	_drop = MenuButton.new()
	_drop.custom_minimum_size = Vector2(35, 32)
	_drop.theme_type_variation = "SplitButtonDrop"
	_drop.tooltip_text = "More options"
	_drop.icon = _chevron()
	var popup := _drop.get_popup()
	popup.add_check_item("Bulleted list")
	popup.add_check_item("Numbered list")
	popup.id_pressed.connect(_on_menu)
	add_child(_drop)


func _on_toggled(on: bool) -> void:
	button_pressed = on
	toggled.emit(on)


func _on_menu(id: int) -> void:
	var popup := _drop.get_popup()
	var index := popup.get_item_index(id)
	popup.set_item_checked(index, not popup.is_item_checked(index))
	if not button_pressed:
		_action.button_pressed = true


func _chevron() -> ImageTexture:
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var color := get_theme_color("font_color", "Button") if is_inside_tree() else Color(0.1, 0.1, 0.1, 0.9)
	for i in 5:
		img.set_pixel(3 + i, 4 + i, color)
		img.set_pixel(9 - i, 4 + i, color)
	return ImageTexture.create_from_image(img)
