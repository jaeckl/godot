extends Control

## WinUI 3 Gallery-like demo. Side navigation is a Tree.
## Basic Input pages host the custom Win11 control nodes.

const LIGHT_THEME := "res://theme/windows11_light.tres"
const DARK_THEME := "res://theme/windows11_dark.tres"

const BASIC_INPUT := [
	"Button",
	"DropDownButton",
	"HyperlinkButton",
	"ToggleButton",
	"SplitButton",
	"ToggleSplitButton",
	"CheckBox",
	"ComboBox",
	"RadioButton",
	"RatingControl",
	"Slider",
	"ToggleSwitch",
]

const DATE_TIME := [
	"CalendarDatePicker",
	"CalendarView",
	"DatePicker",
	"TimePicker",
]

const DIALOGS := [
	"ContentDialog",
	"Flyout",
	"Popup",
	"TeachingTip",
]

var _dark := false
var _wallpaper: ColorRect
var _mica: ColorRect
var _file_menu: MenuButton
var _capture := false
const NAV_TREE := preload("res://controls/win11_nav_tree.gd")

var _tree: Tree
var _basic_tree: Tree
var _page_host: VBoxContainer
var _settings_tree: Tree
var _tab_bar: TabBar
var _tab_pages: Array[Control] = []
var _tab_host: Control
var _tab_count := 0
var _add_tab_button: Button
var _tree_items: Dictionary = {}
var _tree_glyphs: Dictionary = {}
var _showing_page := false


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_capture = OS.get_cmdline_user_args().has("--capture")
	_build_ui()
	_apply_theme(false)
	_show_page("All Controls" if _capture else "Button")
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
		if _file_menu:
			_file_menu.get_popup().hide()
		_show_page("Date and Time")
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		_save_shot("light-datetime")
		_apply_theme(true)
		_show_page("Date and Time")
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		_save_shot("dark-datetime")
		_apply_theme(false)
		_show_page("Dialogs and Flyouts")
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		_save_shot("light-dialogs")
		_open_dialog_sample()
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		_save_shot("light-dialog-open")
		_show_page("Dialogs and Flyouts")
		await get_tree().process_frame
		await get_tree().process_frame
		_open_named_control("Win11Flyout", "open_flyout")
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		_save_shot("light-flyout-open")
		_show_page("Dialogs and Flyouts")
		await get_tree().process_frame
		await get_tree().process_frame
		_open_named_control("Win11Popup", "open_popup")
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		_save_shot("light-popup-open")
		_show_page("Dialogs and Flyouts")
		await get_tree().process_frame
		await get_tree().process_frame
		_open_named_control("Win11TeachingTip", "open_tip")
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		_save_shot("light-tip-open")
		_apply_theme(true)
		_show_page("Dialogs and Flyouts")
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		_save_shot("dark-dialogs")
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
	toggle.custom_minimum_size = Vector2(120, 32)
	toggle.pressed.connect(_on_toggle_theme)
	row.add_child(toggle)
	return bar


func _command_bar() -> Control:
	var wrap := MarginContainer.new()
	# Compact CommandBar height is 48. AppBarSeparatorMargin is 2,8,2,8.
	wrap.custom_minimum_size = Vector2(0, 48)
	wrap.add_theme_constant_override("margin_left", 4)
	wrap.add_theme_constant_override("margin_right", 4)
	wrap.add_theme_constant_override("margin_top", 0)
	wrap.add_theme_constant_override("margin_bottom", 0)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	wrap.add_child(row)

	_file_menu = _app_bar_menu("File", ["New", "Open", "Save", "-", "Exit"])
	row.add_child(_file_menu)
	row.add_child(_app_bar_menu("Edit", ["Undo", "Redo", "-", "Cut", "Copy", "Paste"]))
	row.add_child(_app_bar_menu("View", ["Zoom in", "Zoom out", "Reset zoom"]))

	var sep_wrap := CenterContainer.new()
	sep_wrap.custom_minimum_size = Vector2(5, 48)
	var sep := ColorRect.new()
	sep.custom_minimum_size = Vector2(1, 32)
	sep.color = Color(1, 1, 1, 0.18)
	sep.set_meta("separator", true)
	sep_wrap.add_child(sep)
	row.add_child(sep_wrap)

	for kind in ["save", "share", "undo", "redo"]:
		var icon_btn := Button.new()
		icon_btn.theme_type_variation = "AppBarButton"
		icon_btn.custom_minimum_size = Vector2(40, 40)
		icon_btn.set_meta("glyph", kind)
		icon_btn.tooltip_text = kind.capitalize()
		row.add_child(icon_btn)
	return wrap


