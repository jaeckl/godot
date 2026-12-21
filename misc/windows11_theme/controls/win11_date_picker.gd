@tool
class_name Win11DatePicker
extends VBoxContainer

## WinUI DatePicker. Min width 296. Columns follow the template: day, month, year.

@export var header: String = "Pick a date"

var year: int = 0
var month: int = 0
var day: int = 0

var _day: Label
var _month: Label
var _year: Label
var _popup: PopupPanel
var _day_list: ItemList
var _month_list: ItemList
var _year_list: ItemList
var _draft_day := 1
var _draft_month := 1
var _draft_year := 2026

const MONTHS := ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]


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
	if _day:
		return
	if not header.is_empty():
		var lab := Label.new()
		lab.text = header
		add_child(lab)
	var face := Button.new()
	face.custom_minimum_size = Vector2(296, 32)
	face.pressed.connect(_open)
	add_child(face)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 0)
	face.add_child(row)
	_day = _column_label()
	_month = _column_label()
	_month.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_year = _column_label()
	row.add_child(_day)
	row.add_child(_spacer())
	row.add_child(_month)
	row.add_child(_spacer())
	row.add_child(_year)
	_day.size_flags_stretch_ratio = 78
	_month.size_flags_stretch_ratio = 132
	_year.size_flags_stretch_ratio = 78
	_popup = PopupPanel.new()
	add_child(_popup)
	_popup.add_child(_flyout())


func _column_label() -> Label:
	var lab := Label.new()
	lab.size_flags_horizontal = SIZE_EXPAND_FILL
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return lab


func _spacer() -> ColorRect:
	var line := ColorRect.new()
	line.custom_minimum_size = Vector2(1, 16)
	line.size_flags_vertical = SIZE_SHRINK_CENTER
	line.color = Color(0.4, 0.4, 0.4, 0.35)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line


func _flyout() -> Control:
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(296, 241)
	box.add_theme_constant_override("separation", 0)
	var cols := HBoxContainer.new()
	cols.custom_minimum_size = Vector2(296, 200)
	cols.size_flags_vertical = SIZE_EXPAND_FILL
	box.add_child(cols)
	_day_list = _list(78)
	_month_list = _list(132)
	_year_list = _list(78)
	cols.add_child(_day_list)
	cols.add_child(_month_list)
	cols.add_child(_year_list)
	var actions := HBoxContainer.new()
	actions.custom_minimum_size = Vector2(0, 41)
	box.add_child(actions)
	var accept := Button.new()
	accept.text = "OK"
	accept.size_flags_horizontal = SIZE_EXPAND_FILL
	accept.pressed.connect(_accept)
	var dismiss := Button.new()
	dismiss.text = "Cancel"
	dismiss.size_flags_horizontal = SIZE_EXPAND_FILL
	dismiss.pressed.connect(func() -> void: _popup.hide())
	actions.add_child(accept)
	actions.add_child(dismiss)
	return box


func _list(width: int) -> ItemList:
	var list := ItemList.new()
	list.custom_minimum_size = Vector2(width, 200)
	list.size_flags_horizontal = SIZE_EXPAND_FILL
	list.fixed_icon_size = Vector2i(0, 0)
	list.add_theme_constant_override("v_separation", 12)
	return list


func _open() -> void:
	var today := Time.get_datetime_dict_from_system()
	_draft_year = year if year > 0 else int(today.year)
	_draft_month = month if month > 0 else int(today.month)
	_draft_day = day if day > 0 else int(today.day)
	_fill_lists()
	_style_popup(_popup)
	var face := get_child(1) as Control
	var rect := face.get_global_rect()
	_popup.popup(Rect2i(Vector2i(rect.position), Vector2i(312, 258)))


func _style_popup(popup: PopupPanel) -> void:
	var dark := is_inside_tree() and get_theme_color("font_color", "Label").r > 0.5
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("2c2c2c") if dark else Color("f9f9f9")
	panel.border_color = Color(0.45, 0.45, 0.45, 0.45)
	panel.set_border_width_all(1)
	panel.set_corner_radius_all(8)
	panel.content_margin_left = 4
	panel.content_margin_top = 4
	panel.content_margin_right = 4
	panel.content_margin_bottom = 4
	panel.shadow_color = Color(0, 0, 0, 0.22)
	panel.shadow_size = 12
	panel.shadow_offset = Vector2(0, 8)
	popup.add_theme_stylebox_override("panel", panel)


func _fill_lists() -> void:
	_day_list.clear()
	for value in range(1, 32):
		_day_list.add_item(str(value))
	_day_list.select(_draft_day - 1)
	_day_list.ensure_current_is_visible()
	_month_list.clear()
	for name in MONTHS:
		_month_list.add_item(name)
	_month_list.select(_draft_month - 1)
	_month_list.ensure_current_is_visible()
	_year_list.clear()
	var start := _draft_year - 50
	for value in range(start, start + 101):
		_year_list.add_item(str(value))
	_year_list.select(50)
	_year_list.ensure_current_is_visible()
	call_deferred("_reveal_selection")


func _reveal_selection() -> void:
	if _day_list:
		_day_list.ensure_current_is_visible()
		_month_list.ensure_current_is_visible()
		_year_list.ensure_current_is_visible()


func _accept() -> void:
	var days := _day_list.get_selected_items()
	var months := _month_list.get_selected_items()
	var years := _year_list.get_selected_items()
	if days.is_empty() or months.is_empty() or years.is_empty():
		return
	day = days[0] + 1
	month = months[0] + 1
	year = int(_year_list.get_item_text(years[0]))
	_refresh_face()
	_popup.hide()


func _refresh_face() -> void:
	if _day == null:
		return
	var unset := day <= 0
	_day.text = "day" if unset else str(day)
	_month.text = "month" if unset else MONTHS[month - 1]
	_year.text = "year" if unset else str(year)
	var color := get_theme_color("font_color", "Label") if is_inside_tree() else Color(0.1, 0.1, 0.1)
	if unset and is_inside_tree():
		color = get_theme_color("font_placeholder_color", "LineEdit")
	for lab in [_day, _month, _year]:
		lab.add_theme_color_override("font_color", color)
	_month.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
