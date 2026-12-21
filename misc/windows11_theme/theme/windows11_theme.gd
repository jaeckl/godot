@tool
extends RefCounted
class_name Windows11Theme

## Builds a Godot Theme from WinUI 3 / Windows 11 tokens.
## Padding, height, and radius values come from microsoft-ui-xaml
## control theme resources (default density, not Compact.xaml).

const FONT_REGULAR := "res://fonts/Selawik-Regular.ttf"
const FONT_SEMIBOLD := "res://fonts/Selawik-Semibold.ttf"

const ACCENT := Color("0078d4")
const ACCENT_DARK1 := Color("005a9e")
const ACCENT_DARK2 := Color("004275")
const ACCENT_LIGHT2 := Color("76b9ed")
const ACCENT_LIGHT3 := Color("a6d8ff")


static func argb(hex: String) -> Color:
	var h := hex.trim_prefix("#")
	if h.length() == 6:
		h = "FF" + h
	return Color(
		h.substr(2, 2).hex_to_int() / 255.0,
		h.substr(4, 2).hex_to_int() / 255.0,
		h.substr(6, 2).hex_to_int() / 255.0,
		h.substr(0, 2).hex_to_int() / 255.0
	)


static func with_alpha(c: Color, a: float) -> Color:
	return Color(c.r, c.g, c.b, a)


static func tokens(dark: bool) -> Dictionary:
	if dark:
		return {
			"text": Color(1, 1, 1, 1),
			"text_secondary": argb("C5FFFFFF"),
			"text_tertiary": argb("87FFFFFF"),
			"text_disabled": argb("5DFFFFFF"),
			"text_on_accent": Color(0, 0, 0, 1),
			"text_on_accent_secondary": argb("80000000"),
			"text_on_accent_disabled": argb("87FFFFFF"),
			"fill": argb("0FFFFFFF"),
			"fill_hover": argb("15FFFFFF"),
			"fill_pressed": argb("08FFFFFF"),
			"fill_disabled": argb("0BFFFFFF"),
			"fill_input_active": argb("B31E1E1E"),
			"strong_fill": argb("8BFFFFFF"),
			"strong_fill_disabled": argb("3FFFFFFF"),
			"solid_fill": Color("454545"),
			"subtle_hover": argb("0FFFFFFF"),
			"subtle_pressed": argb("0AFFFFFF"),
			"alt_fill": argb("19000000"),
			"alt_hover": argb("0BFFFFFF"),
			"alt_pressed": argb("12FFFFFF"),
			"stroke": argb("12FFFFFF"),
			"stroke_secondary": argb("18FFFFFF"),
			"stroke_strong": argb("8BFFFFFF"),
			"stroke_strong_disabled": argb("28FFFFFF"),
			"stroke_on_accent": argb("14FFFFFF"),
			"card_fill": argb("0DFFFFFF"),
			"card_stroke": argb("19000000"),
			"surface_stroke": argb("66757575"),
			"divider": argb("15FFFFFF"),
			"focus_outer": Color(1, 1, 1, 1),
			"focus_inner": argb("B3000000"),
			"layer": argb("4C3A3A3A"),
			"solid_base": Color("202020"),
			"solid_secondary": Color("1C1C1C"),
			"solid_tertiary": Color("282828"),
			"accent_fill": ACCENT_LIGHT2,
			"accent_fill_hover": with_alpha(ACCENT_LIGHT2, 0.9),
			"accent_fill_pressed": with_alpha(ACCENT_LIGHT2, 0.8),
			"accent_disabled": argb("28FFFFFF"),
			"accent_text": ACCENT_LIGHT3,
			"selection": with_alpha(ACCENT, 0.4),
			"mica_tint": Color("202020"),
			"acrylic": Color(0.173, 0.173, 0.173, 0.86),
			"shadow": Color(0, 0, 0, 0.37),
			"tab_strip": Color("1a1a1a"),
			"tab_fill": Color("323232"),
		}
	return {
		"text": argb("E4000000"),
		"text_secondary": argb("9E000000"),
		"text_tertiary": argb("72000000"),
		"text_disabled": argb("5C000000"),
		"text_on_accent": Color(1, 1, 1, 1),
		"text_on_accent_secondary": argb("B3FFFFFF"),
		"text_on_accent_disabled": Color(1, 1, 1, 1),
		"fill": argb("B3FFFFFF"),
		"fill_hover": argb("80F9F9F9"),
		"fill_pressed": argb("4DF9F9F9"),
		"fill_disabled": argb("4DF9F9F9"),
		"fill_input_active": Color(1, 1, 1, 1),
		"strong_fill": argb("72000000"),
		"strong_fill_disabled": argb("37000000"),
		"solid_fill": Color(1, 1, 1, 1),
		"subtle_hover": argb("09000000"),
		"subtle_pressed": argb("06000000"),
		"alt_fill": argb("06000000"),
		"alt_hover": argb("0F000000"),
		"alt_pressed": argb("18000000"),
		"stroke": argb("0F000000"),
		"stroke_secondary": argb("29000000"),
		"stroke_strong": argb("72000000"),
		"stroke_strong_disabled": argb("37000000"),
		"stroke_on_accent": argb("14FFFFFF"),
		"card_fill": argb("B3FFFFFF"),
		"card_stroke": argb("0F000000"),
		"surface_stroke": argb("66757575"),
		"divider": argb("0F000000"),
		"focus_outer": argb("E4000000"),
		"focus_inner": argb("B3FFFFFF"),
		"layer": argb("80FFFFFF"),
		"solid_base": Color("f3f3f3"),
		"solid_secondary": Color("eeeeee"),
		"solid_tertiary": Color("f9f9f9"),
		"accent_fill": ACCENT_DARK1,
		"accent_fill_hover": with_alpha(ACCENT_DARK1, 0.9),
		"accent_fill_pressed": with_alpha(ACCENT_DARK1, 0.8),
		"accent_disabled": argb("37000000"),
		"accent_text": ACCENT_DARK2,
		"selection": with_alpha(ACCENT, 0.4),
		"mica_tint": Color("f3f3f3"),
		"acrylic": Color(0.988, 0.988, 0.988, 0.86),
		"shadow": Color(0, 0, 0, 0.18),
		"tab_strip": Color("e5e5e5"),
		"tab_fill": Color("ffffff"),
	}


static func build(dark: bool) -> Theme:
	var t := tokens(dark)
	var theme := Theme.new()
	var regular := _load_font(FONT_REGULAR)
	var semibold := _load_font(FONT_SEMIBOLD)
	theme.default_font = regular
	theme.default_font_size = 14

	var focus := _focus(t)
	var empty := StyleBoxEmpty.new()

	_style_label(theme, t, regular, semibold)
	_style_panel(theme, t)
	_style_button(theme, t, regular, focus, false)
	_style_button(theme, t, regular, focus, true)
	_style_line_edit(theme, t, regular, focus)
	_style_text_edit(theme, t, regular, focus)
	_style_checkbox(theme, t, regular, focus, empty, dark)
	_style_slider(theme, t, focus, dark)
	_style_scrollbar(theme, t, focus)
	_style_tabs(theme, t, regular, focus)
	_style_popup_menu(theme, t, regular, dark)
	_style_tooltip(theme, t, regular)
	_style_option(theme, t, regular, focus, dark)
	_style_menubar(theme, t, regular, focus)
	_style_progress(theme, t)
	_style_scroll_container(theme, focus)
	_style_item_list(theme, t, regular, focus)
	_style_tree(theme, t, regular, focus)
	_style_link(theme, t, regular, focus)
	_style_toggle_controls(theme, t, regular, focus, empty, dark)
	_style_separators(theme, t)
	return theme


