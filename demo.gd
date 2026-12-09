extends Node3D

var main: Node3D
var t := 0.0
var phase := 0
var wait := 0.0


func _ready() -> void:
	main = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout
	var p = main.player
	var man: Node3D = main.lost_man
	var from: Vector3 = man.global_position + Vector3(1.5, 0.0, 4.4)
	p.position = Vector3(from.x, main.world.height_at(from.x, from.z) + 1.1, from.z)
	var d: Vector3 = man.global_position - p.position
	p.yaw = atan2(-d.x, -d.z)
	p.pitch = 0.12


func _process(dt: float) -> void:
	t += dt
	var p = main.player
	var man: Node3D = main.lost_man
	var dist: float = p.global_position.distance_to(man.global_position)
	if phase == 0:
		var d: Vector3 = man.global_position - p.global_position
		p.yaw = atan2(-d.x, -d.z)
		if dist > 2.35:
			p.input_dir = Vector2(0.0, -1.0)
		else:
			p.input_dir = Vector2.ZERO
			phase = 1
			wait = 0.0
		if t > 4.0:
			p.input_dir = Vector2.ZERO
			phase = 1
			wait = 0.0
	elif phase == 1:
		wait += dt
		if wait > 0.7:
			main._on_action()
			phase = 2
			wait = 0.0
	elif phase == 2:
		wait += dt
		if wait > 3.4:
			phase = 3
			wait = 0.0
	elif phase == 3:
		var target: Vector3 = main.world.road_point(13.0, 1.0)
		var flat := Vector3(target.x - p.global_position.x, 0.0, target.z - p.global_position.z)
		var want := atan2(-flat.x, -flat.z)
		p.yaw = lerp_angle(p.yaw, want, clampf(2.4 * dt, 0.0, 1.0))
		p.input_dir = Vector2(0.0, -1.0)
		wait += dt
		if wait > 3.2:
			p.input_dir = Vector2.ZERO
			phase = 4
	if t > 10.5:
		get_tree().quit()
