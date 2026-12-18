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
var _capture := false
var _capture_step := 0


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
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_top", 36)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_bottom", 36)
	add_child(margin)

	var window := PanelContainer.new()
	window.theme_type_variation = "WindowPanel"
	margin.add_child(window)

	var shell := VBoxContainer.new()
	shell.add_theme_constant_override("separation", 0)
	window.add_child(shell)

	shell.add_child(_title_bar())
	shell.add_child(_menu_bar())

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
	bar.add_theme_constant_override("margin_top", 10)
	bar.add_theme_constant_override("margin_bottom", 8)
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


func _menu_bar() -> Control:
	var wrap := MarginContainer.new()
	wrap.add_theme_constant_override("margin_left", 8)
	wrap.add_theme_constant_override("margin_right", 8)
	var bar := MenuBar.new()
	wrap.add_child(bar)
	var file := PopupMenu.new()
	file.name = "File"
	file.add_item("New", 0)
	file.add_item("Open", 1)
	file.add_item("Save", 2)
	file.add_separator()
	file.add_item("Exit", 3)
	bar.add_child(file)
	bar.set_menu_title(0, "File")
	var edit := PopupMenu.new()
	edit.name = "Edit"
	edit.add_item("Undo")
	edit.add_item("Cut")
	edit.add_item("Copy")
	edit.add_item("Paste")
	bar.add_child(edit)
	bar.set_menu_title(1, "Edit")
	var help := PopupMenu.new()
	help.name = "Help"
	help.add_item("About")
	bar.add_child(help)
	bar.set_menu_title(2, "Help")
	return wrap


func _nav() -> Control:
	var nav := PanelContainer.new()
	nav.theme_type_variation = "LayerPanel"
	nav.custom_minimum_size = Vector2(200, 0)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	nav.add_child(box)
	var pad := MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 8)
	pad.add_theme_constant_override("margin_top", 8)
	pad.add_theme_constant_override("margin_right", 8)
	pad.add_theme_constant_override("margin_bottom", 8)
	nav.add_child(pad)
	# Rebuild: put box inside pad.
	nav.remove_child(box)
	pad.add_child(box)
	for item in ["Home", "Button", "CheckBox", "TextBox", "Slider", "ComboBox", "TabView", "Menus", "Scroll"]:
		var b := Button.new()
		b.text = item
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.theme_type_variation = "SubtleButton"
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		box.add_child(b)
	return nav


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
	pad.add_theme_constant_override("margin_left", 20)
	pad.add_theme_constant_override("margin_top", 12)
	pad.add_theme_constant_override("margin_right", 20)
	pad.add_theme_constant_override("margin_bottom", 20)
	scroll.add_child(pad)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 12)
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
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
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
	var tabs := TabContainer.new()
	tabs.custom_minimum_size = Vector2(0, 140)
	box.add_child(tabs)
	for title in ["Document 0", "Document 1", "Document 2"]:
		var page := MarginContainer.new()
		page.name = title
		page.add_theme_constant_override("margin_left", 8)
		page.add_theme_constant_override("margin_top", 8)
		var lab := Label.new()
		lab.text = "Tab content for %s" % title
		page.add_child(lab)
		tabs.add_child(page)
	return pair[0]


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


func _on_toggle_theme() -> void:
	_apply_theme(not _dark)


func _open_menu_for_capture() -> void:
	if _menu_button:
		_menu_button.show_popup()


func _save_shot(tag: String) -> void:
	var tex := get_viewport().get_texture()
	if tex == null:
		push_error("No viewport texture for capture")
		return
	var image := tex.get_image()
	var path := "/tmp/win11-theme-%s.png" % tag
	image.save_png(path)
	print("Wrote ", path)
