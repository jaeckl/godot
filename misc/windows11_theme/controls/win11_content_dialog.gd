@tool
class_name Win11ContentDialog
extends Node

## WinUI ContentDialog. Min width 320, padding 24, command spacing 8.

signal closed(result: String)

@export var title: String = "Save your work?"
@export var primary_button_text: String = "Save"
@export var secondary_button_text: String = "Don't Save"
@export var close_button_text: String = "Cancel"
@export var default_primary: bool = true
@export var body_text: String = "Lorem ipsum dolor sit amet, adipisicing elit."
@export var checkbox_text: String = "Upload your content to the cloud."

var _overlay: Control


func _exit_tree() -> void:
	if _overlay and is_instance_valid(_overlay):
		_overlay.queue_free()
	_overlay = null


func show_dialog() -> void:
	if _overlay and is_instance_valid(_overlay):
		return
	var host := _host()
	if host == null:
		return
	_overlay = Control.new()
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	host.add_child(_overlay)
	var smoke := ColorRect.new()
	smoke.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	smoke.color = Color(0, 0, 0, 0.30)
	smoke.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.add_child(smoke)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(center)
	center.add_child(_dialog_panel())
	_overlay.gui_input.connect(_on_overlay_input)


func _dialog_panel() -> Control:
	var dark := _dark()
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(448, 184)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("202020") if dark else Color("f3f3f3")
	style.border_color = Color(0.46, 0.46, 0.46, 0.4)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.shadow_color = Color(0, 0, 0, 0.28)
	style.shadow_size = 16
	style.shadow_offset = Vector2(0, 8)
	panel.add_theme_stylebox_override("panel", style)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 0)
	panel.add_child(root)
	var body := MarginContainer.new()
	body.add_theme_constant_override("margin_left", 24)
	body.add_theme_constant_override("margin_top", 24)
	body.add_theme_constant_override("margin_right", 24)
	body.add_theme_constant_override("margin_bottom", 24)
	root.add_child(body)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	body.add_child(column)
	var heading := Label.new()
	heading.text = title
	heading.theme_type_variation = "SubtitleLabel"
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(heading)
	var copy := Label.new()
	copy.text = body_text
	copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(copy)
	if not checkbox_text.is_empty():
		var check := Win11CheckBox.new()
		check.text = checkbox_text
		column.add_child(check)
	var rule := HSeparator.new()
	root.add_child(rule)
	var commands := MarginContainer.new()
	commands.add_theme_constant_override("margin_left", 24)
	commands.add_theme_constant_override("margin_top", 24)
	commands.add_theme_constant_override("margin_right", 24)
	commands.add_theme_constant_override("margin_bottom", 24)
	root.add_child(commands)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	commands.add_child(row)
	row.add_child(_command(primary_button_text, "primary", default_primary))
	if not secondary_button_text.is_empty():
		row.add_child(_command(secondary_button_text, "secondary", false))
	if not close_button_text.is_empty():
		row.add_child(_command(close_button_text, "none", false))
	return panel


func _command(text: String, result: String, accent: bool) -> Button:
	var button := Win11Button.new()
	button.text = text
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, 32)
	if accent:
		button.kind = Win11Button.Kind.ACCENT
	button.pressed.connect(_finish.bind(result))
	return button


func _finish(result: String) -> void:
	if _overlay and is_instance_valid(_overlay):
		_overlay.queue_free()
	_overlay = null
	closed.emit(result)


func _on_overlay_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_finish("none")


func _host() -> Node:
	var node: Node = get_parent()
	while node and node.get_parent() and not (node.get_parent() is Viewport):
		node = node.get_parent()
	return node


func _dark() -> bool:
	var node := get_parent() as Control
	if node and node.is_inside_tree():
		return node.get_theme_color("font_color", "Label").r > 0.5
	return false
