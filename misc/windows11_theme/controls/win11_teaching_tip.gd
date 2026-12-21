@tool
class_name Win11TeachingTip
extends VBoxContainer

## WinUI TeachingTip. Min width 320, max width 336, content margin 12.

@export var button_text: String = "Show TeachingTip"
@export var title: String = "This is the title"
@export var subtitle: String = "And this is the subtitle"
@export var targeted: bool = true
@export var action_button_text: String = ""
@export var close_button_text: String = ""

var _button: Button
var _tip: PanelContainer


func _ready() -> void:
	size_flags_horizontal = SIZE_SHRINK_BEGIN
	_button = Win11Button.new()
	_button.text = button_text
	_button.pressed.connect(open_tip)
	add_child(_button)


func _exit_tree() -> void:
	close_tip()


func open_tip() -> void:
	close_tip()
	var host := _host()
	if host == null:
		return
	_tip = PanelContainer.new()
	_tip.custom_minimum_size = Vector2(320, 40)
	_tip.mouse_filter = Control.MOUSE_FILTER_STOP
	var dark := get_theme_color("font_color", "Label").r > 0.5
	var style := StyleBoxFlat.new()
	style.bg_color = Color("2c2c2c") if dark else Color("f9f9f9")
	style.border_color = Color(0.45, 0.45, 0.45, 0.45)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 12
	style.content_margin_top = 12
	style.content_margin_right = 12
	style.content_margin_bottom = 12
	style.shadow_color = Color(0, 0, 0, 0.22)
	style.shadow_size = 12
	style.shadow_offset = Vector2(0, 8)
	_tip.add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	_tip.add_child(column)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	column.add_child(header)
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = SIZE_EXPAND_FILL
	titles.add_theme_constant_override("separation", 2)
	header.add_child(titles)
	var heading := Label.new()
	heading.text = title
	heading.theme_type_variation = "BodyStrongLabel"
	titles.add_child(heading)
	var sub := Label.new()
	sub.text = subtitle
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.custom_minimum_size = Vector2(248, 0)
	titles.add_child(sub)
	if close_button_text.is_empty():
		var dismiss := Button.new()
		dismiss.text = "X"
		dismiss.theme_type_variation = "SubtleButton"
		dismiss.custom_minimum_size = Vector2(32, 32)
		dismiss.pressed.connect(close_tip)
		header.add_child(dismiss)
	if not action_button_text.is_empty() or not close_button_text.is_empty():
		var actions := HBoxContainer.new()
		actions.add_theme_constant_override("separation", 8)
		actions.alignment = BoxContainer.ALIGNMENT_END
		column.add_child(actions)
		if not action_button_text.is_empty():
			var action := Win11Button.new()
			action.text = action_button_text
			action.kind = Win11Button.Kind.ACCENT
			action.pressed.connect(close_tip)
			actions.add_child(action)
		if not close_button_text.is_empty():
			var close := Win11Button.new()
			close.text = close_button_text
			close.pressed.connect(close_tip)
			actions.add_child(close)
	host.add_child(_tip)
	_place_tip()


func close_tip() -> void:
	if _tip and is_instance_valid(_tip):
		_tip.queue_free()
	_tip = null


func _place_tip() -> void:
	if _tip == null or not is_instance_valid(_tip):
		return
	var rect := _button.get_global_rect()
	var size := _tip.get_combined_minimum_size()
	size.x = clampf(size.x, 320.0, 336.0)
	size.y = clampf(size.y, 40.0, 520.0)
	_tip.size = size
	var host := _tip.get_parent() as Control
	var origin := rect.position + Vector2(0, -size.y - 8)
	if targeted and origin.y < 8.0:
		origin = rect.position + Vector2(0, rect.size.y + 8)
	if not targeted:
		var view := get_viewport_rect().size
		origin = Vector2((view.x - size.x) * 0.5, view.y - size.y - 20)
	if host:
		origin -= host.global_position
	_tip.position = origin


func _host() -> Node:
	var node: Node = self
	while node.get_parent() and not (node.get_parent() is Viewport):
		node = node.get_parent()
	return node
