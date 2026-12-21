@tool
class_name Win11CalendarView
extends VBoxContainer

## WinUI CalendarView month grid. Day cells are 40x40.

signal date_selected(year: int, month: int, day: int)

const DAY_SIZE := 40
const MONTHS := ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
const WEEKDAYS := ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]

var year: int = 2026
var month: int = 12
var selected_day: int = 0

var _title: Label
var _grid: GridContainer
var _prev: Button
var _next: Button
var _built := false


func _ready() -> void:
	add_theme_constant_override("separation", 0)
	custom_minimum_size = Vector2(296, 320)
	size_flags_horizontal = SIZE_SHRINK_BEGIN
	var today := Time.get_datetime_dict_from_system()
	if selected_day == 0:
		year = int(today.year)
		month = int(today.month)
	_build()
	_refresh()


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED and _built:
		_refresh()


func select_date(p_year: int, p_month: int, p_day: int) -> void:
	year = p_year
	month = p_month
	selected_day = p_day
	if _built:
		_refresh()


func _build() -> void:
	if _built:
		return
	_built = true
	var header := HBoxContainer.new()
	header.custom_minimum_size = Vector2(0, 40)
	header.add_theme_constant_override("separation", 0)
	add_child(header)
	_title = Label.new()
	_title.size_flags_horizontal = SIZE_EXPAND_FILL
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.theme_type_variation = "BodyStrongLabel"
	header.add_child(_title)
	_prev = _nav_button(_shift_month.bind(-1))
	_next = _nav_button(_shift_month.bind(1))
	header.add_child(_prev)
	header.add_child(_next)
	var rule := HSeparator.new()
	add_child(rule)
	var week := GridContainer.new()
	week.columns = 7
	add_child(week)
	for name in WEEKDAYS:
		var lab := Label.new()
		lab.text = name
		lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lab.custom_minimum_size = Vector2(DAY_SIZE, 28)
		lab.theme_type_variation = "CaptionLabel"
		week.add_child(lab)
	_grid = GridContainer.new()
	_grid.columns = 7
	add_child(_grid)


func _nav_button(callback: Callable) -> Button:
	var button := Button.new()
	button.theme_type_variation = "SubtleButton"
	button.custom_minimum_size = Vector2(32, 32)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(callback)
	return button


func _chevron(up: bool, color: Color) -> ImageTexture:
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	if up:
		_stroke(img, Vector2(2, 8), Vector2(6, 4), color)
		_stroke(img, Vector2(6, 4), Vector2(10, 8), color)
	else:
		_stroke(img, Vector2(2, 4), Vector2(6, 8), color)
		_stroke(img, Vector2(6, 8), Vector2(10, 4), color)
	return ImageTexture.create_from_image(img)


func _stroke(img: Image, a: Vector2, b: Vector2, color: Color) -> void:
	var steps := int(ceil(a.distance_to(b) * 2.0))
	for i in steps + 1:
		var p := a.lerp(b, float(i) / float(maxi(steps, 1)))
		var x := clampi(int(round(p.x)), 0, 11)
		var y := clampi(int(round(p.y)), 0, 11)
		img.set_pixel(x, y, color)


func _shift_month(delta: int) -> void:
	month += delta
	if month < 1:
		month = 12
		year -= 1
	elif month > 12:
		month = 1
		year += 1
	selected_day = 0
	_refresh()


func _refresh() -> void:
	_title.text = "%s %d" % [MONTHS[month - 1], year]
	var ink := get_theme_color("font_color", "Label") if is_inside_tree() else Color(0.1, 0.1, 0.1)
	if _prev:
		_prev.icon = _chevron(true, ink)
		_next.icon = _chevron(false, ink)
	for child in _grid.get_children():
		child.queue_free()
	var first := _weekday(year, month, 1)
	var lead_year := year
	var lead_month := month - 1
	if lead_month < 1:
		lead_month = 12
		lead_year -= 1
	var lead_days := _days_in_month(lead_year, lead_month)
	for i in first:
		_grid.add_child(_day_button(lead_days - first + i + 1, false))
	var count := _days_in_month(year, month)
	for day in range(1, count + 1):
		_grid.add_child(_day_button(day, true))
	var filled := first + count
	var trail := 0
	while filled + trail < 42:
		trail += 1
		_grid.add_child(_day_button(trail, false))


func _day_button(day: int, in_month: bool) -> Button:
	var button := Button.new()
	button.text = str(day)
	button.theme_type_variation = "CalendarDayButton"
	button.custom_minimum_size = Vector2(DAY_SIZE, DAY_SIZE)
	button.focus_mode = Control.FOCUS_NONE
	if not in_month:
		var muted := Color(1, 1, 1, 0.36) if is_inside_tree() and get_theme_color("font_color", "Label").r > 0.5 else Color(0, 0, 0, 0.36)
		button.add_theme_color_override("font_color", muted)
		button.add_theme_color_override("font_disabled_color", muted)
		button.disabled = true
		return button
	var today := Time.get_datetime_dict_from_system()
	var is_today := int(today.year) == year and int(today.month) == month and int(today.day) == day
	var is_selected := selected_day == day
	var dark := false
	if is_inside_tree():
		dark = get_theme_color("font_color", "Label").r > 0.5
	var accent := Color("76b9ed") if dark else Color("005a9e")
	var on_accent := Color.BLACK if dark else Color.WHITE
	if is_today:
		button.add_theme_color_override("font_color", on_accent)
		button.add_theme_color_override("font_hover_color", on_accent)
		button.add_theme_color_override("font_pressed_color", on_accent)
		var fill := StyleBoxFlat.new()
		fill.bg_color = accent
		fill.set_corner_radius_all(20)
		button.add_theme_stylebox_override("normal", fill)
		button.add_theme_stylebox_override("hover", fill)
		button.add_theme_stylebox_override("pressed", fill)
	elif is_selected:
		button.add_theme_color_override("font_color", accent)
		button.add_theme_color_override("font_hover_color", accent)
		button.add_theme_color_override("font_pressed_color", accent)
		var ring := StyleBoxFlat.new()
		ring.bg_color = Color(0, 0, 0, 0)
		ring.border_color = accent
		ring.set_border_width_all(1)
		ring.set_corner_radius_all(4)
		button.add_theme_stylebox_override("normal", ring)
		button.add_theme_stylebox_override("hover", ring)
		button.add_theme_stylebox_override("pressed", ring)
	button.pressed.connect(_choose.bind(day))
	return button


func _choose(day: int) -> void:
	selected_day = day
	_refresh()
	date_selected.emit(year, month, day)


func _days_in_month(p_year: int, p_month: int) -> int:
	var lengths := [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	if p_month == 2 and ((p_year % 4 == 0 and p_year % 100 != 0) or p_year % 400 == 0):
		return 29
	return lengths[p_month - 1]


func _weekday(p_year: int, p_month: int, p_day: int) -> int:
	# Sakamoto, Sunday = 0.
	var offsets := [0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4]
	var y := p_year
	if p_month < 3:
		y -= 1
	return (y + y / 4 - y / 100 + y / 400 + offsets[p_month - 1] + p_day) % 7
