extends Node3D

var main: Node3D
var cam: Camera3D


func _ready() -> void:
	main = load("res://main.tscn").instantiate()
	add_child(main)
	cam = Camera3D.new()
	cam.fov = 62.0
	cam.near = 0.05
	cam.far = 500.0
	add_child(cam)
	cam.current = true
	await get_tree().create_timer(1.6).timeout

	var sack: Node3D = main.sack
	await _view(sack.global_position + Vector3(1.0, 1.0, 1.8), sack.global_position + Vector3(0, 0.5, 0), "/tmp/q01_sack_ground.png")
	main.player.position = sack.global_position + Vector3(0.3, 1.1, 1.7)
	await get_tree().create_timer(0.3).timeout
	main._on_action()
	await get_tree().create_timer(0.8).timeout
	var pp: Vector3 = main.player.global_position
	await _view(pp + Vector3(0.0, 3.0, 3.6), pp + Vector3(0, 1.95, 0), "/tmp/q02_sack_back.png")
	await _view(pp + Vector3(2.6, 2.6, 2.4), pp + Vector3(0, 1.85, 0), "/tmp/q03_sack_side.png")

	# belt: two full skins
	await _view(pp + Vector3(0.9, 2.2, -3.4), pp + Vector3(0, 1.62, 0), "/tmp/q04_belt_two.png")
	main.player.position = main.travelers[0].global_position + Vector3(0.3, 1.1, 1.7)
	await get_tree().create_timer(0.5).timeout
	main._on_action()
	await get_tree().create_timer(0.7).timeout
	var pp2: Vector3 = main.player.global_position
	await _view(pp2 + Vector3(0.9, 2.2, -3.4), pp2 + Vector3(0, 1.62, 0), "/tmp/q05_belt_one.png")
	await _view(main.travelers[0].global_position + Vector3(1.4, 1.7, 2.4), main.travelers[0].global_position + Vector3(0, 1.5, 0), "/tmp/q06_traveler_holds.png")
	main.player.position = main.travelers[1].global_position + Vector3(0.3, 1.1, 1.7)
	await get_tree().create_timer(0.5).timeout
	main._on_action()
	await get_tree().create_timer(0.7).timeout
	var pp3: Vector3 = main.player.global_position
	await _view(pp3 + Vector3(0.9, 2.2, -3.4), pp3 + Vector3(0, 1.62, 0), "/tmp/q07_belt_none.png")
	print("[belt] skins=", main.skins, " belt=", main.belt_skins.size(), " watered=", main.watered)

	var wm: Node3D = main.water.get_meta("mesh")
	var w: Vector3 = wm.global_position
	await _view(w + Vector3(-1.5, 3.4, 10.5), w, "/tmp/q08_water_wide.png")
	await _view(w + Vector3(1.0, 0.9, 6.0), w + Vector3(0, 0, -1.0), "/tmp/q09_water_low.png")
	get_tree().quit()


func _view(eye: Vector3, target: Vector3, path: String) -> void:
	cam.global_position = eye
	cam.look_at(target, Vector3.UP)
	cam.current = true
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(path)
	print("saved ", path)
