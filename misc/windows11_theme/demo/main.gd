extends Control

## Demo laid out like WinUI 3 Gallery control pages:
## Button, CheckBox, TextBox, Slider, ComboBox, TabView, MenuBar,
## ScrollViewer, ToolTip. Theme toggle matches Gallery settings.

const LIGHT_THEME := "res://theme/windows11_light.tres"
const DARK_THEME := "res://theme/windows11_dark.tres"

var _dark := false
var _wallpaper: ColorRect
var _mica: ColorRect
var _root_theme_host: Control
var _menu_button: MenuButton
var _file_menu: MenuButton
var _capture := false
var _nav_buttons: Array[Button] = []
var _tab_bar: TabBar
var _tab_pages: Array[Control] = []
var _tab_host: Control
var _tab_count := 0
var _add_tab_button: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_capture = OS.get_cmdline_user_args().has("--capture")
	_build_ui()
	_apply_theme(false)
	if _capture:
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		_save_shot("light")
		_apply_theme(true)
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		_save_shot("dark")
		_apply_theme(false)
		_open_menu_for_capture()
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		_save_shot("light-menu")
		get_tree().quit()


func _build_ui() -> void:
	_wallpaper = ColorRect.new()
	_wallpaper.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_wallpaper.material = _shader_mat("res://demo/wallpaper.gdshader")
	add_child(_wallpaper)

	var backbuffer := BackBufferCopy.new()
	backbuffer.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(backbuffer)

	_mica = ColorRect.new()
	_mica.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_mica.material = _shader_mat("res://demo/mica.gdshader")
	add_child(_mica)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 40)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_right", 40)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)

	var window := PanelContainer.new()
	window.theme_type_variation = "WindowPanel"
	margin.add_child(window)

	var shell := VBoxContainer.new()
	shell.add_theme_constant_override("separation", 0)
	window.add_child(shell)

	shell.add_child(_title_bar())
	shell.add_child(_command_bar())

	var body := HBoxContainer.new()
	body.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 0)
	shell.add_child(body)
	body.add_child(_nav())
	body.add_child(_content())


func _title_bar() -> Control:
	var bar := MarginContainer.new()
	bar.add_theme_constant_override("margin_left", 16)
	bar.add_theme_constant_override("margin_right", 12)
	bar.add_theme_constant_override("margin_top", 12)
	bar.add_theme_constant_override("margin_bottom", 4)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	bar.add_child(row)
	var title := Label.new()
	title.text = "WinUI Gallery comparison"
	title.theme_type_variation = "BodyStrongLabel"
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(title)
	var toggle := Button.new()
	toggle.name = "ThemeToggle"
	toggle.text = "Toggle theme"
	toggle.theme_type_variation = "SubtleButton"
	toggle.pressed.connect(_on_toggle_theme)
	row.add_child(toggle)
	return bar


func _command_bar() -> Control:
	var wrap := MarginContainer.new()
	wrap.add_theme_constant_override("margin_left", 12)
	wrap.add_theme_constant_override("margin_right", 12)
	wrap.add_theme_constant_override("margin_top", 4)
	wrap.add_theme_constant_override("margin_bottom", 8)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	wrap.add_child(row)

	_file_menu = _app_bar_menu("File", ["New", "Open", "Save", "-", "Exit"])
	row.add_child(_file_menu)
	row.add_child(_app_bar_menu("Edit", ["Undo", "Redo", "-", "Cut", "Copy", "Paste"]))
	row.add_child(_app_bar_menu("View", ["Zoom in", "Zoom out", "Reset zoom"]))

	var sep_wrap := CenterContainer.new()
	sep_wrap.custom_minimum_size = Vector2(20, 36)
	var sep := ColorRect.new()
	sep.custom_minimum_size = Vector2(1, 18)
	sep.color = Color(1, 1, 1, 0.18)
	sep.set_meta("separator", true)
	sep_wrap.add_child(sep)
	row.add_child(sep_wrap)

	for kind in ["save", "share", "undo", "redo"]:
		var icon_btn := Button.new()
		icon_btn.theme_type_variation = "AppBarButton"
		icon_btn.custom_minimum_size = Vector2(36, 36)
		icon_btn.set_meta("glyph", kind)
		icon_btn.tooltip_text = kind.capitalize()
		row.add_child(icon_btn)
	return wrap


