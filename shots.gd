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
	await _view(Vector3(0, 24, 24), Vector3(0, 0, -16), "/tmp/s01_overview.png")

	# ---- mission 1 ----
	var man: Node3D = main.lost_man
	await _view(man.global_position + Vector3(3.4, 2.8, 6.5), man.global_position + Vector3(0, 1.0, 0), "/tmp/s02_m1_wide.png")
	await _view(man.global_position + Vector3(1.5, 1.9, 3.4), man.global_position + Vector3(0, 1.0, 0), "/tmp/s03_m1_near.png")
	main.player.position = man.global_position + Vector3(0.5, 1.1, 2.1)
	await get_tree().create_timer(0.3).timeout
	main._on_action()
	await get_tree().create_timer(0.7).timeout
	await _view(man.global_position + Vector3(1.6, 1.9, 3.6), man.global_position + Vector3(0, 1.2, 0), "/tmp/s04_m1_raise.png")
	await get_tree().create_timer(1.2).timeout
	await _view(man.global_position + Vector3(2.6, 2.4, 5.0), man.global_position + Vector3(0, 1.0, 0), "/tmp/s05_m1_done.png")
	print("[m1] done=", main.done["m1"], " strength=", main.strength, " lit=", main.lost_man.lit)

	# ---- mission 2 ----
	var sack: Node3D = main.sack
	await _view(sack.global_position + Vector3(3.0, 2.6, 5.5), sack.global_position + Vector3(0, 0.9, 0), "/tmp/s06_m2_wide.png")
	main.player.position = sack.global_position + Vector3(0.3, 1.1, 1.7)
	await get_tree().create_timer(0.3).timeout
	main._on_action()
	await get_tree().create_timer(0.6).timeout
	await _view(main.player.global_position + Vector3(2.4, 2.2, 3.4), main.player.global_position + Vector3(0, 1.1, 0), "/tmp/s07_m2_carry.png")
	print("[m2] carrying=", main.carrying, " speed_mul=", main.player.speed_mul)
	main.player.position = main.gate_door.global_position + Vector3(0.2, 1.1, 3.2)
	await get_tree().create_timer(1.4).timeout
	await _view(main.gate_door.global_position + Vector3(3.4, 2.8, 6.5), main.gate_door.global_position + Vector3(0, 1.4, 0), "/tmp/s08_m2_deliver.png")
	print("[m2] done=", main.done["m2"], " gate=", main.gate_open, " strength=", main.strength)

	# ---- mission 3 ----
	await _view(main.wall.global_position + Vector3(0, 3.0, 10.5), main.wall.global_position + Vector3(0, 1.6, 0), "/tmp/s09_m3_far.png")
	await _view(main.fake_slab.global_position + Vector3(0.4, 1.8, 4.2), main.fake_slab.global_position + Vector3(0, 1.5, 0), "/tmp/s10_m3_fakedoor.png")
	main.player.position = main.real_slab.global_position + Vector3(0.1, 1.1, 1.6)
	await get_tree().create_timer(0.8).timeout
	await _view(main.real_slab.global_position + Vector3(1.8, 2.0, 3.2), main.real_slab.global_position + Vector3(0, 1.5, 0), "/tmp/s11_m3_touch.png")
	main.player.position = main.real_slab.global_position + Vector3(0, 1.1, -3.0)
	await get_tree().create_timer(0.9).timeout
	await _view(main.real_slab.global_position + Vector3(0.5, 2.6, 6.0), main.real_slab.global_position + Vector3(0, 1.4, 0), "/tmp/s12_m3_past.png")
	print("[m3] done=", main.done["m3"], " strength=", main.strength)

	# ---- mission 4 ----
	await _view(main.well.global_position + Vector3(0.5, 3.4, 8.0), main.well.global_position + Vector3(0, 0.6, 0), "/tmp/s13_m4_wide.png")
	var t0: Node3D = main.travelers[0]
	main.player.position = t0.global_position + Vector3(0.3, 1.1, 1.6)
	await get_tree().create_timer(0.4).timeout
	main._on_action()
	await get_tree().create_timer(0.6).timeout
	await _view(t0.global_position + Vector3(2.0, 1.9, 3.4), t0.global_position + Vector3(0, 0.8, 0), "/tmp/s14_m4_one.png")
	main.player.position = main.travelers[2].global_position + Vector3(0.3, 1.1, 1.6)
	await get_tree().create_timer(0.5).timeout
	main._on_action()
	await get_tree().create_timer(0.6).timeout
	await _view(main.well.global_position + Vector3(0.5, 3.0, 7.0), main.well.global_position + Vector3(0, 0.6, 0), "/tmp/s15_m4_two.png")
	print("[m4] done=", main.done["m4"], " skins=", main.skins, " watered=", main.watered, " strength=", main.strength)

	# ---- mission 5 ----
	var mid: Vector3 = (main.woman.global_position + main.child.global_position) * 0.5
	await _view(mid + Vector3(0, 4.6, 9.5), mid + Vector3(0, 0.6, 0), "/tmp/s16_m5_wide.png")
	main.player.position = main.woman.global_position + Vector3(0.3, 1.1, 1.7)
	await get_tree().create_timer(0.5).timeout
	main._on_action()
	await get_tree().create_timer(1.2).timeout
	await _view(main.woman.global_position + Vector3(2.2, 2.0, 4.2), main.woman.global_position + Vector3(0, 1.0, 0), "/tmp/s17_m5_rescued.png")
	print("[m5] rescued=", main.rescued, " done=", main.done["m5"], " strength=", main.strength)

	# ---- the goal ----
	main.player.position = main.tree.global_position + Vector3(0, 1.1, 1.5)
	await get_tree().create_timer(1.6).timeout
	await _view(main.tree.global_position + Vector3(0, 3.6, 9.5), main.tree.global_position + Vector3(0, 2.4, 0), "/tmp/s18_goal.png")
	print("[goal] ended=", main.ended, " strength=", main.strength, " missed=", main.missed)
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
