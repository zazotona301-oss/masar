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
	await _view(Vector3(w.x, w.y + 16.0, w.z + 0.5), Vector3(w.x, w.y, w.z), "/tmp/x01_water_top.png")
	await _view(Vector3(w.x + 9.0, w.y + 4.0, w.z + 9.0), Vector3(w.x, w.y, w.z), "/tmp/x02_water_45.png")
	var child: Vector3 = main.child.global_position
	await _view(Vector3(child.x + 2.0, child.y + 2.4, child.z + 6.0), child + Vector3(0, 0.6, 0), "/tmp/x03_water_child.png")
	print("child=", child, " water=", w)
	get_tree().quit()

func _view(eye: Vector3, target: Vector3, path: String) -> void:
	cam.global_position = eye
	cam.look_at(target, Vector3.UP)
	cam.current = true
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("saved ", path)