func _app_bar_menu(title: String, items: Array) -> MenuButton:
	var button := MenuButton.new()
	button.text = title
	button.flat = true
	button.theme_type_variation = "AppBarButton"
	var popup := button.get_popup()
	var id := 0
	for item in items:
		if str(item) == "-":
			popup.add_separator()
		else:
			popup.add_item(str(item), id)
			id += 1
	return button


func _nav() -> Control:
	var nav := PanelContainer.new()
	nav.theme_type_variation = "LayerPanel"
	nav.custom_minimum_size = Vector2(220, 0)
	nav.size_flags_vertical = SIZE_EXPAND_FILL
	var pad := MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 8)
	pad.add_theme_constant_override("margin_top", 12)
	pad.add_theme_constant_override("margin_right", 8)
	pad.add_theme_constant_override("margin_bottom", 12)
	nav.add_child(pad)
	var box := VBoxContainer.new()
	box.size_flags_vertical = SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 2)
	pad.add_child(box)
	_nav_buttons.clear()
	for item in [
		["Home", "home"],
		["Button", "button"],
		["CheckBox", "checkbox"],
		["TextBox", "textbox"],
		["Slider", "slider"],
		["ComboBox", "combobox"],
		["TabView", "tabview"],
		["Menus", "menus"],
		["Scroll", "scroll"],
	]:
		box.add_child(_nav_item(str(item[0]), str(item[1])))
	var spacer := Control.new()
	spacer.size_flags_vertical = SIZE_EXPAND_FILL
	box.add_child(spacer)
	box.add_child(_nav_item("Settings", "settings"))
	return nav


func _nav_item(label: String, glyph: String) -> Button:
	var b := Button.new()
	b.text = label
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.theme_type_variation = "SubtleButton"
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 36)
	b.set_meta("glyph", glyph)
	_nav_buttons.append(b)
	return b


func _content() -> Control:
	var layer := PanelContainer.new()
	layer.theme_type_variation = "LayerPanel"
	layer.size_flags_horizontal = SIZE_EXPAND_FILL
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layer.add_child(scroll)
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_left", 36)
	pad.add_theme_constant_override("margin_top", 28)
	pad.add_theme_constant_override("margin_right", 36)
	pad.add_theme_constant_override("margin_bottom", 32)
	scroll.add_child(pad)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 16)
	pad.add_child(col)

	var h := Label.new()
	h.text = "Basic input"
	h.theme_type_variation = "SubtitleLabel"
	col.add_child(h)
	var cap := Label.new()
	cap.text = "Samples follow WinUI 3 Gallery pages for Button, CheckBox, TextBox, Slider, ComboBox, TabView, MenuBar, ScrollViewer, and ToolTip."
	cap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cap.theme_type_variation = "CaptionLabel"
	col.add_child(cap)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	col.add_child(grid)
	grid.add_child(_card_buttons())
	grid.add_child(_card_checks())
	grid.add_child(_card_text())
	grid.add_child(_card_slider())
	grid.add_child(_card_combo_tabs())
	grid.add_child(_card_scroll_tip())
	return layer


func _card(title: String) -> Array:
	var card := PanelContainer.new()
	card.theme_type_variation = "CardPanel"
	card.size_flags_horizontal = SIZE_EXPAND_FILL
	card.size_flags_vertical = SIZE_EXPAND_FILL
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	card.add_child(box)
	var lab := Label.new()
	lab.text = title
	lab.theme_type_variation = "BodyStrongLabel"
	box.add_child(lab)
	return [card, box]


