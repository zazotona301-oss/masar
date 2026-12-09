extends Node3D

# A simple procedural person. Bodies are built from primitives so the build has
# no external dependencies.

var world: Node3D = null
var ground_lock := false
var speed := 1.9
var pose := "stand"
var skin_col := Color(0.78, 0.60, 0.46)
var cloth_col := Color(0.52, 0.44, 0.34)
var dark_col := Color(0.38, 0.32, 0.25)
var mats: Array = []
var bases: Array = []
var lit := 1.0
var target := Vector3.ZERO
var has_target := false
var follow: Node3D = null
var follow_dist := 3.0
var lamp: Node3D = null
var walking := false
var t := 0.0
var walk_t := 0.0
var avatar: Node3D
var leg_l: Node3D
var leg_r: Node3D
var arm_l: Node3D
var arm_r: Node3D
var holding: Node3D = null


func _m(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.95
	mats.append(m)
	bases.append(c)
	return m


func _limb(size: Vector3, at: Vector3, col: Color) -> Node3D:
	var p := Node3D.new()
	p.position = at
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = size.x * 0.5
	cm.height = size.y
	cm.radial_segments = 8
	cm.rings = 3
	mi.mesh = cm
	mi.position = Vector3(0, -size.y * 0.45, 0)
	mi.material_override = _m(col)
	p.add_child(mi)
	avatar.add_child(p)
	return p


func setup(opts: Dictionary) -> void:
	pose = str(opts.get("pose", "stand"))
	skin_col = opts.get("skin", skin_col)
	cloth_col = opts.get("cloth", cloth_col)
	dark_col = opts.get("dark", dark_col)
	speed = float(opts.get("speed", speed))
	world = opts.get("world", null)

	avatar = Node3D.new()
	add_child(avatar)

	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.26
	cap.height = 0.90
	cap.radial_segments = 8
	cap.rings = 3
	body.mesh = cap
	body.position = Vector3(0, 1.00, 0)
	body.material_override = _m(cloth_col)
	avatar.add_child(body)

	var skirt := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.25
	cone.bottom_radius = 0.40
	cone.height = 0.66
	cone.radial_segments = 8
	cone.rings = 1
	skirt.mesh = cone
	skirt.position = Vector3(0, 0.60, 0)
	skirt.material_override = _m(dark_col)
	avatar.add_child(skirt)

	var head := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.21
	sph.height = 0.44
	sph.radial_segments = 10
	sph.rings = 6
	head.mesh = sph
	head.position = Vector3(0, 1.58, 0)
	head.material_override = _m(skin_col)
	avatar.add_child(head)

	var hair := MeshInstance3D.new()
	var hs := SphereMesh.new()
	hs.radius = 0.215
	hs.height = 0.28
	hs.radial_segments = 10
	hs.rings = 5
	hair.mesh = hs
	hair.position = Vector3(0, 1.66, -0.02)
	hair.material_override = _m(opts.get("hair", Color(0.18, 0.15, 0.13)))
	avatar.add_child(hair)

	arm_l = _limb(Vector3(0.15, 0.52, 0.15), Vector3(-0.30, 1.32, 0), cloth_col)
	arm_r = _limb(Vector3(0.15, 0.52, 0.15), Vector3(0.30, 1.32, 0), cloth_col)
	leg_l = _limb(Vector3(0.18, 0.58, 0.18), Vector3(-0.13, 0.60, 0), dark_col.darkened(0.12))
	leg_r = _limb(Vector3(0.18, 0.58, 0.18), Vector3(0.13, 0.60, 0), dark_col.darkened(0.12))

	if pose == "sit":
		avatar.position.y = -0.46
		leg_l.rotation.x = -1.45
		leg_r.rotation.x = -1.35
		arm_l.rotation.x = 0.35
		arm_r.rotation.x = 0.35
	elif pose == "lie":
		avatar.rotation.z = -1.35
		avatar.position.y = 0.28

	if bool(opts.get("lamp", false)):
		lamp = Node3D.new()
		var g := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radial_segments = 8
		sm.rings = 4
		sm.radius = 0.09
		sm.height = 0.18
		g.mesh = sm
		var gm := StandardMaterial3D.new()
		gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		gm.albedo_color = Color(1.0, 0.82, 0.48)
		gm.emission_enabled = true
		gm.emission = Color(1.0, 0.80, 0.45)
		gm.emission_energy_multiplier = 3.0
		g.material_override = gm
		lamp.add_child(g)
		var lt := OmniLight3D.new()
		lt.light_color = Color(1.0, 0.80, 0.50)
		lt.light_energy = 1.8
		lt.omni_range = 7.0
		lt.shadow_enabled = false
		lamp.add_child(lt)
		lamp.position = Vector3(0.34, 1.05, -0.22)
		lamp.visible = false
		avatar.add_child(lamp)
		set_lamp(false)


func set_lamp(on: bool) -> void:
	if lamp != null:
		lamp.visible = on


func set_lit(k: float) -> void:
	lit = clampf(k, 0.0, 1.0)
	var f := lerpf(0.10, 1.0, lit)
	for i in mats.size():
		var m: StandardMaterial3D = mats[i]
		var b: Color = bases[i]
		m.albedo_color = Color(b.r * f, b.g * f, b.b * f)


func hold(node: Node3D) -> void:
	if holding != null and is_instance_valid(holding):
		holding.queue_free()
	holding = node
	arm_l.add_child(node)
	node.position = Vector3(0, -0.62, -0.12)


func walk_to(p: Vector3) -> void:
	target = p
	has_target = true


func stop() -> void:
	has_target = false
	walking = false


func _process(dt: float) -> void:
	t += dt
	var goal := target
	var go := has_target
	if follow != null and is_instance_valid(follow):
		var d := global_position.distance_to(follow.global_position)
		if d > follow_dist:
			goal = follow.global_position
			go = true
		else:
			go = false
	if go:
		var flat := Vector3(goal.x - global_position.x, 0.0, goal.z - global_position.z)
		if flat.length() > 0.35:
			var dir := flat.normalized()
			global_position += dir * speed * dt
			var want_yaw := atan2(dir.x, dir.z) + PI
			rotation.y = lerp_angle(rotation.y, want_yaw, clampf(6.0 * dt, 0.0, 1.0))
			walking = true
		else:
			walking = false
			if has_target and follow == null:
				has_target = false
	else:
		walking = false
	if world != null and not ground_lock:
		var y: float = world.height_at(global_position.x, global_position.z)
		global_position.y = y

	if pose == "stand":
		if walking:
			walk_t += dt * 6.0
			var s := sin(walk_t) * 0.55
			leg_l.rotation.x = s
			leg_r.rotation.x = -s
			arm_l.rotation.x = -s * 0.7
			arm_r.rotation.x = s * 0.7
			avatar.position.y = absf(s) * 0.03
		else:
			var br := sin(t * 1.4) * 0.03
			leg_l.rotation.x = lerpf(leg_l.rotation.x, 0.0, 0.1)
			leg_r.rotation.x = lerpf(leg_r.rotation.x, 0.0, 0.1)
			arm_l.rotation.x = lerpf(arm_l.rotation.x, br, 0.1)
			arm_r.rotation.x = lerpf(arm_r.rotation.x, -br, 0.1)
			avatar.position.y = lerpf(avatar.position.y, 0.0, 0.1)
	elif pose == "sit":
		arm_l.rotation.x = 0.35 + sin(t * 1.2) * 0.05
		arm_r.rotation.x = 0.35 - sin(t * 1.2) * 0.05