static func _load_font(path: String) -> Font:
	if ResourceLoader.exists(path):
		return load(path)
	var font := FontFile.new()
	font.load_dynamic_font(path)
	return font


static func _flat(
		bg: Color,
		radius: int = 4,
		border: Color = Color(0, 0, 0, 0),
		border_w: int = 0,
		ml: float = 4,
		mt: float = 4,
		mr: float = 4,
		mb: float = 4
	) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.corner_detail = 8
	sb.anti_aliasing = true
	if border_w > 0:
		sb.set_border_width_all(border_w)
		sb.border_color = border
	sb.content_margin_left = ml
	sb.content_margin_top = mt
	sb.content_margin_right = mr
	sb.content_margin_bottom = mb
	return sb


static func _elevation_button(bg: Color, t: Dictionary, pressed: bool, disabled: bool) -> StyleBoxFlat:
	var sb := _flat(bg, 4, t.stroke, 1, 11, 5, 11, 6)
	if pressed or disabled:
		sb.border_color = t.stroke
	else:
		# StyleBoxFlat has one border color. Use the stronger elevation stop
		# so the control still reads as a 1px contour like Gallery buttons.
		sb.border_color = t.stroke_secondary
		sb.border_width_bottom = 1
	return sb


static func _focus(t: Dictionary) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.draw_center = false
	sb.set_border_width_all(2)
	sb.border_color = t.focus_outer
	sb.set_corner_radius_all(4)
	sb.set_expand_margin_all(3)
	sb.content_margin_left = 4
	sb.content_margin_top = 4
	sb.content_margin_right = 4
	sb.content_margin_bottom = 4
	return sb


static func _style_label(theme: Theme, t: Dictionary, regular: Font, semibold: Font) -> void:
	theme.set_color("font_color", "Label", t.text)
	theme.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0))
	theme.set_font("font", "Label", regular)
	theme.set_font_size("font_size", "Label", 14)
	theme.set_constant("line_spacing", "Label", 3)
	theme.set_stylebox("normal", "Label", StyleBoxEmpty.new())
	theme.set_type_variation("CaptionLabel", "Label")
	theme.set_font_size("font_size", "CaptionLabel", 12)
	theme.set_color("font_color", "CaptionLabel", t.text_secondary)
	theme.set_type_variation("SubtitleLabel", "Label")
	theme.set_font("font", "SubtitleLabel", semibold)
	theme.set_font_size("font_size", "SubtitleLabel", 20)
	theme.set_type_variation("BodyStrongLabel", "Label")
	theme.set_font("font", "BodyStrongLabel", semibold)
	theme.set_font_size("font_size", "BodyStrongLabel", 14)


static func _style_panel(theme: Theme, t: Dictionary) -> void:
	# ExpanderContentPadding / surface-to-edge text: 16.
	var card := _flat(t.card_fill, 8, t.card_stroke, 1, 16, 16, 16, 16)
	var layer := _flat(t.layer, 8, t.card_stroke, 1, 0, 0, 0, 0)
	var window := _flat(t.layer, 8, t.surface_stroke, 1, 0, 0, 0, 0)
	window.shadow_color = t.shadow
	window.shadow_size = 16
	window.shadow_offset = Vector2(0, 8)
	theme.set_stylebox("panel", "Panel", card)
	theme.set_stylebox("panel", "PanelContainer", card)
	theme.set_type_variation("LayerPanel", "PanelContainer")
	theme.set_stylebox("panel", "LayerPanel", layer)
	theme.set_type_variation("CardPanel", "PanelContainer")
	theme.set_stylebox("panel", "CardPanel", card)
	theme.set_type_variation("WindowPanel", "PanelContainer")
	theme.set_stylebox("panel", "WindowPanel", window)