func _card_buttons() -> Control:
	var pair := _card("Button")
	var box: VBoxContainer = pair[1]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	box.add_child(row)
	var standard := Button.new()
	standard.text = "Standard XAML button"
	standard.custom_minimum_size = Vector2(120, 32)
	standard.tooltip_text = "Simple ToolTip"
	row.add_child(standard)
	var accent := Button.new()
	accent.text = "Accent style button"
	accent.theme_type_variation = "AccentButton"
	accent.custom_minimum_size = Vector2(120, 32)
	row.add_child(accent)
	var subtle := Button.new()
	subtle.text = "Subtle style button"
	subtle.theme_type_variation = "SubtleButton"
	row.add_child(subtle)
	var disabled := Button.new()
	disabled.text = "Disabled button"
	disabled.disabled = true
	row.add_child(disabled)
	var disable := CheckBox.new()
	disable.text = "Disable button"
	disable.toggled.connect(func(on: bool) -> void: standard.disabled = on)
	box.add_child(disable)
	_menu_button = MenuButton.new()
	_menu_button.text = "DropDownButton"
	_menu_button.flat = false
	var popup := _menu_button.get_popup()
	popup.add_item("Change color")
	popup.add_item("Copy")
	popup.add_separator()
	popup.add_check_item("Show tips")
	popup.set_item_checked(3, true)
	box.add_child(_menu_button)
	return pair[0]


func _card_checks() -> Control:
	var pair := _card("CheckBox")
	var box: VBoxContainer = pair[1]
	var two := CheckBox.new()
	two.text = "Two-state CheckBox"
	two.button_pressed = true
	box.add_child(two)
	var off := CheckBox.new()
	off.text = "Unchecked CheckBox"
	box.add_child(off)
	var dis := CheckBox.new()
	dis.text = "Disabled CheckBox"
	dis.disabled = true
	dis.button_pressed = true
	box.add_child(dis)
	var radios := HBoxContainer.new()
	radios.add_theme_constant_override("separation", 12)
	var group := ButtonGroup.new()
	for label in ["Option A", "Option B"]:
		var r := CheckBox.new()
		r.text = label
		r.button_group = group
		radios.add_child(r)
	(radios.get_child(0) as CheckBox).button_pressed = true
	box.add_child(radios)
	return pair[0]


func _card_text() -> Control:
	var pair := _card("TextBox")
	var box: VBoxContainer = pair[1]
	var header := Label.new()
	header.text = "Enter your name:"
	box.add_child(header)
	var name := LineEdit.new()
	name.placeholder_text = "Name"
	name.custom_minimum_size = Vector2(280, 32)
	box.add_child(name)
	var simple := LineEdit.new()
	simple.placeholder_text = "Simple TextBox"
	simple.custom_minimum_size = Vector2(280, 32)
	box.add_child(simple)
	var notes_h := Label.new()
	notes_h.text = "Notes"
	box.add_child(notes_h)
	var notes := TextEdit.new()
	notes.placeholder_text = "Type your notes here"
	notes.custom_minimum_size = Vector2(0, 72)
	box.add_child(notes)
	return pair[0]


func _card_slider() -> Control:
	var pair := _card("Slider")
	var box: VBoxContainer = pair[1]
	var header := Label.new()
	header.text = "Control header"
	box.add_child(header)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = 100
	slider.value = 42
	slider.custom_minimum_size = Vector2(200, 32)
	slider.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(slider)
	var out := Label.new()
	out.text = "42"
	slider.value_changed.connect(func(v: float) -> void: out.text = str(int(v)))
	row.add_child(out)
	var disabled := HSlider.new()
	disabled.value = 20
	disabled.editable = false
	disabled.custom_minimum_size = Vector2(200, 32)
	box.add_child(disabled)
	var progress := ProgressBar.new()
	progress.value = 64
	progress.show_percentage = false
	progress.custom_minimum_size = Vector2(0, 6)
	box.add_child(progress)
	return pair[0]


func _card_combo_tabs() -> Control:
	var pair := _card("ComboBox and TabView")
	var box: VBoxContainer = pair[1]
	var header := Label.new()
	header.text = "Colors"
	box.add_child(header)
	var combo := OptionButton.new()
	combo.custom_minimum_size = Vector2(200, 32)
	combo.add_item("Blue")
	combo.add_item("Green")
	combo.add_item("Red")
	combo.add_item("Yellow")
	box.add_child(combo)
	box.add_child(_tab_view())
	return pair[0]


