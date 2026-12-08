extends Node3D

var main: Node3D


func _ready() -> void:
	main = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.5).timeout
	await _shot("/tmp/shot_01_start.png")

	var p = main.player
	p.position = Vector3(0.0, main.world.height_at(0.0, 5.0) + 1.1, 5.0)
	await get_tree().create_timer(1.2).timeout
	await _shot("/tmp/shot_02_station.png")

	main._on_choice(1)
	await get_tree().create_timer(2.0).timeout
	await _shot("/tmp/shot_03_unlock.png")

	p.enabled = true
	main.hud.hide_panel()
	p.position = Vector3(0.0, main.world.height_at(0.0, -3.0) + 1.1, -3.0)
	p.yaw = 0.0
	await get_tree().create_timer(1.2).timeout
	await _shot("/tmp/shot_04_bridge.png")

	p.input_dir = Vector2(0.0, -1.0)
	await get_tree().create_timer(4.5).timeout
	p.input_dir = Vector2.ZERO
	print("[walk] end position ", p.position)
	await get_tree().create_timer(0.6).timeout
	await _shot("/tmp/shot_05_crossed.png")

	get_tree().quit()


func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(path)
	print("saved ", path)
