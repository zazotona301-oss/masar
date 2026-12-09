extends CharacterBody3D

var speed := 4.6
var gravity := 22.0
var yaw := 0.0
var pitch := 0.26
var input_dir := Vector2.ZERO
var look_pending := Vector2.ZERO
var enabled := true
var cam: Camera3D
var use_touch := false
var walk_t := 0.0
var idle_t := 0.0

const HEAD_H := 1.62
const MODEL_SCALE := 1.0
const MODEL_YAW := 3.14159265
const CAM_DIST := 5.4
const CAM_HEIGHT := 2.10

var pivot: Node3D
var avatar: Node3D
var leg_l: Node3D
var leg_r: Node3D
var arm_l: Node3D
var arm_r: Node3D
var body_mesh: MeshInstance3D
var anim: AnimationPlayer = null
var walk_anim := ""
var idle_anim := ""
var speed_mul := 1.0
var can_run := false
var running := false
var carrying := false
var lantern: Node3D
var lantern_light: OmniLight3D
var lantern_glass: MeshInstance3D
var light_raise := 0.0
var light_target := 0.0
var light_energy := 1.15
var light_range := 7.5
var carry_anchor: Node3D


func _ready() -> void:
	use_touch = DisplayServer.is_touchscreen_available()
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.34
	cap.height = 1.65
	col.shape = cap
	col.position = Vector3(0.0, 0.83, 0.0)
	add_child(col)
	_build_avatar()
	_build_lantern()
	pivot = Node3D.new()
	pivot.position = Vector3(0.0, CAM_HEIGHT, 0.0)
	add_child(pivot)
	cam = Camera3D.new()
	cam.position = Vector3(0.62, 0.0, CAM_DIST)
	cam.fov = 66.0
	cam.near = 0.05
	cam.far = 400.0
	cam.current = true
	pivot.add_child(cam)
	up_direction = Vector3.UP
	floor_snap_length = 0.5


func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 1.0
	m.metallic = 0.0
	return m


func _limb(parent: Node3D, size: Vector3, offset: Vector3, color: Color, at: Vector3) -> Node3D:
	var p := Node3D.new()
	p.position = at
	parent.add_child(p)
	var mi := MeshInstance3D.new()
	var bm := CapsuleMesh.new()
	bm.radius = size.x * 0.5
	bm.height = size.y
	bm.radial_segments = 10
	bm.rings = 4
	mi.mesh = bm
	mi.material_override = _mat(color)
	mi.position = offset
	p.add_child(mi)
	return p