func _app_bar_menu(title: String, items: Array) -> MenuButton:
	var button := MenuButton.new()
	button.text = title
	button.flat = true
	button.theme_type_variation = "AppBarButton"
	button.custom_minimum_size = Vector2(0, 40)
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
	var nav := MarginContainer.new()
	# NavigationView OpenPaneLength 320. PaneContentGridMargin vertical 3. Footer margin bottom 4.
	nav.custom_minimum_size = Vector2(320, 0)
	nav.size_flags_vertical = SIZE_EXPAND_FILL
	nav.add_theme_constant_override("margin_left", 0)
	nav.add_theme_constant_override("margin_top", 3)
	nav.add_theme_constant_override("margin_right", 0)
	nav.add_theme_constant_override("margin_bottom", 4)
	var box := VBoxContainer.new()
	box.size_flags_vertical = SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 0)
	nav.add_child(box)

	_tree = NAV_TREE.new()
	_tree.custom_minimum_size = Vector2(0, 88)
	_tree.scroll_vertical_enabled = false
	_tree.item_selected.connect(_on_tree_selected.bind(_tree))
	box.add_child(_tree)

	var root := _tree.create_item()
	_add_tree_item(_tree, root, "Home", "home", "Home")
	_add_tree_item(_tree, root, "All Controls", "menus", "All Controls")

	var sep := HSeparator.new()
	box.add_child(sep)

	_basic_tree = NAV_TREE.new()
	_basic_tree.size_flags_vertical = SIZE_EXPAND_FILL
	_basic_tree.item_selected.connect(_on_tree_selected.bind(_basic_tree))
	_basic_tree.button_clicked.connect(_on_nav_button)
	box.add_child(_basic_tree)
	var basic_root := _basic_tree.create_item()
	var basic := _add_tree_item(_basic_tree, basic_root, "Basic Input", "button", "Basic Input")
	basic.collapsed = false
	basic.add_button(0, _glyph("chevron_down", Color(0.1, 0.1, 0.1, 0.9)), 0, false, "Collapse")
	for name in BASIC_INPUT:
		_add_tree_item(_basic_tree, basic, name, _glyph_for(name), name)
	var dates := _add_tree_item(_basic_tree, basic_root, "Date and Time", "calendar", "Date and Time")
	dates.collapsed = false
	dates.add_button(0, _glyph("chevron_down", Color(0.1, 0.1, 0.1, 0.9)), 0, false, "Collapse")
	for name in DATE_TIME:
		_add_tree_item(_basic_tree, dates, name, _glyph_for(name), name)
	var dialogs := _add_tree_item(_basic_tree, basic_root, "Dialogs and Flyouts", "dialog", "Dialogs and Flyouts")
	dialogs.collapsed = false
	dialogs.add_button(0, _glyph("chevron_down", Color(0.1, 0.1, 0.1, 0.9)), 0, false, "Collapse")
	for name in DIALOGS:
		_add_tree_item(_basic_tree, dialogs, name, _glyph_for(name), name)

	_settings_tree = NAV_TREE.new()
	_settings_tree.custom_minimum_size = Vector2(0, 44)
	_settings_tree.scroll_vertical_enabled = false
	_settings_tree.item_selected.connect(_on_tree_selected.bind(_settings_tree))
	box.add_child(_settings_tree)
	var settings_root := _settings_tree.create_item()
	_add_tree_item(_settings_tree, settings_root, "Settings", "settings", "Settings")
	return nav