func _tab_view() -> Control:
	var view := VBoxContainer.new()
	view.size_flags_horizontal = SIZE_EXPAND_FILL
	view.add_theme_constant_override("separation", -3)
	view.custom_minimum_size = Vector2(0, 168)

	var strip := PanelContainer.new()
	strip.theme_type_variation = "TabStripPanel"
	strip.size_flags_horizontal = SIZE_EXPAND_FILL
	view.add_child(strip)
	var strip_row := HBoxContainer.new()
	strip_row.add_theme_constant_override("separation", 4)
	strip.add_child(strip_row)

	_tab_bar = TabBar.new()
	_tab_bar.size_flags_horizontal = SIZE_SHRINK_BEGIN
	_tab_bar.tab_close_display_policy = TabBar.CLOSE_BUTTON_SHOW_ALWAYS
	_tab_bar.clip_tabs = false
	_tab_bar.tab_changed.connect(_on_tab_changed)
	_tab_bar.tab_close_pressed.connect(_on_tab_close)
	strip_row.add_child(_tab_bar)

	_add_tab_button = Button.new()
	_add_tab_button.theme_type_variation = "AppBarButton"
	_add_tab_button.custom_minimum_size = Vector2(32, 32)
	_add_tab_button.tooltip_text = "Add tab"
	_add_tab_button.set_meta("glyph", "plus")
	_add_tab_button.pressed.connect(_on_add_tab)
	strip_row.add_child(_add_tab_button)
	var strip_spacer := Control.new()
	strip_spacer.size_flags_horizontal = SIZE_EXPAND_FILL
	strip_row.add_child(strip_spacer)

	var page_panel := PanelContainer.new()
	page_panel.theme_type_variation = "TabViewPanel"
	page_panel.size_flags_vertical = SIZE_EXPAND_FILL
	view.add_child(page_panel)
	_tab_host = Control.new()
	_tab_host.size_flags_vertical = SIZE_EXPAND_FILL
	_tab_host.custom_minimum_size = Vector2(0, 88)
	page_panel.add_child(_tab_host)

	_tab_pages.clear()
	_tab_count = 0
	for i in 3:
		_append_tab()
	_tab_bar.current_tab = 1
	_show_tab(1)
	return view


func _append_tab() -> void:
	var title := "Document %d" % _tab_count
	_tab_count += 1
	_tab_bar.add_tab(title)
	var page := MarginContainer.new()
	page.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	page.visible = false
	var lab := Label.new()
	lab.text = "Tab content for %s" % title
	page.add_child(lab)
	_tab_host.add_child(page)
	_tab_pages.append(page)


func _on_tab_changed(index: int) -> void:
	_show_tab(index)


func _show_tab(index: int) -> void:
	for i in _tab_pages.size():
		_tab_pages[i].visible = i == index


func _on_tab_close(index: int) -> void:
	if _tab_bar.tab_count <= 1:
		return
	_tab_bar.remove_tab(index)
	var page := _tab_pages[index]
	_tab_pages.remove_at(index)
	page.queue_free()
	var next := mini(index, _tab_pages.size() - 1)
	_tab_bar.current_tab = next
	_show_tab(next)


func _on_add_tab() -> void:
	_append_tab()
	_apply_tab_icons()
	_tab_bar.current_tab = _tab_bar.tab_count - 1
	_show_tab(_tab_bar.current_tab)


func _card_scroll_tip() -> Control:
	var pair := _card("ScrollViewer and ToolTip")
	var box: VBoxContainer = pair[1]
	var tip := Button.new()
	tip.text = "Show a simple ToolTip."
	tip.tooltip_text = "Simple ToolTip"
	box.add_child(tip)
	var tip_panel := PanelContainer.new()
	tip_panel.theme_type_variation = "TooltipPanel"
	var tip_label := Label.new()
	tip_label.theme_type_variation = "TooltipLabel"
	tip_label.text = "Simple ToolTip"
	tip_panel.add_child(tip_label)
	box.add_child(tip_panel)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, 108)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	box.add_child(sc)
	var inner := VBoxContainer.new()
	inner.custom_minimum_size = Vector2(420, 180)
	sc.add_child(inner)
	for i in 8:
		var line := Label.new()
		line.text = "ScrollViewer content line %d" % (i + 1)
		inner.add_child(line)
	return pair[0]


