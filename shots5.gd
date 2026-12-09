extends Node3D
var cam: Camera3D

func _ready() -> void:
	var sky := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.55, 0.62, 0.72)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.8, 0.82, 0.85)
	e.ambient_light_energy = 1.2
	sky.environment = e
	add_child(sky)
	var l := DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-55, 35, 0)
	l.light_energy = 1.3
	add_child(l)
	var skin: Node3D = load("res://scripts/props.gd").waterskin()
	skin.position = Vector3(0, 1.0, 0)
	skin.scale = Vector3(1.6, 1.6, 1.6)
	add_child(skin)
	cam = Camera3D.new(); cam.fov = 45.0; cam.near = 0.05; cam.far = 100.0
	add_child(cam); cam.current = true
	await _view(Vector3(0.0, 1.15, 3.6), Vector3(0, 1.05, 0), "/tmp/u01_skin_front.png")
	await _view(Vector3(2.9, 1.35, 2.2), Vector3(0, 1.05, 0), "/tmp/u02_skin_34.png")
	await _view(Vector3(0.0, 1.15, -3.6), Vector3(0, 1.05, 0), "/tmp/u03_skin_back.png")
	get_tree().quit()

func _view(eye: Vector3, target: Vector3, path: String) -> void:
	cam.global_position = eye
	cam.look_at(target, Vector3.UP)
	cam.current = true
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("saved ", path)