static func _style_button(theme: Theme, t: Dictionary, regular: Font, focus: StyleBoxFlat, accent: bool) -> void:
	var type := "AccentButton" if accent else "Button"
	if accent:
		theme.set_type_variation("AccentButton", "Button")
	var normal_bg: Color = t.accent_fill if accent else t.fill
	var hover_bg: Color = t.accent_fill_hover if accent else t.fill_hover
	var press_bg: Color = t.accent_fill_pressed if accent else t.fill_pressed
	var dis_bg: Color = t.accent_disabled if accent else t.fill_disabled
	var normal := _elevation_button(normal_bg, t, false, false)
	var hover := _elevation_button(hover_bg, t, false, false)
	var pressed := _elevation_button(press_bg, t, true, false)
	var disabled := _elevation_button(dis_bg, t, false, true)
	if accent:
		normal.border_color = t.stroke_on_accent
		hover.border_color = t.stroke_on_accent
		pressed.border_color = Color(0, 0, 0, 0)
		pressed.set_border_width_all(0)
		disabled.border_color = Color(0, 0, 0, 0)
	theme.set_stylebox("normal", type, normal)
	theme.set_stylebox("hover", type, hover)
	theme.set_stylebox("pressed", type, pressed)
	theme.set_stylebox("disabled", type, disabled)
	theme.set_stylebox("focus", type, focus)
	theme.set_stylebox("hover_pressed", type, pressed)
	theme.set_font("font", type, regular)
	theme.set_font_size("font_size", type, 14)
	var fg: Color = t.text_on_accent if accent else t.text
	var fg_press: Color = t.text_on_accent_secondary if accent else t.text_secondary
	var fg_dis: Color = t.text_on_accent_disabled if accent else t.text_disabled
	theme.set_color("font_color", type, fg)
	theme.set_color("font_hover_color", type, fg)
	theme.set_color("font_pressed_color", type, fg_press)
	theme.set_color("font_hover_pressed_color", type, fg_press)
	theme.set_color("font_focus_color", type, fg)
	theme.set_color("font_disabled_color", type, fg_dis)
	theme.set_constant("h_separation", type, 8)
	theme.set_constant("outline_size", type, 0)
	if not accent:
		theme.set_type_variation("SubtleButton", "Button")
		var subtle_n := _flat(Color(0, 0, 0, 0), 4, Color(0, 0, 0, 0), 0, 11, 5, 11, 6)
		var subtle_h := _flat(t.subtle_hover, 4, Color(0, 0, 0, 0), 0, 11, 5, 11, 6)
		var subtle_p := _flat(t.subtle_pressed, 4, Color(0, 0, 0, 0), 0, 11, 5, 11, 6)
		theme.set_stylebox("normal", "SubtleButton", subtle_n)
		theme.set_stylebox("hover", "SubtleButton", subtle_h)
		theme.set_stylebox("pressed", "SubtleButton", subtle_p)
		theme.set_stylebox("disabled", "SubtleButton", subtle_n)
		theme.set_stylebox("focus", "SubtleButton", focus)
		theme.set_color("font_color", "SubtleButton", t.text)
		theme.set_color("font_hover_color", "SubtleButton", t.text)
		theme.set_color("font_pressed_color", "SubtleButton", t.text_secondary)
		theme.set_color("font_disabled_color", "SubtleButton", t.text_disabled)
		theme.set_font("font", "SubtleButton", regular)
		theme.set_font_size("font_size", "SubtleButton", 14)
		theme.set_type_variation("CalendarDayButton", "Button")
		var day_n := _flat(Color(0, 0, 0, 0), 4, Color(0, 0, 0, 0), 0, 0, 0, 0, 0)
		var day_h := _flat(t.subtle_hover, 4, Color(0, 0, 0, 0), 0, 0, 0, 0, 0)
		var day_p := _flat(t.subtle_pressed, 4, Color(0, 0, 0, 0), 0, 0, 0, 0, 0)
		theme.set_stylebox("normal", "CalendarDayButton", day_n)
		theme.set_stylebox("hover", "CalendarDayButton", day_h)
		theme.set_stylebox("pressed", "CalendarDayButton", day_p)
		theme.set_stylebox("disabled", "CalendarDayButton", day_n)
		theme.set_stylebox("focus", "CalendarDayButton", focus)
		theme.set_color("font_color", "CalendarDayButton", t.text)
		theme.set_color("font_hover_color", "CalendarDayButton", t.text)
		theme.set_color("font_pressed_color", "CalendarDayButton", t.text)
		theme.set_color("font_disabled_color", "CalendarDayButton", t.text_disabled)
		theme.set_font("font", "CalendarDayButton", regular)
		theme.set_font_size("font_size", "CalendarDayButton", 14)
		theme.set_type_variation("ToggleButton", "Button")
		var tog_n := _elevation_button(t.fill, t, false, false)
		var tog_h := _elevation_button(t.fill_hover, t, false, false)
		var tog_p := _flat(t.accent_fill, 4, t.stroke_on_accent, 1, 11, 5, 11, 6)
		theme.set_stylebox("normal", "ToggleButton", tog_n)
		theme.set_stylebox("hover", "ToggleButton", tog_h)
		theme.set_stylebox("pressed", "ToggleButton", tog_p)
		theme.set_stylebox("hover_pressed", "ToggleButton", tog_p)
		theme.set_stylebox("disabled", "ToggleButton", _elevation_button(t.fill_disabled, t, false, true))
		theme.set_stylebox("focus", "ToggleButton", focus)
		theme.set_font("font", "ToggleButton", regular)
		theme.set_font_size("font_size", "ToggleButton", 14)
		theme.set_color("font_color", "ToggleButton", t.text)
		theme.set_color("font_hover_color", "ToggleButton", t.text)
		theme.set_color("font_pressed_color", "ToggleButton", t.text_on_accent)
		theme.set_color("font_hover_pressed_color", "ToggleButton", t.text_on_accent)
		theme.set_color("font_disabled_color", "ToggleButton", t.text_disabled)
		# SplitButtonPadding 11,6,11,7.
		var split_p := _elevation_button(t.fill, t, false, false)
		split_p.content_margin_top = 6
		split_p.content_margin_bottom = 7
		split_p.corner_radius_top_right = 0
		split_p.corner_radius_bottom_right = 0
		var split_d := _elevation_button(t.fill, t, false, false)
		split_d.content_margin_left = 8
		split_d.content_margin_right = 12
		split_d.content_margin_top = 6
		split_d.content_margin_bottom = 7
		split_d.corner_radius_top_left = 0
		split_d.corner_radius_bottom_left = 0
		theme.set_type_variation("SplitButtonPrimary", "Button")
		theme.set_stylebox("normal", "SplitButtonPrimary", split_p)
		theme.set_stylebox("hover", "SplitButtonPrimary", tog_h)
		theme.set_stylebox("pressed", "SplitButtonPrimary", _elevation_button(t.fill_pressed, t, true, false))
		theme.set_stylebox("focus", "SplitButtonPrimary", focus)
		theme.set_type_variation("SplitButtonDrop", "MenuButton")
		theme.set_stylebox("normal", "SplitButtonDrop", split_d)
		theme.set_stylebox("hover", "SplitButtonDrop", tog_h)
		theme.set_stylebox("pressed", "SplitButtonDrop", _elevation_button(t.fill_pressed, t, true, false))
		theme.set_stylebox("focus", "SplitButtonDrop", focus)
		theme.set_type_variation("AppBarButton", "Button")
		# Compact AppBar text buttons use 12 px side margin; icon buttons sit in a 48 px bar.
		var app_n := _flat(Color(0, 0, 0, 0), 4, Color(0, 0, 0, 0), 0, 12, 6, 12, 6)
		var app_h := _flat(t.subtle_hover, 4, Color(0, 0, 0, 0), 0, 12, 6, 12, 6)
		var app_p := _flat(t.subtle_pressed, 4, Color(0, 0, 0, 0), 0, 12, 6, 12, 6)
		theme.set_stylebox("normal", "AppBarButton", app_n)
		theme.set_stylebox("hover", "AppBarButton", app_h)
		theme.set_stylebox("pressed", "AppBarButton", app_p)
		theme.set_stylebox("disabled", "AppBarButton", app_n)
		theme.set_stylebox("focus", "AppBarButton", focus)
		theme.set_color("font_color", "AppBarButton", t.text)
		theme.set_color("font_hover_color", "AppBarButton", t.text)
		theme.set_color("font_pressed_color", "AppBarButton", t.text_secondary)
		theme.set_color("font_disabled_color", "AppBarButton", t.text_disabled)
		theme.set_font("font", "AppBarButton", regular)
		theme.set_font_size("font_size", "AppBarButton", 14)
		theme.set_constant("h_separation", "AppBarButton", 8)
		theme.set_constant("icon_max_width", "AppBarButton", 16)


static func _style_line_edit(theme: Theme, t: Dictionary, regular: Font, _focus_unused: StyleBoxFlat) -> void:
	var normal := _flat(t.fill, 4, t.stroke_secondary, 1, 10, 5, 6, 6)
	normal.border_width_bottom = 1
	var hover := normal.duplicate()
	hover.bg_color = t.fill_hover
	var active := _flat(t.fill_input_active, 4, t.stroke, 1, 10, 5, 6, 6)
	active.border_width_bottom = 2
	active.border_color = t.accent_fill
	var readonly := _flat(t.fill_disabled, 4, t.stroke, 1, 10, 5, 6, 6)
	theme.set_stylebox("normal", "LineEdit", normal)
	theme.set_stylebox("focus", "LineEdit", active)
	theme.set_stylebox("read_only", "LineEdit", readonly)
	theme.set_font("font", "LineEdit", regular)
	theme.set_font_size("font_size", "LineEdit", 14)
	theme.set_color("font_color", "LineEdit", t.text)
	theme.set_color("font_uneditable_color", "LineEdit", t.text_disabled)
	theme.set_color("font_placeholder_color", "LineEdit", t.text_tertiary)
	theme.set_color("font_selected_color", "LineEdit", t.text)
	theme.set_color("caret_color", "LineEdit", t.text)
	theme.set_color("selection_color", "LineEdit", t.selection)
	theme.set_color("clear_button_color", "LineEdit", t.text_secondary)
	theme.set_constant("caret_width", "LineEdit", 1)
	theme.set_constant("minimum_character_width", "LineEdit", 4)