func _on_nav_button(item: TreeItem, _column: int, _id: int, _mouse_button: int) -> void:
	item.collapsed = not item.collapsed
	_refresh_nav_chevron()


func _glyph_for(name: String) -> String:
	match name:
		"CheckBox", "RadioButton":
			return "checkbox"
		"ComboBox", "DropDownButton", "SplitButton", "ToggleSplitButton":
			return "combobox"
		"Slider", "RatingControl":
			return "slider"
		"ToggleSwitch", "ToggleButton":
			return "checkbox"
		"CalendarDatePicker", "CalendarView", "DatePicker", "Date and Time":
			return "calendar"
		"TimePicker":
			return "clock"
		"ContentDialog", "Dialogs and Flyouts":
			return "dialog"
		"Flyout", "Popup", "TeachingTip":
			return "flyout"
		_:
			return "button"


func _add_tree_item(tree: Tree, parent: TreeItem, label: String, glyph: String, page: String) -> TreeItem:
	var item := tree.create_item(parent)
	item.set_text(0, label)
	item.set_metadata(0, page)
	item.custom_minimum_height = 36
	_tree_glyphs[item] = glyph
	_tree_items[page] = item
	return item


func _content() -> Control:
	var layer := MarginContainer.new()
	layer.size_flags_horizontal = SIZE_EXPAND_FILL
	layer.size_flags_vertical = SIZE_EXPAND_FILL
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layer.add_child(scroll)
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = SIZE_EXPAND_FILL
	# NavigationView content margin is 24 px outside Minimal mode.
	pad.add_theme_constant_override("margin_left", 24)
	pad.add_theme_constant_override("margin_top", 24)
	pad.add_theme_constant_override("margin_right", 24)
	pad.add_theme_constant_override("margin_bottom", 24)
	scroll.add_child(pad)
	_page_host = VBoxContainer.new()
	_page_host.size_flags_horizontal = SIZE_EXPAND_FILL
	_page_host.add_theme_constant_override("separation", 12)
	pad.add_child(_page_host)
	return layer


func _on_tree_selected(tree: Tree) -> void:
	var item := tree.get_selected()
	if item == null:
		return
	var page := str(item.get_metadata(0))
	if page.is_empty():
		return
	for other in [_tree, _basic_tree, _settings_tree]:
		if other and other != tree:
			other.deselect_all()
	_show_page(page)


func _show_page(page: String) -> void:
	if _showing_page:
		return
	_showing_page = true
	for child in _page_host.get_children():
		child.queue_free()
	_page_host.add_child(_page_header(page))
	match page:
		"Home":
			_page_host.add_child(_caption("WinUI 3 Gallery-style home. Open All Controls, Basic Input, Date and Time, or Dialogs and Flyouts."))
		"All Controls", "Basic Input", "Date and Time", "Dialogs and Flyouts":
			_page_host.add_child(_caption("Controls implemented as Win11 Control nodes."))
			var grid := GridContainer.new()
			grid.columns = 2
			grid.size_flags_horizontal = SIZE_EXPAND_FILL
			grid.add_theme_constant_override("h_separation", 12)
			grid.add_theme_constant_override("v_separation", 12)
			_page_host.add_child(grid)
			var names: Array = []
			if page == "All Controls" or page == "Basic Input":
				names.append_array(BASIC_INPUT)
			if page == "All Controls" or page == "Date and Time":
				names.append_array(DATE_TIME)
			if page == "All Controls" or page == "Dialogs and Flyouts":
				names.append_array(DIALOGS)
			for name in names:
				grid.add_child(_sample_card(str(name), _control_sample(str(name))))
		"Settings":
			_page_host.add_child(_caption("Use Toggle theme in the title bar to switch light and dark."))
		_:
			_page_host.add_child(_sample_card(page, _control_sample(page)))
			if page == "ComboBox":
				_page_host.add_child(_sample_card("TabView", _tab_view()))
	if _tree_items.has(page):
		var item := _tree_items[page] as TreeItem
		if not item.is_selected(0):
			item.select(0)
		if item.get_tree() == _basic_tree:
			var reveal := item
			if page == "Dialogs and Flyouts" and item.get_child_count() > 0:
				reveal = item.get_children()[-1]
			_basic_tree.scroll_to_item(reveal)
	_refresh_icons(Windows11Theme.tokens(_dark).text)
	_showing_page = false


