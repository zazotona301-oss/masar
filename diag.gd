extends Node3D
func _ready() -> void:
	var main: Node3D = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.2).timeout
	print("--- children z -34..-46 ---")
	var counts := {}
	for n in main.get_children():
		if n is Node3D:
			var p: Vector3 = (n as Node3D).global_position
			if p.z < -33.0 and p.z > -47.0:
				var mi := n as MeshInstance3D
				var sz := ""
				if mi != null and mi.mesh is BoxMesh:
					sz = " box=" + str((mi.mesh as BoxMesh).size)
				elif mi != null and mi.mesh is SphereMesh:
					sz = " sph=" + str((mi.mesh as SphereMesh).radius)
				print(n.name, " pos=", p, sz, " scale=", (n as Node3D).scale)
	get_tree().quit()
