extends Node3D

func _ready() -> void:
	var win := get_window()
	win.content_scale_size = Vector2(win.size.x / 5.0, win.size.y / 5.0)
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
