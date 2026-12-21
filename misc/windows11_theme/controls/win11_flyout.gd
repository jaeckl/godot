@tool
class_name Win11Flyout
extends VBoxContainer

## WinUI Flyout. Presenter min width 96, padding 16,15,16,17.

@export var button_text: String = "Empty cart"
@export var message: String = "All items will be removed. Do you want to continue?"
@export var confirm_text: String = "Yes, empty my cart"

signal confirmed

var _button: Button
var _overlay: Control


func _ready() -> void:
	size_flags_horizontal = SIZE_SHRINK_BEGIN
	_button = Win11Button.new()
	_button.text = button_text
	_button.pressed.connect(open_flyout)
	add_child(_button)


func _exit_tree() -> void:
	close_flyout()


func open_flyout() -> void:
	close_flyout()
	var host := _host()
	if host == null or _button == null:
		return
	_overlay = Control.new()
	_overlay.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_overlay.mouse_filter = MOUSE_FILTER_STOP
	_overlay.gui_input.connect(_on_overlay_input)
	host.add_child(_overlay)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(300, 0)
	panel.mouse_filter = MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", _panel_style())
	_overlay.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	var copy := Label.new()
	copy.text = message
	copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	copy.custom_minimum_size = Vector2(268, 0)
	box.add_child(copy)
	var confirm := Win11Button.new()
	confirm.text = confirm_text
	confirm.pressed.connect(_confirm)
	box.add_child(confirm)
	var rect := _button.get_global_rect()
	var host_control := host as Control
	var origin := rect.position + Vector2(0, rect.size.y + 4)
	if host_control:
		origin -= host_control.global_position
	panel.position = origin
	panel.reset_size()


func close_flyout() -> void:
	if _overlay and is_instance_valid(_overlay):
		_overlay.queue_free()
	_overlay = null


func _confirm() -> void:
	close_flyout()
	confirmed.emit()


func _on_overlay_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		close_flyout()


func _panel_style() -> StyleBoxFlat:
	var dark := is_inside_tree() and get_theme_color("font_color", "Label").r > 0.5
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("2c2c2c") if dark else Color("f9f9f9")
	panel.border_color = Color(0.45, 0.45, 0.45, 0.45)
	panel.set_border_width_all(1)
	panel.set_corner_radius_all(8)
	panel.content_margin_left = 16
	panel.content_margin_top = 15
	panel.content_margin_right = 16
	panel.content_margin_bottom = 17
	panel.shadow_color = Color(0, 0, 0, 0.22)
	panel.shadow_size = 12
	panel.shadow_offset = Vector2(0, 8)
	return panel


func _host() -> Node:
	var node: Node = self
	while node.get_parent() and not (node.get_parent() is Viewport):
		node = node.get_parent()
	return node
