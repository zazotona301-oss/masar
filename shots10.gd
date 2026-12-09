extends Node3D
var main: Node3D

func _ready() -> void:
	main = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.8).timeout
	var w = main.world
	await _shot(w.road_point(-25.0), 0.0, "/tmp/w01_road_m4.png")
	await _shot(w.road_point(-25.0), deg_to_rad(-40.0), "/tmp/w02_road_m4_right.png")
	await _shot(w.road_point(-30.5), deg_to_rad(180.0), "/tmp/w03_m4_back.png")
	get_tree().quit()

func _shot(pos: Vector3, yaw: float, path: String) -> void:
	main.player.position = Vector3(pos.x, pos.y + 1.2, pos.z)
	main.player.yaw = yaw
	await get_tree().create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("saved ", path, " at ", main.player.global_position)