static func _style_text_edit(theme: Theme, t: Dictionary, regular: Font, _focus_unused: StyleBoxFlat) -> void:
	var normal := _flat(t.fill, 4, t.stroke_secondary, 1, 10, 5, 6, 6)
	var active := _flat(t.fill_input_active, 4, t.accent_fill, 1, 10, 5, 6, 6)
	active.border_width_bottom = 2
	theme.set_stylebox("normal", "TextEdit", normal)
	theme.set_stylebox("focus", "TextEdit", active)
	theme.set_stylebox("read_only", "TextEdit", _flat(t.fill_disabled, 4, t.stroke, 1, 10, 5, 6, 6))
	theme.set_font("font", "TextEdit", regular)
	theme.set_font_size("font_size", "TextEdit", 14)
	theme.set_color("font_color", "TextEdit", t.text)
	theme.set_color("font_placeholder_color", "TextEdit", t.text_tertiary)
	theme.set_color("font_readonly_color", "TextEdit", t.text_disabled)
	theme.set_color("caret_color", "TextEdit", t.text)
	theme.set_color("selection_color", "TextEdit", t.selection)


static func _style_checkbox(theme: Theme, t: Dictionary, regular: Font, focus: StyleBoxFlat, empty: StyleBox, dark: bool) -> void:
	theme.set_stylebox("normal", "CheckBox", empty)
	theme.set_stylebox("pressed", "CheckBox", empty)
	theme.set_stylebox("hover", "CheckBox", empty)
	theme.set_stylebox("hover_pressed", "CheckBox", empty)
	theme.set_stylebox("disabled", "CheckBox", empty)
	theme.set_stylebox("focus", "CheckBox", focus)
	theme.set_font("font", "CheckBox", regular)
	theme.set_font_size("font_size", "CheckBox", 14)
	theme.set_color("font_color", "CheckBox", t.text)
	theme.set_color("font_hover_color", "CheckBox", t.text)
	theme.set_color("font_pressed_color", "CheckBox", t.text_secondary)
	theme.set_color("font_hover_pressed_color", "CheckBox", t.text_secondary)
	theme.set_color("font_focus_color", "CheckBox", t.text)
	theme.set_color("font_disabled_color", "CheckBox", t.text_disabled)
	# CheckBoxPadding left 8; RadioButton padding left 8.
	theme.set_constant("h_separation", "CheckBox", 8)
	theme.set_color("checkbox_checked_color", "CheckBox", Color(1, 1, 1, 1))
	theme.set_color("checkbox_unchecked_color", "CheckBox", Color(1, 1, 1, 1))
	theme.set_icon("unchecked", "CheckBox", _checkbox_icon(t, false, false, dark))
	theme.set_icon("unchecked_disabled", "CheckBox", _checkbox_icon(t, false, true, dark))
	theme.set_icon("checked", "CheckBox", _checkbox_icon(t, true, false, dark))
	theme.set_icon("checked_disabled", "CheckBox", _checkbox_icon(t, true, true, dark))
	theme.set_icon("radio_unchecked", "CheckBox", _radio_icon(t, false, false))
	theme.set_icon("radio_unchecked_disabled", "CheckBox", _radio_icon(t, false, true))
	theme.set_icon("radio_checked", "CheckBox", _radio_icon(t, true, false))
	theme.set_icon("radio_checked_disabled", "CheckBox", _radio_icon(t, true, true))


static func _style_slider(theme: Theme, t: Dictionary, focus: StyleBoxFlat, dark: bool) -> void:
	for type in ["HSlider", "VSlider"]:
		# SliderTrackThemeHeight 4, SliderTrackCornerRadius 2.
		var track := _flat(t.strong_fill, 2, Color(0, 0, 0, 0), 0, 0, 2, 0, 2)
		var fill := _flat(t.accent_fill, 2, Color(0, 0, 0, 0), 0, 0, 2, 0, 2)
		var fill_h := _flat(t.accent_fill_hover, 2, Color(0, 0, 0, 0), 0, 0, 2, 0, 2)
		theme.set_stylebox("slider", type, track)
		theme.set_stylebox("grabber_area", type, fill)
		theme.set_stylebox("grabber_area_highlight", type, fill_h)
		theme.set_stylebox("focus", type, focus)
		theme.set_icon("grabber", type, _slider_grabber(t, false, false, dark))
		theme.set_icon("grabber_highlight", type, _slider_grabber(t, true, false, dark))
		theme.set_icon("grabber_disabled", type, _slider_grabber(t, false, true, dark))
		theme.set_constant("center_grabber", type, 1)
		theme.set_constant("grabber_offset", type, 0)


static func _style_scrollbar(theme: Theme, t: Dictionary, focus: StyleBoxFlat) -> void:
	# ScrollBarSize 12; expanded thumb is 6 px inside the 12 px track.
	var track_h := _flat(Color(0, 0, 0, 0), 3, Color(0, 0, 0, 0), 0, 0, 3, 0, 3)
	var track_v := _flat(Color(0, 0, 0, 0), 3, Color(0, 0, 0, 0), 0, 3, 0, 3, 0)
	var grab := _flat(t.strong_fill, 3, Color(0, 0, 0, 0), 0, 3, 3, 3, 3)
	var grab_h := _flat(t.strong_fill, 3, Color(0, 0, 0, 0), 0, 3, 3, 3, 3)
	grab_h.bg_color = t.text_secondary
	var grab_p := grab_h.duplicate()
	for pair in [["HScrollBar", track_h], ["VScrollBar", track_v]]:
		var type: String = pair[0]
		theme.set_stylebox("scroll", type, pair[1])
		theme.set_stylebox("scroll_focus", type, focus)
		theme.set_stylebox("grabber", type, grab)
		theme.set_stylebox("grabber_highlight", type, grab_h)
		theme.set_stylebox("grabber_pressed", type, grab_p)
		var blank := ImageTexture.create_from_image(Image.create(1, 1, false, Image.FORMAT_RGBA8))
		theme.set_icon("increment", type, blank)
		theme.set_icon("increment_highlight", type, blank)
		theme.set_icon("increment_pressed", type, blank)
		theme.set_icon("decrement", type, blank)
		theme.set_icon("decrement_highlight", type, blank)
		theme.set_icon("decrement_pressed", type, blank)


