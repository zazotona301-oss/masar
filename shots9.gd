extends Node3D
var main: Node3D
var cam: Camera3D

func _ready() -> void:
	main = load("res://main.tscn").instantiate()
	add_child(main)
	cam = Camera3D.new(); cam.fov = 62.0; cam.near = 0.05; cam.far = 500.0
	add_child(cam); cam.current = true
	await get_tree().create_timer(1.6).timeout
	var w = main.world
	var well: Vector3 = main.well.global_position
	var mid: Vector3 = Vector3.ZERO
	for t in main.travelers:
		mid += t.global_position
	mid /= float(main.travelers.size())
	print("mid=", mid, " well=", well)
	var r22: Vector3 = w.road_point(-21.0)
	await _view(r22 + Vector3(0.0, 2.6, 0.0), Vector3(mid.x, mid.y + 0.9, mid.z), "/tmp/z01_m4_road.png")
	await _view(mid + Vector3(-1.0, 3.4, 8.0), mid + Vector3(0.0, 0.7, 0.0), "/tmp/z02_m4_well.png")
	var p1: Vector3 = w.road_point(-35.0)
	await _view(p1 + Vector3(0.0, 2.6, 0.0), w.road_point(-44.0) + Vector3(0.0, 1.8, 0.0), "/tmp/z03_pass_road.png")
	var p2: Vector3 = w.road_point(-42.0)
	await _view(p2 + Vector3(-2.5, 3.4, 3.0), w.road_point(-45.0) + Vector3(0.0, 2.2, 0.0), "/tmp/z04_pass_inside.png")
	get_tree().quit()

func _view(eye: Vector3, target: Vector3, path: String) -> void:
	cam.global_position = eye
	cam.look_at(target, Vector3.UP)
	cam.current = true
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("saved ", path)
