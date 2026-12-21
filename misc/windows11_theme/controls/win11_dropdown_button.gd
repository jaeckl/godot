@tool
extends MenuButton
class_name Win11DropDownButton

## WinUI DropDownButton: a button with a chevron that opens a flyout.


func _ready() -> void:
	flat = false
	custom_minimum_size.y = maxf(custom_minimum_size.y, 32.0)
	custom_minimum_size.x = maxf(custom_minimum_size.x, 120.0)
	size_flags_horizontal = SIZE_SHRINK_BEGIN
	icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_theme_constant_override("h_separation", 8)
	icon = _chevron()
	if text.is_empty():
		text = "DropDownButton"
	if get_popup().item_count == 0:
		get_popup().add_item("Reset")
		get_popup().add_item("Repeat")
		get_popup().add_item("Delete")


func _chevron() -> ImageTexture:
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var color := get_theme_color("font_color", "Button") if is_inside_tree() else Color(0.1, 0.1, 0.1, 0.9)
	for i in 5:
		img.set_pixel(3 + i, 4 + i, color)
		img.set_pixel(9 - i, 4 + i, color)
	return ImageTexture.create_from_image(img)