static func _style_tabs(theme: Theme, t: Dictionary, regular: Font, focus: StyleBoxFlat) -> void:
	# WinUI TabView: selected tab is a filled rounded header that joins the
	# content surface. Unselected tabs stay flat on the strip.
	# TabViewSelectedItemHeaderPadding 9,3,5,4; unselected with close 8,3,4,3.
	var selected := _flat(t.tab_fill, 8, Color(0, 0, 0, 0), 0, 9, 3, 5, 4)
	selected.corner_radius_bottom_left = 0
	selected.corner_radius_bottom_right = 0
	selected.expand_margin_bottom = 4
	var hovered := _flat(t.subtle_hover, 8, Color(0, 0, 0, 0), 0, 8, 3, 4, 3)
	hovered.corner_radius_bottom_left = 0
	hovered.corner_radius_bottom_right = 0
	var unselected := _flat(Color(0, 0, 0, 0), 8, Color(0, 0, 0, 0), 0, 8, 3, 4, 3)
	var disabled := unselected.duplicate()
	var panel := _flat(t.tab_fill, 8, Color(0, 0, 0, 0), 0, 16, 16, 16, 16)
	panel.corner_radius_top_left = 0
	panel.corner_radius_top_right = 0
	# TabViewHeaderPadding 0,8,0,0.
	var strip := _flat(t.tab_strip, 0, Color(0, 0, 0, 0), 0, 0, 8, 0, 0)
	var close := _close_icon(t.text)
	for type in ["TabContainer", "TabBar"]:
		theme.set_stylebox("tab_selected", type, selected)
		theme.set_stylebox("tab_hovered", type, hovered)
		theme.set_stylebox("tab_unselected", type, unselected)
		theme.set_stylebox("tab_disabled", type, disabled)
		theme.set_stylebox("tab_focus", type, focus)
		theme.set_font("font", type, regular)
		theme.set_font_size("font_size", type, 12)
		theme.set_color("font_selected_color", type, t.text)
		theme.set_color("font_hovered_color", type, t.text)
		theme.set_color("font_unselected_color", type, t.text_secondary)
		theme.set_color("font_disabled_color", type, t.text_disabled)
		theme.set_color("icon_selected_color", type, t.text)
		theme.set_color("icon_hovered_color", type, t.text)
		theme.set_color("icon_unselected_color", type, t.text_secondary)
		theme.set_color("icon_disabled_color", type, t.text_disabled)
		theme.set_constant("tab_separation", type, 0)
		theme.set_constant("icon_max_width", type, 16)
	theme.set_constant("side_margin", "TabContainer", 0)
	# TabViewItemHeaderIconMargin right 10.
	theme.set_constant("icon_separation", "TabContainer", 10)
	theme.set_constant("h_separation", "TabBar", 10)
	theme.set_stylebox("panel", "TabContainer", panel)
	theme.set_stylebox("tabbar_background", "TabContainer", strip)
	theme.set_icon("close", "TabBar", close)
	theme.set_stylebox("button_highlight", "TabBar", _flat(t.subtle_hover, 4, Color(0, 0, 0, 0), 0, 2, 2, 2, 2))
	theme.set_stylebox("button_pressed", "TabBar", _flat(t.subtle_pressed, 4, Color(0, 0, 0, 0), 0, 2, 2, 2, 2))
	theme.set_type_variation("TabViewPanel", "PanelContainer")
	theme.set_stylebox("panel", "TabViewPanel", panel)
	theme.set_type_variation("TabStripPanel", "PanelContainer")
	theme.set_stylebox("panel", "TabStripPanel", strip)


static func _style_popup_menu(theme: Theme, t: Dictionary, regular: Font, dark: bool) -> void:
	# MenuFlyoutPresenterThemePadding 0,2,0,2 plus MenuFlyoutItemMargin 4,2,4,2.
	var panel := _flat(t.acrylic, 8, t.surface_stroke, 1, 4, 4, 4, 4)
	panel.shadow_color = t.shadow
	panel.shadow_size = 12
	panel.shadow_offset = Vector2(0, 8)
	# MenuFlyoutItemThemePadding 11,8,11,9. Min item height is 32.
	var hover := _flat(t.subtle_hover, 4, Color(0, 0, 0, 0), 0, 11, 8, 11, 9)
	var sep := StyleBoxLine.new()
	sep.color = t.divider
	sep.thickness = 1
	theme.set_stylebox("panel", "PopupMenu", panel)
	theme.set_stylebox("hover", "PopupMenu", hover)
	theme.set_stylebox("separator", "PopupMenu", sep)
	theme.set_stylebox("labeled_separator_left", "PopupMenu", sep)
	theme.set_stylebox("labeled_separator_right", "PopupMenu", sep)
	theme.set_stylebox("panel", "PopupPanel", panel)
	theme.set_font("font", "PopupMenu", regular)
	theme.set_font_size("font_size", "PopupMenu", 14)
	theme.set_color("font_color", "PopupMenu", t.text)
	theme.set_color("font_hover_color", "PopupMenu", t.text)
	theme.set_color("font_disabled_color", "PopupMenu", t.text_disabled)
	theme.set_color("font_accelerator_color", "PopupMenu", t.text_secondary)
	theme.set_color("font_separator_color", "PopupMenu", t.text_secondary)
	# PopupMenu item height is the font height. 13 px separation brings the row near MenuFlyoutThemeMinHeight 32.
	theme.set_constant("v_separation", "PopupMenu", 13)
	theme.set_constant("h_separation", "PopupMenu", 12)
	theme.set_constant("item_start_padding", "PopupMenu", 11)
	theme.set_constant("item_end_padding", "PopupMenu", 11)
	theme.set_icon("checked", "PopupMenu", _checkbox_icon(t, true, false, dark))
	theme.set_icon("checked_disabled", "PopupMenu", _checkbox_icon(t, true, true, dark))
	theme.set_icon("unchecked", "PopupMenu", _checkbox_icon(t, false, false, dark))
	theme.set_icon("unchecked_disabled", "PopupMenu", _checkbox_icon(t, false, true, dark))
	theme.set_icon("radio_checked", "PopupMenu", _radio_icon(t, true, false))
	theme.set_icon("radio_checked_disabled", "PopupMenu", _radio_icon(t, true, true))
	theme.set_icon("radio_unchecked", "PopupMenu", _radio_icon(t, false, false))
	theme.set_icon("radio_unchecked_disabled", "PopupMenu", _radio_icon(t, false, true))
	theme.set_icon("submenu", "PopupMenu", _chevron_icon(t.text, false))
	theme.set_icon("submenu_mirrored", "PopupMenu", _chevron_icon(t.text, true))


static func _style_tooltip(theme: Theme, t: Dictionary, regular: Font) -> void:
	var panel := _flat(t.acrylic, 4, t.surface_stroke, 1, 9, 6, 9, 8)
	panel.shadow_color = t.shadow
	panel.shadow_size = 8
	panel.shadow_offset = Vector2(0, 4)
	theme.set_type_variation("TooltipPanel", "PopupPanel")
	theme.set_stylebox("panel", "TooltipPanel", panel)
	theme.set_type_variation("TooltipLabel", "Label")
	theme.set_font("font", "TooltipLabel", regular)
	theme.set_font_size("font_size", "TooltipLabel", 12)
	theme.set_color("font_color", "TooltipLabel", t.text)
	theme.set_color("font_shadow_color", "TooltipLabel", Color(0, 0, 0, 0))