func _shader_mat(path: String) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load(path)
	return mat


func _apply_theme(dark: bool) -> void:
	_dark = dark
	var path := DARK_THEME if dark else LIGHT_THEME
	var theme: Theme
	if ResourceLoader.exists(path):
		theme = load(path)
	else:
		theme = Windows11Theme.build(dark)
	self.theme = theme
	var tokens := Windows11Theme.tokens(dark)
	var mica_mat := _mica.material as ShaderMaterial
	mica_mat.set_shader_parameter("tint_color", tokens.mica_tint)
	mica_mat.set_shader_parameter("tint_opacity", 0.62 if dark else 0.38)
	_refresh_icons(tokens.text)
	for node in find_children("*", "ColorRect", true, false):
		var rect := node as ColorRect
		if rect and rect.has_meta("separator"):
			rect.color = tokens.stroke_secondary


func _refresh_icons(color: Color) -> void:
	for button in _nav_buttons:
		if is_instance_valid(button):
			button.icon = _glyph(str(button.get_meta("glyph")), color)
	_apply_tab_icons()
	if _add_tab_button:
		_add_tab_button.icon = _glyph("plus", color)
	for node in find_children("*", "Button", true, false):
		var button := node as Button
		if button and button.has_meta("glyph") and not _nav_buttons.has(button) and button != _add_tab_button:
			button.icon = _glyph(str(button.get_meta("glyph")), color)


func _apply_tab_icons() -> void:
	if _tab_bar == null:
		return
	var tokens := Windows11Theme.tokens(_dark)
	var icon := _glyph("document", tokens.text)
	for i in _tab_bar.tab_count:
		_tab_bar.set_tab_icon(i, icon)


func _on_toggle_theme() -> void:
	_apply_theme(not _dark)


func _open_menu_for_capture() -> void:
	if _file_menu:
		_file_menu.show_popup()


func _save_shot(tag: String) -> void:
	var tex := get_viewport().get_texture()
	if tex == null:
		push_error("No viewport texture for capture")
		return
	var image := tex.get_image()
	var path := "/tmp/win11-theme-%s.png" % tag
	image.save_png(path)
	print("Wrote ", path)


