extends Node3D
var main: Node3D
var cam: Camera3D

func _ready() -> void:
	main = load("res://main.tscn").instantiate()
	add_child(main)
	cam = Camera3D.new(); cam.fov = 62.0; cam.near = 0.05; cam.far = 500.0
	add_child(cam); cam.current = true
	await get_tree().create_timer(1.6).timeout
	var pp: Vector3 = main.player.global_position
	await _view(pp + Vector3(0.6, 2.3, -3.2), pp + Vector3(0, 1.95, 0), "/tmp/r01_belt_two_front.png")
	await _view(pp + Vector3(2.6, 2.3, -1.6), pp + Vector3(0, 1.95, 0), "/tmp/r02_belt_two_side.png")
	main.player.position = main.travelers[0].global_position + Vector3(0.3, 1.1, 1.7)
	await get_tree().create_timer(0.5).timeout
	main._on_action()
	await get_tree().create_timer(0.7).timeout
	var pp2: Vector3 = main.player.global_position
	await _view(pp2 + Vector3(0.6, 2.3, -3.2), pp2 + Vector3(0, 1.95, 0), "/tmp/r03_belt_one_front.png")
	main.player.position = main.travelers[1].global_position + Vector3(0.3, 1.1, 1.7)
	await get_tree().create_timer(0.5).timeout
	main._on_action()
	await get_tree().create_timer(0.7).timeout
	var pp3: Vector3 = main.player.global_position
	await _view(pp3 + Vector3(0.6, 2.3, -3.2), pp3 + Vector3(0, 1.95, 0), "/tmp/r04_belt_none_front.png")
	print("[belt] skins=", main.skins, " belt=", main.belt_skins.size())
	get_tree().quit()

func _view(eye: Vector3, target: Vector3, path: String) -> void:
	cam.global_position = eye
	cam.look_at(target, Vector3.UP)
	cam.current = true
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("saved ", path)