func _page_header(page: String) -> Control:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	var h := Label.new()
	h.text = page
	h.theme_type_variation = "SubtitleLabel"
	col.add_child(h)
	col.add_child(_caption("Samples follow the WinUI 3 Gallery %s page." % page))
	return col


func _caption(text: String) -> Label:
	var cap := Label.new()
	cap.text = text
	cap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cap.theme_type_variation = "CaptionLabel"
	return cap


func _sample_card(title: String, body: Control) -> Control:
	var card := PanelContainer.new()
	card.theme_type_variation = "CardPanel"
	card.size_flags_horizontal = SIZE_EXPAND_FILL
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)
	var lab := Label.new()
	lab.text = title
	lab.theme_type_variation = "BodyStrongLabel"
	box.add_child(lab)
	box.add_child(body)
	return card


func _control_sample(name: String) -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	match name:
		"Button":
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			var standard := Win11Button.new()
			standard.text = "Standard XAML button"
			row.add_child(standard)
			var accent := Win11Button.new()
			accent.text = "Accent style button"
			accent.kind = Win11Button.Kind.ACCENT
			row.add_child(accent)
			var subtle := Win11Button.new()
			subtle.text = "Subtle style button"
			subtle.kind = Win11Button.Kind.SUBTLE
			row.add_child(subtle)
			var disabled := Win11Button.new()
			disabled.text = "Disabled button"
			disabled.disabled = true
			row.add_child(disabled)
			box.add_child(row)
		"DropDownButton":
			var drop := Win11DropDownButton.new()
			drop.text = "Email"
			box.add_child(drop)
		"HyperlinkButton":
			var link := Win11HyperlinkButton.new()
			link.text = "Go to the WinUI 3 Gallery"
			link.uri = "https://github.com/microsoft/WinUI-Gallery"
			box.add_child(link)
		"ToggleButton":
			var toggle := Win11ToggleButton.new()
			toggle.text = "ToggleButton"
			box.add_child(toggle)
			var on := Win11ToggleButton.new()
			on.text = "Checked ToggleButton"
			on.button_pressed = true
			box.add_child(on)
		"SplitButton":
			var split := Win11SplitButton.new()
			split.text = "Choose color"
			box.add_child(split)
		"ToggleSplitButton":
			var tsplit := Win11ToggleSplitButton.new()
			tsplit.text = "List"
			box.add_child(tsplit)
		"CheckBox":
			var two := Win11CheckBox.new()
			two.text = "Two-state CheckBox"
			two.button_pressed = true
			box.add_child(two)
			var off := Win11CheckBox.new()
			off.text = "Unchecked CheckBox"
			box.add_child(off)
			var dis := Win11CheckBox.new()
			dis.text = "Disabled CheckBox"
			dis.disabled = true
			dis.button_pressed = true
			box.add_child(dis)
		"ComboBox":
			var header := Label.new()
			header.text = "Colors"
			box.add_theme_constant_override("separation", 8)
			box.add_child(header)
			box.add_child(Win11ComboBox.new())
		"RadioButton":
			var group := ButtonGroup.new()
			for label in ["Option 1", "Option 2", "Option 3"]:
				var radio := Win11RadioButton.new()
				radio.text = label
				radio.button_group = group
				box.add_child(radio)
			(box.get_child(0) as Win11RadioButton).button_pressed = true
		"RatingControl":
			var rating := Win11RatingControl.new()
			rating.value = 3
			box.add_child(rating)
		"Slider":
			var header := Label.new()
			header.text = "Control header"
			box.add_theme_constant_override("separation", 4)
			box.add_child(header)
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 12)
			box.add_child(row)
			var slider := Win11Slider.new()
			slider.value = 42
			row.add_child(slider)
			var out := Label.new()
			out.text = "42"
			slider.value_changed.connect(func(v: float) -> void: out.text = str(int(v)))
			row.add_child(out)
		"ToggleSwitch":
			var sw := Win11ToggleSwitch.new()
			sw.header = "ToggleSwitch"
			sw.button_pressed = true
			box.add_child(sw)
			var off := Win11ToggleSwitch.new()
			off.header = "Off ToggleSwitch"
			box.add_child(off)
		"CalendarDatePicker":
			box.add_child(Win11CalendarDatePicker.new())
		"CalendarView":
			box.add_child(Win11CalendarView.new())
		"DatePicker":
			box.add_child(Win11DatePicker.new())
		"TimePicker":
			box.add_child(Win11TimePicker.new())
			var headed := Win11TimePicker.new()
			headed.header = "Arrival time"
			headed.minute_increment = 15
			box.add_child(headed)
		"ContentDialog":
			box.add_child(_dialog_sample("Show dialog", "Save your work?", "Save", "Don't Save", true))
			box.add_child(_dialog_sample("Show dialog without a default action", "Replace file?", "Replace", "Keep", false))
		"Flyout":
			box.add_child(Win11Flyout.new())
		"Popup":
			box.add_child(Win11Popup.new())
		"TeachingTip":
			var targeted := Win11TeachingTip.new()
			box.add_child(targeted)
			var plain := Win11TeachingTip.new()
			plain.targeted = false
			plain.action_button_text = "Action button"
			plain.close_button_text = "Close button"
			box.add_child(plain)
		_:
			box.add_child(_caption("No sample for %s." % name))
	return box


