@tool
class_name Win11TimePicker
extends VBoxContainer

## WinUI TimePicker. Min width 242. 12-hour clock by default.

@export var header: String = ""
@export var minute_increment: int = 1
@export var use_24_hour: bool = false

var hour: int = -1
var minute: int = -1

var _hour: Label
var _minute: Label
var _period: Label
var _popup: PopupPanel
var _hour_list: ItemList
var _minute_list: ItemList
var _period_list: ItemList


func _ready() -> void:
	add_theme_constant_override("separation", 8)
	size_flags_horizontal = SIZE_SHRINK_BEGIN
	minute_increment = maxi(1, minute_increment)
	_build()
	_refresh_face()


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED:
		_refresh_face()


func open_picker() -> void:
	_open()


func set_time(p_hour: int, p_minute: int) -> void:
	hour = clampi(p_hour, 0, 23)
	minute = clampi(p_minute, 0, 59)
	if _hour:
		_refresh_face()


func _build() -> void:
	if _hour:
		return
	if not header.is_empty():
		var lab := Label.new()
		lab.text = header
		add_child(lab)
	var face := Button.new()
	face.custom_minimum_size = Vector2(242, 32)
	face.pressed.connect(_open)
	add_child(face)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 0)
	face.add_child(row)
	_hour = _column_label()
	_minute = _column_label()
	row.add_child(_hour)
	row.add_child(_spacer())
	row.add_child(_minute)
	if not use_24_hour:
		_period = _column_label()
		row.add_child(_spacer())
		row.add_child(_period)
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
	box.custom_minimum_size = Vector2(242, 241)
	box.add_theme_constant_override("separation", 0)
	var cols := HBoxContainer.new()
	cols.custom_minimum_size = Vector2(242, 200)
	box.add_child(cols)
	_hour_list = _list()
	_minute_list = _list()
	cols.add_child(_hour_list)
	cols.add_child(_minute_list)
	if not use_24_hour:
		_period_list = _list()
		cols.add_child(_period_list)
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


func _list() -> ItemList:
	var list := ItemList.new()
	list.custom_minimum_size = Vector2(72, 200)
	list.size_flags_horizontal = SIZE_EXPAND_FILL
	list.add_theme_constant_override("v_separation", 12)
	return list


func _open() -> void:
	_hour_list.clear()
	if use_24_hour:
		for value in range(24):
			_hour_list.add_item("%02d" % value)
	else:
		for value in range(1, 13):
			_hour_list.add_item(str(value))
	_minute_list.clear()
	var minute_value := 0
	while minute_value < 60:
		_minute_list.add_item("%02d" % minute_value)
		minute_value += minute_increment
	if not use_24_hour:
		_period_list.clear()
		_period_list.add_item("AM")
		_period_list.add_item("PM")
	var now := Time.get_time_dict_from_system()
	var shown_hour := hour if hour >= 0 else int(now.hour)
	var shown_minute := minute if minute >= 0 else int(now.minute)
	if use_24_hour:
		_hour_list.select(shown_hour)
	else:
		var hour12 := shown_hour % 12
		if hour12 == 0:
			hour12 = 12
		_hour_list.select(hour12 - 1)
		_period_list.select(0 if shown_hour < 12 else 1)
	var minute_index := int(shown_minute / minute_increment)
	_minute_list.select(clampi(minute_index, 0, _minute_list.item_count - 1))
	_hour_list.ensure_current_is_visible()
	_minute_list.ensure_current_is_visible()
	if _period_list:
		_period_list.ensure_current_is_visible()
	call_deferred("_reveal_selection")
	_style_popup(_popup)
	var face := get_child(0 if header.is_empty() else 1) as Control
	var rect := face.get_global_rect()
	_popup.popup(Rect2i(Vector2i(rect.position), Vector2i(258, 258)))


func _reveal_selection() -> void:
	if _hour_list:
		_hour_list.ensure_current_is_visible()
		_minute_list.ensure_current_is_visible()
		if _period_list:
			_period_list.ensure_current_is_visible()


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


func _accept() -> void:
	var hours := _hour_list.get_selected_items()
	var minutes := _minute_list.get_selected_items()
	if hours.is_empty() or minutes.is_empty():
		return
	if use_24_hour:
		hour = hours[0]
	else:
		var hour12 := hours[0] + 1
		var pm := _period_list.get_selected_items()
		var is_pm := not pm.is_empty() and pm[0] == 1
		if hour12 == 12:
			hour = 12 if is_pm else 0
		else:
			hour = hour12 + (12 if is_pm else 0)
	minute = int(_minute_list.get_item_text(minutes[0]))
	_refresh_face()
	_popup.hide()


func _refresh_face() -> void:
	if _hour == null:
		return
	var unset := hour < 0
	var color := get_theme_color("font_color", "Label") if is_inside_tree() else Color(0.1, 0.1, 0.1)
	if unset and is_inside_tree():
		color = get_theme_color("font_placeholder_color", "LineEdit")
	if unset:
		_hour.text = "hour"
		_minute.text = "minute"
		if _period:
			_period.text = "AM"
	elif use_24_hour:
		_hour.text = "%02d" % hour
		_minute.text = "%02d" % minute
	else:
		var hour12 := hour % 12
		if hour12 == 0:
			hour12 = 12
		_hour.text = str(hour12)
		_minute.text = "%02d" % minute
		if _period:
			_period.text = "AM" if hour < 12 else "PM"
	_hour.add_theme_color_override("font_color", color)
	_minute.add_theme_color_override("font_color", color)
	if _period:
		_period.add_theme_color_override("font_color", color)
