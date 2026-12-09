extends Node3D

var main: Node3D


func _ready() -> void:
	main = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.5).timeout
	await _shot("/tmp/shot_01_start.png")

	var p = main.player
	# station 1: approach so the proximity loop opens it
	await _approach(0)
	await _shot("/tmp/shot_02_station1.png")
	await _solve(0)
	await _shot("/tmp/shot_03_unlock1.png")

	await _approach(1)
	await _shot("/tmp/shot_04_station2.png")
	await _solve(1)

	await _approach(2)
	await _shot("/tmp/shot_05_station3.png")
	await _solve(2)
	await _shot("/tmp/shot_06_bridge.png")
	print("[chain] solved=", main.solved, " flags=", main.solved_flags)

	p.enabled = true
	main.busy = false
	main.hud.hide_panel()
	p.position = Vector3(0.0, main.world.height_at(0.0, -6.0) + 1.1, -6.0)
	p.yaw = 0.0
	await get_tree().create_timer(1.0).timeout
	p.input_dir = Vector2(0.0, -1.0)
	await get_tree().create_timer(7.0).timeout
	p.input_dir = Vector2.ZERO
	print("[walk] end position ", p.position)
	await get_tree().create_timer(0.6).timeout
	await _shot("/tmp/shot_07_crossed.png")

	get_tree().quit()


func _approach(i: int) -> void:
	var z: float = float(main.STATION_Z[i])
	main.player.position = Vector3(0.0, main.world.height_at(0.0, z + 1.7) + 1.1, z + 1.7)
	await get_tree().create_timer(0.8).timeout


func _solve(i: int) -> void:
	print("[chain] opening ", i, " active=", main.active)
	main._on_choice(1)
	await get_tree().create_timer(1.2).timeout
	main.hud.hide_panel()
	main.busy = false
	main.player.enabled = true
	await get_tree().create_timer(0.3).timeout


func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(path)
	print("saved ", path)
