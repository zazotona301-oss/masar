extends Node3D

func _ready() -> void:
	var main = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.6).timeout
	print("[test] stations built: ", main.station_nodes.size(), " data: ", main.stations_data.size())
	print("[test] z: ", main.station_z)
	print("[test] bridge visible before: ", main.bridge.visible)
	for i in main.station_nodes.size():
		main.active = i
		main.station = main.stations_data[i]
		main._on_choice(1)
		await get_tree().create_timer(0.15).timeout
		if i == 5:
			print("[test] bridge visible after station 6: ", main.bridge.visible)
	print("[test] flags: ", main.solved_flags, " solved: ", main.solved)
	get_tree().quit()
