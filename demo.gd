extends Node3D

var main: Node3D
var t := 0.0
var phase := 0
var wait := 0.0
var start_idx := 0
var end_idx := 99

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--start="):
			start_idx = int(a.split("=")[1])
		elif a.begins_with("--end="):
			end_idx = int(a.split("=")[1])
	main = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout
	# warm start: pretend every station before start_idx is already solved
	var n: int = main.station_nodes.size()
	for i in min(start_idx, n):
		main.solved_flags[i] = true
		var nd: Dictionary = main.station_nodes[i]
		var cr: MeshInstance3D = nd["crystal"]
		if cr != null and cr.material_override != null:
			(cr.material_override as StandardMaterial3D).emission_energy_multiplier = 4.5
		if i + 1 < n:
			var nx: Dictionary = main.station_nodes[i + 1]
			(nx["ring"] as MeshInstance3D).visible = true
		var u: Dictionary = main.stations_data[i].get("unlock", {})
		if bool(u.get("bridge", false)):
			main._open_bridge()
	if start_idx >= n:
		get_tree().quit()
		return
	main.player.position = Vector3(0.0, main.world.height_at(0.0, float(main.station_z[start_idx]) + 4.0) + 1.1, float(main.station_z[start_idx]) + 4.0)
	main.hud.show_intro("مَسار")

func _process(dt: float) -> void:
	t += dt
	var p = main.player
	if phase == 0:
		if t > 1.2:
			p.input_dir = Vector2(0.0, -1.0)
			if main.busy:
				phase = 1
				wait = 0.0
				p.input_dir = Vector2.ZERO
	elif phase == 1:
		wait += dt
		if wait > 1.9:
			main._on_choice(1)
			phase = 2
			wait = 0.0
	elif phase == 2:
		wait += dt
		if wait > 1.5:
			main.hud.hide_panel()
			main.busy = false
			p.enabled = true
			main.active += 0
			var idx: int = main.active
			if idx >= end_idx or main.solved:
				phase = 3
				wait = 0.0
				p.input_dir = Vector2.ZERO
			else:
				phase = 0
				p.input_dir = Vector2(0.0, -1.0)
	elif phase == 3:
		wait += dt
		if wait > 1.0:
			get_tree().quit()
