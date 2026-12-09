extends Node3D
var main: Node3D
var cam: Camera3D

func _ready() -> void:
	main = load("res://main.tscn").instantiate()
	add_child(main)
	cam = Camera3D.new(); cam.fov = 62.0; cam.near = 0.05; cam.far = 500.0
	add_child(cam); cam.current = true
	await get_tree().create_timer(1.8).timeout
	var w = main.world
	var p3: Vector3 = w.road_point(-38.0)
	await _view(p3 + Vector3(6.0, 9.0, 12.0), p3 + Vector3(0.0, 1.5, -2.0), "/tmp/n06_pass_fogged.png")
	main.done["m1"] = true
	await get_tree().create_timer(2.4).timeout
	await _view(p3 + Vector3(6.0, 9.0, 12.0), p3 + Vector3(0.0, 1.5, -2.0), "/tmp/n07_pass_clear.png")
	var p4: Vector3 = w.road_point(-34.0)
	await _view(p4 + Vector3(-1.0, 2.4, 6.0), p4 + Vector3(0.0, 2.0, -8.0), "/tmp/n08_pass_eye.png")
	get_tree().quit()

func _view(eye: Vector3, target: Vector3, path: String) -> void:
	cam.global_position = eye
	cam.look_at(target, Vector3.UP)
	cam.current = true
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("saved ", path)
