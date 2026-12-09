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
	var child: Vector3 = main.child.global_position
	print("water=", w, " child=", child)
	await _view(Vector3(w.x - 6.5, w.y + 2.2, w.z + 8.0), Vector3(w.x, w.y + 0.3, w.z), "/tmp/y01_water_approach.png")
	await _view(Vector3(w.x + 2.0, w.y + 2.6, w.z + 7.0), Vector3(w.x, w.y + 0.2, w.z - 1.0), "/tmp/y02_water_34.png")
	await _view(Vector3(child.x + 1.6, child.y + 2.0, child.z + 5.5), child + Vector3(0, 0.4, 0), "/tmp/y03_child.png")
	get_tree().quit()

func _view(eye: Vector3, target: Vector3, path: String) -> void:
	cam.global_position = eye
	cam.look_at(target, Vector3.UP)
	cam.current = true
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("saved ", path)
