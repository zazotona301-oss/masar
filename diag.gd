extends Node3D
func _ready() -> void:
	var main: Node3D = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.2).timeout
	var w: Vector3 = (main.water.get_meta("mesh") as Node3D).global_position
	var wx: float = w.x
	var wz: float = -36.0
	print("water_surface_y=", w.y)
	for dz in [-6.0, -4.0, -2.0, 0.0, 2.0, 4.0, 6.0]:
		var row := ""
		for dx in [-4.0, -2.0, 0.0, 2.0, 4.0]:
			row += str(snappedf(main.world.height_at(wx + dx, wz + dz), 0.01)) + "  "
		print("dz=", dz, " : ", row)
	print("child_y=", main.child.global_position.y)
	get_tree().quit()