static func _style_option(theme: Theme, t: Dictionary, regular: Font, focus: StyleBoxFlat, dark: bool) -> void:
	# ComboBoxPadding 12,5,0,7. Glyph is 12 px with a 14 px right margin.
	var combo_n := _elevation_button(t.fill, t, false, false)
	var combo_h := _elevation_button(t.fill_hover, t, false, false)
	var combo_p := _elevation_button(t.fill_pressed, t, true, false)
	var combo_d := _elevation_button(t.fill_disabled, t, false, true)
	for box in [combo_n, combo_h, combo_p, combo_d]:
		box.content_margin_left = 12
		box.content_margin_top = 5
		box.content_margin_right = 26
		box.content_margin_bottom = 7
	theme.set_stylebox("normal", "OptionButton", combo_n)
	theme.set_stylebox("hover", "OptionButton", combo_h)
	theme.set_stylebox("pressed", "OptionButton", combo_p)
	theme.set_stylebox("disabled", "OptionButton", combo_d)
	theme.set_stylebox("focus", "OptionButton", focus)
	theme.set_font("font", "OptionButton", regular)
	theme.set_font_size("font_size", "OptionButton", 14)
	theme.set_color("font_color", "OptionButton", t.text)
	theme.set_color("font_hover_color", "OptionButton", t.text)
	theme.set_color("font_pressed_color", "OptionButton", t.text_secondary)
	theme.set_color("font_disabled_color", "OptionButton", t.text_disabled)
	theme.set_icon("arrow", "OptionButton", _chevron_icon(t.text_secondary, false, true))
	theme.set_constant("arrow_margin", "OptionButton", 14)
	theme.set_constant("h_separation", "OptionButton", 8)


static func _style_menubar(theme: Theme, t: Dictionary, regular: Font, focus: StyleBoxFlat) -> void:
	# MenuBarHeight 40; MenuBarItemButtonPadding 10,4,10,4; MenuBarItemMargin 4.
	var bar_n := _flat(Color(0, 0, 0, 0), 4, Color(0, 0, 0, 0), 0, 10, 4, 10, 4)
	theme.set_stylebox("normal", "MenuBar", bar_n)
	theme.set_stylebox("hover", "MenuBar", _flat(t.subtle_hover, 4, Color(0, 0, 0, 0), 0, 10, 4, 10, 4))
	theme.set_stylebox("pressed", "MenuBar", _flat(t.subtle_pressed, 4, Color(0, 0, 0, 0), 0, 10, 4, 10, 4))
	theme.set_stylebox("disabled", "MenuBar", bar_n)
	theme.set_stylebox("focus", "MenuBar", focus)
	theme.set_font("font", "MenuBar", regular)
	theme.set_font_size("font_size", "MenuBar", 14)
	theme.set_color("font_color", "MenuBar", t.text)
	theme.set_color("font_hover_color", "MenuBar", t.text)
	theme.set_color("font_pressed_color", "MenuBar", t.text)
	theme.set_color("font_disabled_color", "MenuBar", t.text_disabled)
	theme.set_constant("h_separation", "MenuBar", 4)
	theme.set_stylebox("normal", "MenuButton", theme.get_stylebox("normal", "AppBarButton"))
	theme.set_stylebox("hover", "MenuButton", theme.get_stylebox("hover", "AppBarButton"))
	theme.set_stylebox("pressed", "MenuButton", theme.get_stylebox("pressed", "AppBarButton"))
	theme.set_stylebox("disabled", "MenuButton", theme.get_stylebox("disabled", "AppBarButton"))
	theme.set_stylebox("focus", "MenuButton", focus)
	theme.set_font("font", "MenuButton", regular)
	theme.set_font_size("font_size", "MenuButton", 14)
	theme.set_color("font_color", "MenuButton", t.text)
	theme.set_color("font_hover_color", "MenuButton", t.text)
	theme.set_color("font_pressed_color", "MenuButton", t.text_secondary)
	theme.set_color("font_disabled_color", "MenuButton", t.text_disabled)


static func _style_separators(theme: Theme, t: Dictionary) -> void:
	var horizontal := StyleBoxLine.new()
	horizontal.color = t.divider
	horizontal.thickness = 1
	horizontal.content_margin_left = 0
	horizontal.content_margin_right = 0
	horizontal.content_margin_top = 3
	horizontal.content_margin_bottom = 4
	var vertical := StyleBoxLine.new()
	vertical.color = t.divider
	vertical.thickness = 1
	vertical.vertical = true
	vertical.content_margin_top = 8
	vertical.content_margin_bottom = 8
	theme.set_stylebox("separator", "HSeparator", horizontal)
	theme.set_stylebox("separator", "VSeparator", vertical)
	# NavigationViewItemSeparatorMargin is 0,3,0,4 and is applied on the separator style.
	theme.set_constant("separation", "HSeparator", 0)
	theme.set_constant("separation", "VSeparator", 5)


static func _style_progress(theme: Theme, t: Dictionary) -> void:
	theme.set_stylebox("background", "ProgressBar", _flat(t.strong_fill, 2, Color(0, 0, 0, 0), 0, 0, 0, 0, 0))
	theme.set_stylebox("fill", "ProgressBar", _flat(t.accent_fill, 2, Color(0, 0, 0, 0), 0, 0, 0, 0, 0))
	theme.set_color("font_color", "ProgressBar", t.text)


static func _style_scroll_container(theme: Theme, focus: StyleBoxFlat) -> void:
	theme.set_stylebox("panel", "ScrollContainer", StyleBoxEmpty.new())
	theme.set_stylebox("focus", "ScrollContainer", focus)


static func _nav_item_style(bg: Color) -> StyleBoxFlat:
	# OverlayCornerRadius 8. Row pitch is 40; inset the fill by NavigationViewItemButtonMargin 4,2.
	var sb := _flat(bg, 8, Color(0, 0, 0, 0), 0, 0, 0, 0, 0)
	sb.expand_margin_left = -4
	sb.expand_margin_top = -2
	sb.expand_margin_right = -4
	sb.expand_margin_bottom = -2
	return sb


static func _style_tree(theme: Theme, t: Dictionary, regular: Font, focus: StyleBoxFlat) -> void:
	# NavigationView left item, default density:
	# button margin 4,2; min height 36; icon column max(0, compact pane 48 - 8) = 40;
	# icon 16 centered in that column; content margin 4,-1,8,-1; child indent 31.
	var selected := _nav_item_style(t.subtle_hover)
	var hovered := _nav_item_style(t.subtle_hover)
	theme.set_stylebox("panel", "Tree", StyleBoxEmpty.new())
	theme.set_stylebox("focus", "Tree", focus)
	theme.set_stylebox("selected", "Tree", selected)
	theme.set_stylebox("selected_focus", "Tree", selected)
	theme.set_stylebox("hovered", "Tree", hovered)
	theme.set_stylebox("hovered_selected", "Tree", selected)
	theme.set_stylebox("hovered_selected_focus", "Tree", selected)
	theme.set_stylebox("cursor", "Tree", StyleBoxEmpty.new())
	theme.set_stylebox("cursor_unfocused", "Tree", StyleBoxEmpty.new())
	theme.set_font("font", "Tree", regular)
	theme.set_font_size("font_size", "Tree", 14)
	theme.set_color("font_color", "Tree", t.text)
	theme.set_color("font_hovered_color", "Tree", t.text)
	theme.set_color("font_selected_color", "Tree", t.text)
	theme.set_color("font_hovered_selected_color", "Tree", t.text)
	theme.set_color("guide_color", "Tree", Color(0, 0, 0, 0))
	theme.set_color("relationship_line_color", "Tree", Color(0, 0, 0, 0))
	theme.set_constant("draw_guides", "Tree", 0)
	theme.set_constant("draw_relationship_lines", "Tree", 0)
	# 36 px item plus 2+2 margin. Tree adds v_separation twice, so 2 yields a 40 px pitch.
	theme.set_constant("v_separation", "Tree", 2)
	# hide_folding uses h_separation as the item start. 4 margin + 12 px to center a 16 px icon in the 40 px column.
	theme.set_constant("h_separation", "Tree", 16)
	theme.set_constant("icon_h_separation", "Tree", 16)
	theme.set_constant("item_margin", "Tree", 31)
	theme.set_constant("inner_item_margin_left", "Tree", 0)
	theme.set_constant("inner_item_margin_right", "Tree", 14)
	theme.set_constant("inner_item_margin_top", "Tree", 0)
	theme.set_constant("inner_item_margin_bottom", "Tree", 0)
	theme.set_constant("icon_max_width", "Tree", 16)
	theme.set_constant("button_margin", "Tree", 8)
	theme.set_icon("arrow", "Tree", _chevron_icon(t.text_secondary, false, true))
	theme.set_icon("arrow_collapsed", "Tree", _chevron_icon(t.text_secondary, false, false))
	theme.set_icon("arrow_collapsed_mirrored", "Tree", _chevron_icon(t.text_secondary, true, false))
	_style_nav_item_button(theme, t, regular, focus)


