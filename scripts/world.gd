extends Node3D

const MAP_SIZE := 150.0
const GRID := 100

var cell := MAP_SIZE / float(GRID)
var rng := RandomNumberGenerator.new()
var canopy_mats: Array = []
var trunk_mat: StandardMaterial3D
var rock_mat: StandardMaterial3D
var motes: Array = []
var mote_root: Node3D
var t := 0.0


func _ready() -> void:
	rng.seed = 4242
	_make_materials()
	_build_environment()
	_build_terrain()
	_build_trees()
	_build_rocks()
	_build_grass()
	_build_motes()


func height_at(x: float, z: float) -> float:
	var h := 0.0
	h += sin(x * 0.055) * cos(z * 0.045) * 1.6
	h += sin(x * 0.14 + 1.7) * 0.45
	h += cos(z * 0.1 - 0.4) * 0.6
	var d_start := Vector2(x * 0.85, z - 15.0).length()
	var flat := clampf(d_start / 11.0, 0.0, 1.0)
	h *= lerpf(0.2, 1.0, flat)
	var rt := (z + 12.0) / 4.2
	h -= exp(-rt * rt) * 9.5
	var hz := (z + 33.0) / 13.0
	var hx := x / 19.0
	h += exp(-(hz * hz + hx * hx)) * 7.0
	return h


func ravine_factor(z: float) -> float:
	var rt := (z + 12.0) / 4.2
	return exp(-rt * rt)


func _make_materials() -> void:
	trunk_mat = StandardMaterial3D.new()
	trunk_mat.albedo_color = Color(0.26, 0.20, 0.15)
	trunk_mat.roughness = 0.95
	var greens := [
		Color(0.14, 0.32, 0.16),
		Color(0.18, 0.38, 0.18),
		Color(0.12, 0.28, 0.17),
		Color(0.22, 0.42, 0.20),
	]
	for g in greens:
		var m := StandardMaterial3D.new()
		m.albedo_color = g
		m.roughness = 0.9
		canopy_mats.append(m)
	rock_mat = StandardMaterial3D.new()
	rock_mat.albedo_color = Color(0.38, 0.38, 0.36)
	rock_mat.roughness = 0.95


func _build_environment() -> void:
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.29, 0.50, 0.74)
	sm.sky_horizon_color = Color(0.97, 0.87, 0.74)
	sm.sky_curve = 0.18
	sm.ground_horizon_color = Color(0.84, 0.85, 0.78)
	sm.ground_bottom_color = Color(0.30, 0.40, 0.32)
	sm.sun_angle_max = 14.0
	sm.sun_curve = 0.12
	sm.sky_energy_multiplier = 0.85
	sky.sky_material = sm

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.45
	env.tonemap_white = 3.0
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.fog_enabled = true
	env.fog_light_color = Color(0.72, 0.80, 0.86)
	env.fog_density = 0.0022
	env.fog_sky_affect = 0.35
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, -38.0, 0.0)
	sun.light_color = Color(1.0, 0.95, 0.86)
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 45.0
	add_child(sun)


func _terrain_color(x: float, z: float, h: float) -> Color:
	var base := Color(0.27, 0.44, 0.22)
	var light := Color(0.42, 0.56, 0.26)
	var dark := Color(0.17, 0.32, 0.17)
	var rocky := Color(0.31, 0.29, 0.26)
	var n := sin(x * 0.31 + 1.2) * cos(z * 0.27) * 0.5 + 0.5
	var n2 := sin(x * 0.07 - 0.6) * cos(z * 0.05 + 2.0) * 0.5 + 0.5
	var c := base.lerp(light, clampf(h / 7.0, 0.0, 1.0) * 0.7 + n * 0.22)
	c = c.lerp(dark, n2 * 0.35)
	var rav := ravine_factor(z)
	c = c.lerp(rocky, clampf(rav * 1.6, 0.0, 1.0))
	if h < -3.5:
		c = c.lerp(Color(0.26, 0.30, 0.29), 0.5)
	# worn path from the start clearing to the station
	var path_w := 2.2
	var on_path := clampf(1.0 - absf(x) / path_w, 0.0, 1.0)
	if z > -4.0 and z < 20.0:
		c = c.lerp(Color(0.47, 0.42, 0.31), on_path * 0.55)
	return c


func _build_terrain() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := GRID + 1
	var half := MAP_SIZE * 0.5
	for j in n:
		for i in n:
			var x := -half + float(i) * cell
			var z := -half + float(j) * cell
			var y := height_at(x, z)
			st.set_color(_terrain_color(x, z, y))
			st.set_uv(Vector2(float(i) / float(GRID), float(j) / float(GRID)))
			st.add_vertex(Vector3(x, y, z))
	for j in GRID:
		for i in GRID:
			var a := j * n + i
			var b := a + 1
			var c := a + n
			var d := c + 1
			st.add_index(a)
			st.add_index(b)
			st.add_index(c)
			st.add_index(b)
			st.add_index(d)
			st.add_index(c)
	st.generate_normals()
	var mesh := st.commit()

	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = Color(1, 1, 1)
	mat.roughness = 0.95

	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	add_child(mi)

	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	cs.shape = mesh.create_trimesh_shape()
	body.add_child(cs)
	add_child(body)