func _build_avatar() -> void:
	avatar = Node3D.new()
	avatar.name = "Avatar"
	add_child(avatar)
	var path := "res://assets/models/remy.fbx"
	if ResourceLoader.exists(path):
		var ps = load(path)
		if ps != null:
			var inst: Node3D = ps.instantiate()
			inst.scale = Vector3(MODEL_SCALE, MODEL_SCALE, MODEL_SCALE)
			inst.rotation.y = MODEL_YAW
			avatar.add_child(inst)
			anim = inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
			if anim != null:
				var best := ""
				var lst := anim.get_animation_list()
				for a in lst:
					if String(a).to_lower().contains("walk"):
						best = a
						break
				if best == "":
					for a in lst:
						if String(a).to_lower().contains("mixamo"):
							best = a
							break
				if best == "" and lst.size() > 0:
					best = lst[lst.size() - 1]
				walk_anim = best
				if walk_anim != "":
					anim.play(walk_anim, 0.2)
					anim.speed_scale = 1.0
			return

	var skin := Color(0.96, 0.87, 0.76)
	var cloth := Color(0.55, 0.78, 0.92)
	var cloth_dark := Color(0.40, 0.62, 0.80)
	var hair := Color(0.35, 0.27, 0.24)

	body_mesh = MeshInstance3D.new()
	var cap_mesh := CapsuleMesh.new()
	cap_mesh.radius = 0.27
	cap_mesh.height = 0.92
	body_mesh.mesh = cap_mesh
	body_mesh.material_override = _mat(cloth)
	body_mesh.position = Vector3(0.0, 1.02, 0.0)
	avatar.add_child(body_mesh)

	var skirt := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.26
	cone.bottom_radius = 0.36
	cone.height = 0.42
	skirt.mesh = cone
	skirt.material_override = _mat(cloth_dark)
	skirt.position = Vector3(0.0, 0.72, 0.0)
	avatar.add_child(skirt)

	var head := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.235
	sph.height = 0.47
	head.mesh = sph
	head.material_override = _mat(skin)
	head.position = Vector3(0.0, HEAD_H, 0.0)
	avatar.add_child(head)

	var hair_mesh := MeshInstance3D.new()
	var hs := SphereMesh.new()
	hs.radius = 0.245
	hs.height = 0.30
	hair_mesh.mesh = hs
	hair_mesh.material_override = _mat(hair)
	hair_mesh.position = Vector3(0.0, HEAD_H + 0.10, -0.02)
	avatar.add_child(hair_mesh)

	var nose := MeshInstance3D.new()
	var nb := BoxMesh.new()
	nb.size = Vector3(0.06, 0.05, 0.06)
	nose.mesh = nb
	nose.material_override = _mat(skin.darkened(0.08))
	nose.position = Vector3(0.0, HEAD_H - 0.02, -0.23)
	avatar.add_child(nose)

	arm_l = _limb(avatar, Vector3(0.17, 0.52, 0.17), Vector3(0.0, -0.24, 0.0), cloth, Vector3(-0.32, 1.33, 0.0))
	arm_r = _limb(avatar, Vector3(0.17, 0.52, 0.17), Vector3(0.0, -0.24, 0.0), cloth, Vector3(0.32, 1.33, 0.0))
	leg_l = _limb(avatar, Vector3(0.20, 0.62, 0.20), Vector3(0.0, -0.30, 0.0), cloth_dark.darkened(0.18), Vector3(-0.14, 0.66, 0.0))
	leg_r = _limb(avatar, Vector3(0.20, 0.62, 0.20), Vector3(0.0, -0.30, 0.0), cloth_dark.darkened(0.18), Vector3(0.14, 0.66, 0.0))


func _build_lantern() -> void:
	lantern = Node3D.new()
	lantern.name = "Lantern"
	lantern.position = Vector3(0.40, 1.06, -0.20)
	avatar.add_child(lantern)
	var glass := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radial_segments = 8
	sm.rings = 5
	sm.radius = 0.105
	sm.height = 0.21
	glass.mesh = sm
	var gm := StandardMaterial3D.new()
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.albedo_color = Color(1.0, 0.80, 0.45)
	gm.emission_enabled = true
	gm.emission = Color(1.0, 0.78, 0.42)
	gm.emission_energy_multiplier = 2.6
	glass.material_override = gm
	lantern.add_child(glass)
	lantern_glass = glass
	var cap := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.05
	cm.bottom_radius = 0.09
	cm.height = 0.07
	cm.radial_segments = 8
	cm.rings = 1
	cap.mesh = cm
	cap.position = Vector3(0, 0.14, 0)
	var wm := StandardMaterial3D.new()
	wm.albedo_color = Color(0.28, 0.22, 0.16)
	wm.roughness = 0.9
	cap.material_override = wm
	lantern.add_child(cap)
	lantern_light = OmniLight3D.new()
	lantern_light.light_color = Color(1.0, 0.82, 0.58)
	lantern_light.light_energy = light_energy
	lantern_light.omni_range = light_range
	lantern_light.omni_attenuation = 1.6
	lantern_light.shadow_enabled = false
	lantern.add_child(lantern_light)
	carry_anchor = Node3D.new()
	carry_anchor.position = Vector3(0.0, 1.70, 0.50)
	avatar.add_child(carry_anchor)


func set_light(energy: float, rng: float) -> void:
	light_energy = energy
	light_range = rng
	if lantern_light != null:
		lantern_light.light_energy = energy
		lantern_light.omni_range = rng


func add_look(delta: Vector2) -> void:
	look_pending += delta