func _dialog_sample(button_text: String, title: String, primary: String, secondary: String, default_primary: bool) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var dialog := Win11ContentDialog.new()
	dialog.title = title
	dialog.primary_button_text = primary
	dialog.secondary_button_text = secondary
	dialog.default_primary = default_primary
	row.add_child(dialog)
	var button := Win11Button.new()
	button.text = button_text
	button.pressed.connect(dialog.show_dialog)
	row.add_child(button)
	var result := Label.new()
	result.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dialog.closed.connect(func(value: String) -> void: result.text = value)
	row.add_child(result)
	return row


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
	_add_tab_button.custom_minimum_size = Vector2(32, 24)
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
	if _tree:
		_tree.set("indicator_color", tokens.accent_fill)
		_tree.queue_redraw()
	if _basic_tree:
		_basic_tree.set("indicator_color", tokens.accent_fill)
		_basic_tree.queue_redraw()
	if _settings_tree:
		_settings_tree.set("indicator_color", tokens.accent_fill)
		_settings_tree.queue_redraw()
	_refresh_icons(tokens.text)
	for node in find_children("*", "ColorRect", true, false):
		var rect := node as ColorRect
		if rect and rect.has_meta("separator"):
			rect.color = tokens.stroke_secondary


func _refresh_icons(color: Color) -> void:
	_apply_tree_icons(color)
	_apply_tab_icons()
	if _add_tab_button and is_instance_valid(_add_tab_button):
		_add_tab_button.icon = _glyph("plus", color)
	for node in find_children("*", "Button", true, false):
		var button := node as Button
		if button and button.has_meta("glyph") and button != _add_tab_button:
			button.icon = _glyph(str(button.get_meta("glyph")), color)


func _apply_tree_icons(color: Color) -> void:
	for tree in [_tree, _basic_tree, _settings_tree]:
		if tree == null:
			continue
		var root: TreeItem = tree.get_root()
		if root:
			_walk_tree_icons(root, color)
	_refresh_nav_chevron(color)