static func _style_nav_item_button(theme: Theme, t: Dictionary, regular: Font, focus: StyleBoxFlat) -> void:
	theme.set_type_variation("NavItemButton", "Button")
	var normal := _flat(Color(0, 0, 0, 0), 8, Color(0, 0, 0, 0), 0, 12, 0, 14, 0)
	var hover := _flat(t.subtle_hover, 8, Color(0, 0, 0, 0), 0, 12, 0, 14, 0)
	theme.set_stylebox("normal", "NavItemButton", normal)
	theme.set_stylebox("hover", "NavItemButton", hover)
	theme.set_stylebox("pressed", "NavItemButton", hover)
	theme.set_stylebox("hover_pressed", "NavItemButton", hover)
	theme.set_stylebox("disabled", "NavItemButton", normal)
	theme.set_stylebox("focus", "NavItemButton", focus)
	theme.set_color("font_color", "NavItemButton", t.text)
	theme.set_color("font_hover_color", "NavItemButton", t.text)
	theme.set_color("font_pressed_color", "NavItemButton", t.text)
	theme.set_color("font_hover_pressed_color", "NavItemButton", t.text)
	theme.set_color("font_focus_color", "NavItemButton", t.text)
	theme.set_color("font_disabled_color", "NavItemButton", t.text_disabled)
	theme.set_font("font", "NavItemButton", regular)
	theme.set_font_size("font_size", "NavItemButton", 14)
	theme.set_constant("h_separation", "NavItemButton", 16)
	theme.set_constant("icon_max_width", "NavItemButton", 16)


static func _style_link(theme: Theme, t: Dictionary, regular: Font, focus: StyleBoxFlat) -> void:
	theme.set_type_variation("HyperlinkButton", "LinkButton")
	theme.set_font("font", "HyperlinkButton", regular)
	theme.set_font_size("font_size", "HyperlinkButton", 14)
	theme.set_color("font_color", "HyperlinkButton", t.accent_text)
	theme.set_color("font_hover_color", "HyperlinkButton", t.accent_fill)
	theme.set_color("font_pressed_color", "HyperlinkButton", t.accent_text)
	theme.set_color("font_focus_color", "HyperlinkButton", t.accent_text)
	theme.set_color("font_disabled_color", "HyperlinkButton", t.text_disabled)
	theme.set_stylebox("focus", "HyperlinkButton", focus)
	theme.set_constant("underline_spacing", "HyperlinkButton", 2)
	theme.set_font("font", "LinkButton", regular)
	theme.set_font_size("font_size", "LinkButton", 14)
	theme.set_color("font_color", "LinkButton", t.accent_text)
	theme.set_color("font_hover_color", "LinkButton", t.accent_fill)
	theme.set_stylebox("focus", "LinkButton", focus)


static func _style_toggle_controls(theme: Theme, t: Dictionary, regular: Font, focus: StyleBoxFlat, empty: StyleBox, dark: bool) -> void:
	theme.set_stylebox("normal", "CheckButton", empty)
	theme.set_stylebox("pressed", "CheckButton", empty)
	theme.set_stylebox("hover", "CheckButton", empty)
	theme.set_stylebox("hover_pressed", "CheckButton", empty)
	theme.set_stylebox("disabled", "CheckButton", empty)
	theme.set_stylebox("focus", "CheckButton", focus)
	theme.set_font("font", "CheckButton", regular)
	theme.set_font_size("font_size", "CheckButton", 14)
	theme.set_color("font_color", "CheckButton", t.text)
	theme.set_color("font_hover_color", "CheckButton", t.text)
	theme.set_color("font_pressed_color", "CheckButton", t.text)
	theme.set_color("font_disabled_color", "CheckButton", t.text_disabled)
	theme.set_constant("h_separation", "CheckButton", 12)
	theme.set_icon("checked", "CheckButton", _switch_icon(t, true, false, dark))
	theme.set_icon("checked_disabled", "CheckButton", _switch_icon(t, true, true, dark))
	theme.set_icon("unchecked", "CheckButton", _switch_icon(t, false, false, dark))
	theme.set_icon("unchecked_disabled", "CheckButton", _switch_icon(t, false, true, dark))
	theme.set_type_variation("ToggleSwitch", "CheckButton")
	theme.set_stylebox("normal", "ToggleSwitch", empty)
	theme.set_stylebox("pressed", "ToggleSwitch", empty)
	theme.set_stylebox("hover", "ToggleSwitch", empty)
	theme.set_stylebox("hover_pressed", "ToggleSwitch", empty)
	theme.set_stylebox("disabled", "ToggleSwitch", empty)
	theme.set_stylebox("focus", "ToggleSwitch", focus)
	theme.set_font("font", "ToggleSwitch", regular)
	theme.set_font_size("font_size", "ToggleSwitch", 14)
	theme.set_color("font_color", "ToggleSwitch", t.text)
	# Gap between the 40 px switch and its label is 12.
	theme.set_constant("h_separation", "ToggleSwitch", 12)
	theme.set_icon("checked", "ToggleSwitch", _switch_icon(t, true, false, dark))
	theme.set_icon("checked_disabled", "ToggleSwitch", _switch_icon(t, true, true, dark))
	theme.set_icon("unchecked", "ToggleSwitch", _switch_icon(t, false, false, dark))
	theme.set_icon("unchecked_disabled", "ToggleSwitch", _switch_icon(t, false, true, dark))