func _unhandled_input(event: InputEvent) -> void:
	if use_touch:
		return
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		look_pending += (event as InputEventMouseMotion).relative


func _physics_process(dt: float) -> void:
	var wish := Vector2.ZERO
	if enabled:
		wish = input_dir
		if not use_touch:
			var kx := 0.0
			var kz := 0.0
			if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
				kx -= 1.0
			if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
				kx += 1.0
			if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
				kz -= 1.0
			if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
				kz += 1.0
			if kx != 0.0 or kz != 0.0:
				wish = Vector2(kx, kz).normalized()

	if look_pending.length_squared() > 0.0:
		yaw -= look_pending.x * 0.0026
		pitch = clampf(pitch + look_pending.y * 0.0022, -0.35, 0.95)
		look_pending = Vector2.ZERO

	var spd := speed * speed_mul
	running = false
	if can_run and wish.length() > 0.97 and wish.length() > 0.0:
		running = true
		spd *= 1.6
	var b := Basis(Vector3.UP, yaw)
	var target := b * Vector3(wish.x, 0.0, wish.y) * spd
	var k := clampf(10.0 * dt, 0.0, 1.0)
	velocity.x = lerpf(velocity.x, target.x, k)
	velocity.z = lerpf(velocity.z, target.z, k)
	if is_on_floor():
		velocity.y = -0.2
	else:
		velocity.y -= gravity * dt
	move_and_slide()
	rotation.y = yaw

	pivot.rotation.x = -pitch
	var want := Vector3(0.62, 0.0, CAM_DIST)
	var space := get_world_3d().direct_space_state
	var origin: Vector3 = pivot.global_position
	var q := PhysicsRayQueryParameters3D.create(origin, origin + pivot.global_transform.basis * want, 0xFFFFFFFF, [get_rid()])
	var hit := space.intersect_ray(q)
	if not hit.is_empty():
		var d: float = origin.distance_to(hit["position"]) - 0.3
		want = want.normalized() * clampf(d, 0.9, CAM_DIST)
	cam.position = want

	light_raise = move_toward(light_raise, light_target, dt * 3.2)
	if lantern != null:
		var lo := Vector3(0.40, 1.02, -0.18)
		var hi := Vector3(0.20, 1.86, -0.42)
		lantern.position = lo.lerp(hi, light_raise)
		lantern.rotation.x = -0.5 * light_raise

	var sp := Vector2(velocity.x, velocity.z).length()
	var moving := sp > 0.35 and is_on_floor()
	if anim != null:
		if moving:
			if walk_anim != "" and not anim.is_playing():
				anim.play(walk_anim, 0.2)
			anim.speed_scale = clampf(sp / 3.2, 0.6, 1.5)
		else:
			if walk_anim != "" and anim.is_playing():
				anim.pause()
				anim.seek(0.0, true)
		return
	if moving:
		walk_t += dt * (3.2 + sp * 1.1)
		var amp: float = clampf(sp / speed, 0.0, 1.2) * 0.62
		var s := sin(walk_t)
		leg_l.rotation.x = s * amp
		leg_r.rotation.x = -s * amp
		arm_l.rotation.x = -s * amp * 0.85
		arm_r.rotation.x = s * amp * 0.85
		avatar.position.y = absf(s) * 0.05
		body_mesh.rotation.z = sin(walk_t) * 0.03
	else:
		idle_t += dt
		var breathe := sin(idle_t * 1.7) * 0.022
		leg_l.rotation.x = lerpf(leg_l.rotation.x, 0.0, 0.12)
		leg_r.rotation.x = lerpf(leg_r.rotation.x, 0.0, 0.12)
		arm_l.rotation.x = lerpf(arm_l.rotation.x, breathe * 0.5, 0.12)
		arm_r.rotation.x = lerpf(arm_r.rotation.x, -breathe * 0.5, 0.12)
		avatar.position.y = lerpf(avatar.position.y, breathe, 0.15)
		body_mesh.rotation.z = lerpf(body_mesh.rotation.z, 0.0, 0.1)
