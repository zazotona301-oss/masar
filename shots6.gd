extends Node3D
var main: Node3D
var cam: Camera3D

func _ready() -> void:
	main = load("res://main.tscn").instantiate()
	add_child(main)
	cam = Camera3D.new(); cam.fov = 62.0; cam.near = 0.05; cam.far = 500.0
	add_child(cam); cam.current = true
	await get_tree().create_timer(1.6).timeout
	var w: Vector3 = (main.water.get_meta("mesh") as Node3D).global_position
	print("water at ", w)
	await _view(Vector3(w.x + 1.0, w.y + 3.0, w.z + 9.5), Vector3(w.x, w.y, w.z + 1.0), "/tmp/v01_water_wide.png")
	await _view(Vector3(w.x + 5.5, w.y + 1.6, w.z + 5.0), Vector3(w.x, w.y - 0.1, w.z - 1.0), "/tmp/v02_water_low.png")
	await _view(Vector3(w.x - 7.0, w.y + 2.0, w.z + 1.0), Vector3(w.x, w.y, w.z), "/tmp/v03_water_road.png")
	get_tree().quit()

func _view(eye: Vector3, target: Vector3, path: String) -> void:
	cam.global_position = eye
	cam.look_at(target, Vector3.UP)
	cam.current = true
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("saved ", path)