static func _style_item_list(theme: Theme, t: Dictionary, regular: Font, focus: StyleBoxFlat) -> void:
	theme.set_stylebox("panel", "ItemList", _flat(t.fill, 4, t.stroke, 1, 4, 4, 4, 4))
	theme.set_stylebox("focus", "ItemList", focus)
	theme.set_stylebox("hovered", "ItemList", _flat(t.subtle_hover, 4))
	theme.set_stylebox("selected", "ItemList", _flat(t.subtle_pressed, 4))
	theme.set_stylebox("selected_focus", "ItemList", _flat(t.subtle_hover, 4))
	theme.set_stylebox("hovered_selected", "ItemList", _flat(t.subtle_hover, 4))
	theme.set_stylebox("hovered_selected_focus", "ItemList", _flat(t.subtle_hover, 4))
	theme.set_font("font", "ItemList", regular)
	theme.set_color("font_color", "ItemList", t.text)
	theme.set_color("font_hovered_color", "ItemList", t.text)
	theme.set_color("font_selected_color", "ItemList", t.text)


static func _checkbox_icon(t: Dictionary, checked: bool, disabled: bool, dark: bool) -> ImageTexture:
	var img := Image.create(20, 20, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var fill: Color
	var stroke: Color
	var mark: Color
	if checked:
		fill = t.accent_disabled if disabled else t.accent_fill
		stroke = fill
		mark = t.text_on_accent_disabled if disabled else t.text_on_accent
	else:
		fill = Color(0, 0, 0, 0) if disabled else t.alt_fill
		stroke = t.stroke_strong_disabled if disabled else t.stroke_strong
		mark = Color(0, 0, 0, 0)
	_fill_round_rect(img, 1, 1, 18, 18, 4, fill, stroke)
	if checked:
		_draw_check(img, mark)
	return ImageTexture.create_from_image(img)


static func _radio_icon(t: Dictionary, checked: bool, disabled: bool) -> ImageTexture:
	var img := Image.create(20, 20, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var stroke: Color = t.stroke_strong_disabled if disabled else t.stroke_strong
	var fill: Color = t.accent_fill if checked else t.alt_fill
	if disabled and checked:
		fill = t.accent_disabled
	_fill_circle(img, 10.0, 10.0, 8.5, fill, stroke)
	if checked:
		_fill_circle(img, 10.0, 10.0, 4.0, t.text_on_accent if not disabled else t.text_on_accent_disabled, Color(0, 0, 0, 0))
	return ImageTexture.create_from_image(img)


static func _slider_grabber(t: Dictionary, hover: bool, disabled: bool, dark: bool) -> ImageTexture:
	# SliderHorizontalThumbWidth/Height 18; inner thumb 12.
	var img := Image.create(18, 18, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var outer: Color = t.solid_fill
	var inner: Color = t.accent_disabled if disabled else (t.accent_fill_hover if hover else t.accent_fill)
	_fill_circle(img, 9.0, 9.0, 8.5, outer, t.stroke_secondary)
	_fill_circle(img, 9.0, 9.0, 6.0 if hover else 5.5, inner, Color(0, 0, 0, 0))
	return ImageTexture.create_from_image(img)


static func _switch_icon(t: Dictionary, checked: bool, disabled: bool, _dark: bool) -> ImageTexture:
	var img := Image.create(40, 20, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var track: Color
	var knob: Color
	if checked:
		track = t.accent_disabled if disabled else t.accent_fill
		knob = t.text_on_accent_disabled if disabled else t.text_on_accent
	else:
		track = t.fill_disabled if disabled else t.alt_fill
		knob = t.text_disabled if disabled else t.text_secondary
	_fill_round_rect(img, 1, 1, 38, 18, 9, track, t.stroke_strong if not checked else track)
	var cx := 30.0 if checked else 10.0
	_fill_circle(img, cx, 10.0, 6.0, knob, Color(0, 0, 0, 0))
	return ImageTexture.create_from_image(img)


static func _close_icon(color: Color) -> ImageTexture:
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_stroke_line(img, Vector2(3.0, 3.0), Vector2(9.0, 9.0), color)
	_stroke_line(img, Vector2(9.0, 3.0), Vector2(3.0, 9.0), color)
	return ImageTexture.create_from_image(img)


static func _chevron_icon(color: Color, mirror: bool, down: bool = false) -> ImageTexture:
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for i in 5:
		var y := 3 + i
		var x1 := 4 + i if not mirror else 8 - i
		var x2 := 4 + (4 - i) if not mirror else 8 - (4 - i)
		if down:
			img.set_pixel(3 + i, 4 + i, color)
			img.set_pixel(9 - i, 4 + i, color)
		else:
			img.set_pixel(x1, y, color)
			img.set_pixel(x2, y, color)
	return ImageTexture.create_from_image(img)


static func _fill_round_rect(img: Image, x: int, y: int, w: int, h: int, r: int, fill: Color, stroke: Color) -> void:
	for py in range(y, y + h):
		for px in range(x, x + w):
			var dx := 0.0
			var dy := 0.0
			if px < x + r and py < y + r:
				dx = float(x + r - px) - 0.5
				dy = float(y + r - py) - 0.5
			elif px >= x + w - r and py < y + r:
				dx = float(px - (x + w - r)) + 0.5
				dy = float(y + r - py) - 0.5
			elif px < x + r and py >= y + h - r:
				dx = float(x + r - px) - 0.5
				dy = float(py - (y + h - r)) + 0.5
			elif px >= x + w - r and py >= y + h - r:
				dx = float(px - (x + w - r)) + 0.5
				dy = float(py - (y + h - r)) + 0.5
			var dist := sqrt(dx * dx + dy * dy)
			var inside := dist <= float(r) if (dx != 0.0 or dy != 0.0) else true
			if not inside:
				continue
			var edge := false
			if dx != 0.0 or dy != 0.0:
				edge = dist >= float(r) - 1.2
			else:
				edge = px == x or py == y or px == x + w - 1 or py == y + h - 1
			img.set_pixel(px, py, stroke if edge and stroke.a > 0.0 else fill)


static func _fill_circle(img: Image, cx: float, cy: float, radius: float, fill: Color, stroke: Color) -> void:
	var minx := int(floor(cx - radius - 1))
	var maxx := int(ceil(cx + radius + 1))
	var miny := int(floor(cy - radius - 1))
	var maxy := int(ceil(cy + radius + 1))
	for py in range(miny, maxy + 1):
		for px in range(minx, maxx + 1):
			if px < 0 or py < 0 or px >= img.get_width() or py >= img.get_height():
				continue
			var d := Vector2(px + 0.5 - cx, py + 0.5 - cy).length()
			if d <= radius:
				var edge := stroke.a > 0.0 and d >= radius - 1.15
				img.set_pixel(px, py, stroke if edge else fill)


static func _draw_check(img: Image, color: Color) -> void:
	var pts := [Vector2(5, 10), Vector2(8.5, 13.5), Vector2(15, 6.5)]
	_stroke_line(img, pts[0], pts[1], color)
	_stroke_line(img, pts[1], pts[2], color)


static func _stroke_line(img: Image, a: Vector2, b: Vector2, color: Color) -> void:
	var steps := int(ceil(a.distance_to(b) * 2.0))
	for i in steps + 1:
		var p := a.lerp(b, float(i) / float(maxi(steps, 1)))
		for oy in range(-1, 2):
			for ox in range(-1, 2):
				var x := int(round(p.x)) + ox
				var y := int(round(p.y)) + oy
				if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
					if Vector2(ox, oy).length() <= 1.1:
						img.set_pixel(x, y, color)