func _add_tree(pos: Vector3, s: float) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rng.randf() * TAU
	var trunk_h := 3.2 * s
	var trunk := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.14 * s
	cm.bottom_radius = 0.28 * s
	cm.height = trunk_h
	cm.radial_segments = 6
	cm.rings = 1
	trunk.mesh = cm
	trunk.position.y = trunk_h * 0.5
	trunk.material_override = trunk_mat
	root.add_child(trunk)
	var pick: int = rng.randi_range(0, canopy_mats.size() - 1)
	for k in 3:
		var blob := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radial_segments = 8
		sm.rings = 5
		var r: float = (2.0 - float(k) * 0.5) * s
		sm.radius = r
		sm.height = r * 1.55
		blob.mesh = sm
		blob.position.y = trunk_h * 0.85 + float(k) * 1.05 * s
		blob.position.x = sin(float(k) * 2.1) * 0.25 * s
		blob.material_override = canopy_mats[pick]
		root.add_child(blob)
	add_child(root)


func _build_trees() -> void:
	var tries := 0
	var placed := 0
	while placed < 54 and tries < 400:
		tries += 1
		var ang := rng.randf() * TAU
		var rad := lerpf(16.0, 70.0, sqrt(rng.randf()))
		var x := cos(ang) * rad
		var z := sin(ang) * rad + 2.0
		if absf(x) < 6.0 and z > -22.0 and z < 22.0:
			continue
		if z < -24.0 and absf(x) < 10.0:
			continue
		_add_tree(Vector3(x, height_at(x, z) - 0.15, z), rng.randf_range(0.8, 1.6))
		placed += 1


func _build_rocks() -> void:
	for i in 26:
		var ang := rng.randf() * TAU
		var rad := lerpf(8.0, 55.0, sqrt(rng.randf()))
		var x := cos(ang) * rad
		var z := sin(ang) * rad + 2.0
		if absf(x) < 3.0 and z > -10.0 and z < 18.0:
			continue
		var r := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radial_segments = 6
		sm.rings = 4
		sm.radius = rng.randf_range(0.4, 1.4)
		sm.height = sm.radius * 1.4
		r.mesh = sm
		r.position = Vector3(x, height_at(x, z) + sm.radius * 0.2, z)
		r.rotation = Vector3(rng.randf_range(-0.3, 0.3), rng.randf() * TAU, rng.randf_range(-0.3, 0.3))
		r.scale = Vector3(1.0, rng.randf_range(0.5, 0.9), 1.0)
		r.material_override = rock_mat
		add_child(r)


func _build_grass() -> void:
	var tuft := CylinderMesh.new()
	tuft.top_radius = 0.012
	tuft.bottom_radius = 0.085
	tuft.height = 0.42
	tuft.radial_segments = 3
	tuft.rings = 1
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.30, 0.48, 0.24)
	gmat.roughness = 1.0
	gmat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = tuft
	var count := 4200
	var transforms: Array = []
	var colors: Array = []
	for i in count:
		var ang := rng.randf() * TAU
		var rad := lerpf(3.0, 52.0, sqrt(rng.randf()))
		var x := cos(ang) * rad
		var z := sin(ang) * rad + 2.0
		if ravine_factor(z) > 0.35:
			continue
		var y := height_at(x, z)
		var s := rng.randf_range(0.7, 1.5)
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s))
		transforms.append(Transform3D(basis, Vector3(x, y + 0.18 * s, z)))
		var c := Color(1, 1, 1).lerp(Color(1.15, 1.05, 0.75), rng.randf() * 0.7)
		colors.append(c)
	mm.instance_count = transforms.size()
	for i in transforms.size():
		mm.set_instance_transform(i, transforms[i])
		mm.set_instance_color(i, colors[i])

	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = gmat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)


func _build_motes() -> void:
	mote_root = Node3D.new()
	add_child(mote_root)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.96, 0.78)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.93, 0.7)
	mat.emission_energy_multiplier = 2.2
	var sm := SphereMesh.new()
	sm.radial_segments = 6
	sm.rings = 4
	sm.radius = 0.055
	sm.height = 0.11
	for i in 40:
		var m := MeshInstance3D.new()
		m.mesh = sm
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ang := rng.randf() * TAU
		var rad := lerpf(3.0, 26.0, sqrt(rng.randf()))
		var x := cos(ang) * rad
		var z := sin(ang) * rad + 6.0
		var y := height_at(x, z) + rng.randf_range(0.6, 3.2)
		m.position = Vector3(x, y, z)
		mote_root.add_child(m)
		motes.append({"node": m, "base": m.position, "phase": rng.randf() * TAU, "amp": rng.randf_range(0.15, 0.5)})


func _process(dt: float) -> void:
	t += dt
	for m in motes:
		var node: Node3D = m["node"]
		var base: Vector3 = m["base"]
		var ph: float = m["phase"]
		var amp: float = m["amp"]
		node.position = Vector3(base.x + sin(t * 0.5 + ph) * 0.5, base.y + sin(t * 0.8 + ph) * amp, base.z + cos(t * 0.4 + ph) * 0.5)