func _refresh_nav_chevron(color: Color = Color(0, 0, 0, 0)) -> void:
	if _basic_tree == null:
		return
	if color.a == 0.0:
		color = Windows11Theme.tokens(_dark).text
	for page in ["Basic Input", "Date and Time", "Dialogs and Flyouts"]:
		var item := _tree_items.get(page) as TreeItem
		if item == null or item.get_button_count(0) == 0:
			continue
		var glyph := "chevron_right" if item.collapsed else "chevron_down"
		item.set_button(0, 0, _glyph(glyph, color))


func _walk_tree_icons(item: TreeItem, color: Color) -> void:
	if _tree_glyphs.has(item):
		item.set_icon(0, _glyph(str(_tree_glyphs[item]), color))
	var child := item.get_first_child()
	while child:
		_walk_tree_icons(child, color)
		child = child.get_next()


func _apply_tab_icons() -> void:
	if _tab_bar == null or not is_instance_valid(_tab_bar):
		return
	var tokens := Windows11Theme.tokens(_dark)
	var icon := _glyph("document", tokens.text)
	for i in _tab_bar.tab_count:
		_tab_bar.set_tab_icon(i, icon)


func _on_toggle_theme() -> void:
	_apply_theme(not _dark)
	var selected := _tree.get_selected() if _tree else null
	if selected == null and _basic_tree:
		selected = _basic_tree.get_selected()
	if selected == null and _settings_tree:
		selected = _settings_tree.get_selected()
	if selected:
		_show_page(str(selected.get_metadata(0)))


func _open_menu_for_capture() -> void:
	if _file_menu:
		_file_menu.show_popup()


func _open_dialog_sample() -> void:
	_open_named_control("Win11ContentDialog", "show_dialog")


func _open_named_control(script_class: String, method: String) -> void:
	for node in find_children("*", "", true, false):
		var script := node.get_script() as Script
		if node.is_queued_for_deletion():
			continue
		if script and script.get_global_name() == script_class and node.has_method(method):
			node.call(method)
			return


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
		"combobox":
			_rect(img, 1, 3, 14, 10, color)
			_line(img, Vector2(10, 7), Vector2(12, 9), color)
			_line(img, Vector2(12, 9), Vector2(14, 7), color)
		"slider":
			_line(img, Vector2(2, 8), Vector2(14, 8), color)
			_dot(img, 10, 8, color)
		"menus":
			_line(img, Vector2(3, 4), Vector2(13, 4), color)
			_line(img, Vector2(3, 8), Vector2(13, 8), color)
			_line(img, Vector2(3, 12), Vector2(13, 12), color)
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
		"chevron_down":
			_line(img, Vector2(3, 6), Vector2(8, 11), color)
			_line(img, Vector2(8, 11), Vector2(13, 6), color)
		"chevron_right":
			_line(img, Vector2(6, 3), Vector2(11, 8), color)
			_line(img, Vector2(11, 8), Vector2(6, 13), color)
		"calendar":
			_rect(img, 2, 3, 12, 11, color)
			_line(img, Vector2(5, 1), Vector2(5, 5), color)
			_line(img, Vector2(11, 1), Vector2(11, 5), color)
			_line(img, Vector2(2, 7), Vector2(14, 7), color)
		"clock":
			_dot(img, 8, 8, color)
			_line(img, Vector2(8, 8), Vector2(8, 4), color)
			_line(img, Vector2(8, 8), Vector2(12, 8), color)
		"dialog":
			_rect(img, 2, 3, 12, 10, color)
			_line(img, Vector2(4, 11), Vector2(7, 11), color)
			_line(img, Vector2(9, 11), Vector2(12, 11), color)
		"flyout":
			_rect(img, 2, 2, 12, 8, color)
			_line(img, Vector2(6, 10), Vector2(8, 13), color)
			_line(img, Vector2(8, 13), Vector2(10, 10), color)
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