func _glyph(kind: String, color: Color) -> ImageTexture:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	match kind:
		"home":
			_line(img, Vector2(2, 8), Vector2(8, 2), color)
			_line(img, Vector2(8, 2), Vector2(14, 8), color)
			_line(img, Vector2(4, 7), Vector2(4, 14), color)
			_line(img, Vector2(12, 7), Vector2(12, 14), color)
			_line(img, Vector2(4, 14), Vector2(12, 14), color)
			_line(img, Vector2(7, 14), Vector2(7, 10), color)
			_line(img, Vector2(9, 14), Vector2(9, 10), color)
			_line(img, Vector2(7, 10), Vector2(9, 10), color)
		"button":
			_rect(img, 2, 5, 12, 7, color)
		"checkbox":
			_rect(img, 2, 2, 12, 12, color)
			_line(img, Vector2(4, 8), Vector2(7, 11), color)
			_line(img, Vector2(7, 11), Vector2(12, 5), color)
		"textbox":
			_rect(img, 1, 4, 14, 8, color)
			_line(img, Vector2(4, 8), Vector2(4, 8), color)
		"slider":
			_line(img, Vector2(2, 8), Vector2(14, 8), color)
			_dot(img, 10, 8, color)
			_dot(img, 10, 8, color)
		"combobox":
			_rect(img, 1, 3, 14, 10, color)
			_line(img, Vector2(10, 7), Vector2(12, 9), color)
			_line(img, Vector2(12, 9), Vector2(14, 7), color)
		"tabview":
			_rect(img, 1, 5, 14, 9, color)
			_rect(img, 2, 2, 7, 4, color)
		"menus":
			_line(img, Vector2(3, 4), Vector2(13, 4), color)
			_line(img, Vector2(3, 8), Vector2(13, 8), color)
			_line(img, Vector2(3, 12), Vector2(13, 12), color)
		"scroll":
			_rect(img, 3, 1, 10, 14, color)
			_line(img, Vector2(11, 4), Vector2(11, 12), color)
		"settings":
			_dot(img, 8, 8, color)
			_rect(img, 6, 6, 5, 5, color)
			_line(img, Vector2(8, 1), Vector2(8, 4), color)
			_line(img, Vector2(8, 12), Vector2(8, 15), color)
			_line(img, Vector2(1, 8), Vector2(4, 8), color)
			_line(img, Vector2(12, 8), Vector2(15, 8), color)
			_line(img, Vector2(3, 3), Vector2(5, 5), color)
			_line(img, Vector2(11, 11), Vector2(13, 13), color)
			_line(img, Vector2(13, 3), Vector2(11, 5), color)
			_line(img, Vector2(5, 11), Vector2(3, 13), color)
		"document":
			_line(img, Vector2(4, 2), Vector2(10, 2), color)
			_line(img, Vector2(4, 2), Vector2(4, 14), color)
			_line(img, Vector2(4, 14), Vector2(12, 14), color)
			_line(img, Vector2(12, 6), Vector2(12, 14), color)
			_line(img, Vector2(10, 2), Vector2(12, 6), color)
			_line(img, Vector2(10, 2), Vector2(10, 6), color)
			_line(img, Vector2(10, 6), Vector2(12, 6), color)
		"plus":
			_line(img, Vector2(8, 3), Vector2(8, 13), color)
			_line(img, Vector2(3, 8), Vector2(13, 8), color)
		"save":
			_rect(img, 2, 2, 12, 12, color)
			_rect(img, 5, 2, 6, 4, color)
			_rect(img, 4, 9, 8, 5, color)
		"share":
			_dot(img, 4, 8, color)
			_dot(img, 12, 4, color)
			_dot(img, 12, 12, color)
			_line(img, Vector2(5, 7), Vector2(11, 5), color)
			_line(img, Vector2(5, 9), Vector2(11, 11), color)
		"undo":
			_line(img, Vector2(4, 6), Vector2(8, 3), color)
			_line(img, Vector2(4, 6), Vector2(8, 9), color)
			_line(img, Vector2(4, 6), Vector2(11, 6), color)
			_line(img, Vector2(11, 6), Vector2(13, 9), color)
			_line(img, Vector2(13, 9), Vector2(11, 12), color)
		"redo":
			_line(img, Vector2(12, 6), Vector2(8, 3), color)
			_line(img, Vector2(12, 6), Vector2(8, 9), color)
			_line(img, Vector2(12, 6), Vector2(5, 6), color)
			_line(img, Vector2(5, 6), Vector2(3, 9), color)
			_line(img, Vector2(3, 9), Vector2(5, 12), color)
	return ImageTexture.create_from_image(img)


func _line(img: Image, a: Vector2, b: Vector2, color: Color) -> void:
	var steps := int(ceil(a.distance_to(b) * 2.0))
	for i in steps + 1:
		var p := a.lerp(b, float(i) / float(maxi(steps, 1)))
		for oy in range(-1, 2):
			for ox in range(-1, 2):
				if abs(ox) + abs(oy) > 1:
					continue
				var x := int(round(p.x)) + ox
				var y := int(round(p.y)) + oy
				if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
					img.set_pixel(x, y, color)


func _rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	for px in range(x, x + w):
		if px >= 0 and px < img.get_width():
			if y >= 0 and y < img.get_height():
				img.set_pixel(px, y, color)
			var by := y + h - 1
			if by >= 0 and by < img.get_height():
				img.set_pixel(px, by, color)
	for py in range(y, y + h):
		if py >= 0 and py < img.get_height():
			if x >= 0 and x < img.get_width():
				img.set_pixel(x, py, color)
			var rx := x + w - 1
			if rx >= 0 and rx < img.get_width():
				img.set_pixel(rx, py, color)


func _dot(img: Image, cx: int, cy: int, color: Color) -> void:
	for oy in range(-1, 2):
		for ox in range(-1, 2):
			var x := cx + ox
			var y := cy + oy
			if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
				if Vector2(ox, oy).length() <= 1.2:
					img.set_pixel(x, y, color)
