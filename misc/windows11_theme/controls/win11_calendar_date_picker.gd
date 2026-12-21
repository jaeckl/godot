@tool
class_name Win11CalendarDatePicker
extends VBoxContainer

## WinUI CalendarDatePicker. Closed height 32, calendar glyph on the right.

@export var header: String = "Calendar"
@export var placeholder_text: String = "Pick a date"

var year: int = 0
var month: int = 0
var day: int = 0

var _face: Button
var _popup: PopupPanel
var _calendar: Win11CalendarView


func _ready() -> void:
	add_theme_constant_override("separation", 8)
	size_flags_horizontal = SIZE_SHRINK_BEGIN
	_build()
	_refresh_face()


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED:
		_refresh_face()


func open_picker() -> void:
	_open()


func _build() -> void:
	if _face:
		return
	if not header.is_empty():
		var lab := Label.new()
		lab.text = header
		add_child(lab)
	_face = Button.new()
	_face.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_face.custom_minimum_size = Vector2(296, 32)
	_face.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_face.pressed.connect(_open)
	add_child(_face)
	_popup = PopupPanel.new()
	add_child(_popup)
	_calendar = Win11CalendarView.new()
	_calendar.date_selected.connect(_on_date)
	_popup.add_child(_calendar)


func _open() -> void:
	if day > 0:
		_calendar.select_date(year, month, day)
	_style_popup(_popup)
	var rect := _face.get_global_rect()
	_popup.popup(Rect2i(Vector2i(rect.position + Vector2(0, rect.size.y + 4)), Vector2i(328, 448)))


func _style_popup(popup: PopupPanel) -> void:
	var dark := is_inside_tree() and get_theme_color("font_color", "Label").r > 0.5
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("2c2c2c") if dark else Color("f9f9f9")
	panel.border_color = Color(0.45, 0.45, 0.45, 0.45)
	panel.set_border_width_all(1)
	panel.set_corner_radius_all(8)
	panel.content_margin_left = 8
	panel.content_margin_top = 8
	panel.content_margin_right = 8
	panel.content_margin_bottom = 8
	panel.shadow_color = Color(0, 0, 0, 0.22)
	panel.shadow_size = 12
	panel.shadow_offset = Vector2(0, 8)
	popup.add_theme_stylebox_override("panel", panel)


func _on_date(p_year: int, p_month: int, p_day: int) -> void:
	year = p_year
	month = p_month
	day = p_day
	_refresh_face()
	_popup.hide()


func _refresh_face() -> void:
	if _face == null:
		return
	if day <= 0:
		_face.text = placeholder_text
		_face.add_theme_color_override("font_color", get_theme_color("font_placeholder_color", "LineEdit") if is_inside_tree() else Color(0.4, 0.4, 0.4))
	else:
		_face.text = "%d/%d/%d" % [month, day, year]
		_face.remove_theme_color_override("font_color")
	_face.icon = _calendar_glyph()


func _calendar_glyph() -> ImageTexture:
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var color := get_theme_color("font_color", "Label") if is_inside_tree() else Color(0.2, 0.2, 0.2)
	for x in range(1, 11):
		img.set_pixel(x, 2, color)
		img.set_pixel(x, 10, color)
	for y in range(2, 11):
		img.set_pixel(1, y, color)
		img.set_pixel(10, y, color)
	img.set_pixel(3, 1, color)
	img.set_pixel(8, 1, color)
	for x in range(3, 9):
		img.set_pixel(x, 5, color)
	return ImageTexture.create_from_image(img)
