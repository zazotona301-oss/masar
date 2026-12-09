extends Node3D

func _ready() -> void:
	var main: Node3D = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.5).timeout

	var man: Node3D = main.lost_man
	main.player.position = man.global_position + Vector3(0.5, 1.1, 2.1)
	await get_tree().create_timer(0.4).timeout
	main._on_action()
	await get_tree().create_timer(1.4).timeout
	print("[1] done=", main.done["m1"], " strength=", main.strength)

	main.player.position = main.sack.global_position + Vector3(0.3, 1.1, 1.7)
	await get_tree().create_timer(0.4).timeout
	main._on_action()
	await get_tree().create_timer(0.6).timeout
	main.player.position = main.gate_door.global_position + Vector3(0.2, 1.1, 3.2)
	await get_tree().create_timer(2.0).timeout
	print("[2] done=", main.done["m2"], " strength=", main.strength)

	main.player.position = main.real_slab.global_position + Vector3(0.1, 1.1, 1.6)
	await get_tree().create_timer(0.9).timeout
	main.player.position = main.real_slab.global_position + Vector3(0.0, 1.1, -3.0)
	await get_tree().create_timer(0.9).timeout
	print("[3] done=", main.done["m3"], " strength=", main.strength)

	for i in 3:
		var idx: int = main._nearest_traveler(8.0)
		if idx >= 0:
			main.player.position = main.travelers[idx].global_position + Vector3(0.3, 1.1, 1.6)
			await get_tree().create_timer(0.4).timeout
			main._on_action()
			await get_tree().create_timer(0.5).timeout
	print("[4] done=", main.done["m4"], " strength=", main.strength, " skins=", main.skins)

	main.player.position = main.woman.global_position + Vector3(0.3, 1.1, 1.7)
	await get_tree().create_timer(0.5).timeout
	main._on_action()
	await get_tree().create_timer(2.5).timeout
	print("[5] rescued=", main.rescued, " done=", main.done["m5"], " strength=", main.strength)

	main.player.position = main.tree.global_position + Vector3(0.0, 1.1, 2.0)
	await get_tree().create_timer(1.6).timeout
	print("[goal] ended=", main.ended, " strength=", main.strength, " missed=", main.missed)
	get_tree().quit()
