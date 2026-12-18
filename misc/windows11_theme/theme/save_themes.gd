extends SceneTree

## Regenerates the committed Theme resources from Windows11Theme.build().


func _init() -> void:
	var light := Windows11Theme.build(false)
	var dark := Windows11Theme.build(true)
	var err_l := ResourceSaver.save(light, "res://theme/windows11_light.tres")
	var err_d := ResourceSaver.save(dark, "res://theme/windows11_dark.tres")
	if err_l != OK or err_d != OK:
		push_error("Failed to save themes: light=%s dark=%s" % [err_l, err_d])
		quit(1)
		return
	print("Saved windows11_light.tres and windows11_dark.tres")
	quit()
