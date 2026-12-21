extends Tree

## Left NavigationView tree. Draws the 3x16 selection indicator.

var indicator_color := Color("005a9e")


func _ready() -> void:
	hide_root = true
	hide_folding = true
	select_mode = Tree.SELECT_ROW
	scroll_horizontal_enabled = false
	item_selected.connect(queue_redraw)
	nothing_selected.connect(queue_redraw)


func _draw() -> void:
	var item := get_selected()
	if item == null:
		return
	var area := get_item_area_rect(item)
	if area.size.y <= 0.0:
		return
	var indicator := StyleBoxFlat.new()
	indicator.bg_color = indicator_color
	indicator.set_corner_radius_all(2)
	indicator.anti_aliasing = true
	var y := area.position.y + (area.size.y - 16.0) * 0.5
	# NavigationViewItemButtonMargin left is 4. Indicator is 3x16.
	indicator.draw(get_canvas_item(), Rect2(4.0, y, 3.0, 16.0))
