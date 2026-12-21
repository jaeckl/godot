@tool
class_name Win11Popup
extends VBoxContainer

## WinUI Popup. Gallery sample uses a 240 px surface and a Close button.

@export var button_text: String = "Show Popup (using Offset)"
@export var light_dismiss: bool = true

var _button: Button
var _overlay: Control


func _ready() -> void:
	size_flags_horizontal = SIZE_SHRINK_BEGIN
	_button = Win11Button.new()
	_button.text = button_text
	_button.pressed.connect(open_popup)
	add_child(_button)


func _exit_tree() -> void:
	close_popup()


func open_popup() -> void:
	close_popup()
	var host := _host()
	if host == null or _button == null:
		return
	_overlay = Control.new()
	_overlay.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_overlay.mouse_filter = MOUSE_FILTER_STOP if light_dismiss else MOUSE_FILTER_IGNORE
	if light_dismiss:
		_overlay.gui_input.connect(_on_overlay_input)
	host.add_child(_overlay)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(240, 160)
	panel.mouse_filter = MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", _panel_style())
	_overlay.add_child(panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var title := Label.new()
	title.text = "Simple Popup"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 16)
	box.add_child(title)
	var close := Win11Button.new()
	close.text = "Close"
	close.size_flags_horizontal = SIZE_SHRINK_CENTER
	close.pressed.connect(close_popup)
	box.add_child(close)
	var rect := _button.get_global_rect()
	var host_control := host as Control
	var origin := rect.position + Vector2(0, rect.size.y + 8)
	if host_control:
		origin -= host_control.global_position
	panel.position = origin
	panel.size = Vector2(240, 160)


func close_popup() -> void:
	if _overlay and is_instance_valid(_overlay):
		_overlay.queue_free()
	_overlay = null


func _on_overlay_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		close_popup()


func _panel_style() -> StyleBoxFlat:
	var dark := is_inside_tree() and get_theme_color("font_color", "Label").r > 0.5
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("2c2c2c") if dark else Color("f9f9f9")
	panel.border_color = Color(0.45, 0.45, 0.45, 0.45)
	panel.set_border_width_all(1)
	panel.set_corner_radius_all(8)
	panel.content_margin_left = 16
	panel.content_margin_top = 16
	panel.content_margin_right = 16
	panel.content_margin_bottom = 16
	panel.shadow_color = Color(0, 0, 0, 0.22)
	panel.shadow_size = 12
	panel.shadow_offset = Vector2(0, 8)
	return panel


func _host() -> Node:
	var node: Node = self
	while node.get_parent() and not (node.get_parent() is Viewport):
		node = node.get_parent()
	return node
