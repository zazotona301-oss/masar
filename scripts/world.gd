extends Node3D

const MAP_SIZE := 170.0
const GRID := 112
const ROAD_HALF := 4.8

var cell := MAP_SIZE / float(GRID)
var rng := RandomNumberGenerator.new()
var canopy_mats: Array = []
var trunk_mat: StandardMaterial3D
var rock_mat: StandardMaterial3D
var dry_mat: StandardMaterial3D
var motes: Array = []
var mote_root: Node3D
var t := 0.0


func _ready() -> void:
	rng.seed = 9090
	_make_materials()
	_build_environment()
	_build_terrain()
	_build_trees()
	_build_rocks()
	_build_grass()
	_build_motes()


# --- road geometry -----------------------------------------------------------

func path_x(z: float) -> float:
	return sin((z - 4.0) * 0.055) * 3.4 + sin(z * 0.019 + 1.1) * 2.4


func road_y(z: float) -> float:
	return 1.4 - (22.0 - z) * 0.035 + sin(z * 0.085) * 0.30


const BASIN_Z := -36.0
const BASIN_DX := 7.6
const BASIN_RX := 5.8
const BASIN_RZ := 7.4
const BASIN_DEPTH := 0.85


func height_at(x: float, z: float) -> float:
	var d := absf(x - path_x(z))
	var roll := sin(x * 0.07 + 0.4) * cos(z * 0.05) * 1.6 + sin(x * 0.19 + 2.0) * cos(z * 0.17) * 0.45
	var side_h := road_y(z) + maxf(d - ROAD_HALF, 0.0) * 0.20 + roll
	var k := clampf((d - ROAD_HALF) / 8.0, 0.0, 1.0)
	k = k * k * (3.0 - 2.0 * k)
	var h := lerpf(road_y(z), side_h, k)
	# a shallow basin holds the pool by the pass, so the water sits in a shore
	# instead of lying on top of the ground
	var bx: float = x - (path_x(BASIN_Z) + BASIN_DX)
	var bz: float = z - BASIN_Z
	var e: float = sqrt((bx / BASIN_RX) * (bx / BASIN_RX) + (bz / BASIN_RZ) * (bz / BASIN_RZ))
	if e < 1.0:
		var t: float = 1.0 - e
		t = t * t * (3.0 - 2.0 * t)
		h -= t * BASIN_DEPTH
	return h


func road_point(z: float, dx: float = 0.0) -> Vector3:
	var x := path_x(z) + dx
	return Vector3(x, height_at(x, z), z)


# --- materials and light -----------------------------------------------------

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
	rock_mat.albedo_color = Color(0.40, 0.39, 0.36)
	rock_mat.roughness = 0.95
	dry_mat = StandardMaterial3D.new()
	dry_mat.albedo_color = Color(0.52, 0.45, 0.32)
	dry_mat.roughness = 1.0


func _build_environment() -> void:
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.26, 0.45, 0.70)
	sm.sky_horizon_color = Color(0.95, 0.83, 0.68)
	sm.sky_curve = 0.16
	sm.ground_horizon_color = Color(0.80, 0.80, 0.72)
	sm.ground_bottom_color = Color(0.28, 0.36, 0.28)
	sm.sun_angle_max = 12.0
	sm.sun_curve = 0.10
	sm.sky_energy_multiplier = 0.85
	sky.sky_material = sm

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.42
	env.tonemap_white = 3.0
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.fog_enabled = true
	env.fog_light_color = Color(0.74, 0.80, 0.85)
	env.fog_density = 0.0016
	env.fog_sky_affect = 0.3
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40.0, -52.0, 0.0)
	sun.light_color = Color(1.0, 0.94, 0.84)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 42.0
	add_child(sun)


# --- terrain -----------------------------------------------------------------

func _terrain_color(x: float, z: float, h: float) -> Color:
	var d := absf(x - path_x(z))
	var base := Color(0.25, 0.42, 0.21)
	var light := Color(0.40, 0.54, 0.25)
	var dark := Color(0.15, 0.30, 0.16)
	var n := sin(x * 0.31 + 1.2) * cos(z * 0.27) * 0.5 + 0.5
	var n2 := sin(x * 0.07 - 0.6) * cos(z * 0.05 + 2.0) * 0.5 + 0.5
	var c := base.lerp(light, n * 0.5)
	c = c.lerp(dark, n2 * 0.35)
	if h > 4.0:
		c = c.lerp(Color(0.34, 0.33, 0.29), clampf((h - 4.0) / 8.0, 0.0, 0.7))
	# worn dirt road
	var on_path := clampf(1.0 - (d - 2.2) / 2.6, 0.0, 1.0)
	if on_path > 0.0:
		c = c.lerp(Color(0.56, 0.47, 0.33), on_path * 0.95)
	# dry dust near the last stretch
	if z < -20.0:
		c = c.lerp(Color(0.48, 0.44, 0.32), clampf((-20.0 - z) / 30.0, 0.0, 0.35))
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
			var dd := c + 1
			st.add_index(a)
			st.add_index(b)
			st.add_index(c)
			st.add_index(b)
			st.add_index(dd)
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
	while placed < 70 and tries < 900:
		tries += 1
		var z := rng.randf_range(-70.0, 40.0)
		var d := lerpf(8.5, 42.0, sqrt(rng.randf()))
		var side := 1.0 if rng.randf() < 0.5 else -1.0
		var x := path_x(z) + side * d
		if absf(x) > MAP_SIZE * 0.46:
			continue
		_add_tree(Vector3(x, height_at(x, z) - 0.15, z), rng.randf_range(0.8, 1.6))
		placed += 1


func _build_rocks() -> void:
	for i in 34:
		var z := rng.randf_range(-60.0, 34.0)
		var d := lerpf(6.0, 30.0, sqrt(rng.randf()))
		var side := 1.0 if rng.randf() < 0.5 else -1.0
		var x := path_x(z) + side * d
		if absf(x) > MAP_SIZE * 0.46:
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
	var transforms: Array = []
	var colors: Array = []
	for i in 5200:
		var z := rng.randf_range(-64.0, 36.0)
		var d := lerpf(3.4, 34.0, sqrt(rng.randf()))
		var side := 1.0 if rng.randf() < 0.5 else -1.0
		var x := path_x(z) + side * d
		if absf(x) > MAP_SIZE * 0.46:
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
	sm.radius = 0.05
	sm.height = 0.10
	for i in 44:
		var m := MeshInstance3D.new()
		m.mesh = sm
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var z := rng.randf_range(-46.0, 24.0)
		var d := lerpf(2.0, 14.0, sqrt(rng.randf()))
		var side := 1.0 if rng.randf() < 0.5 else -1.0
		var x := path_x(z) + side * d
		var y := height_at(x, z) + rng.randf_range(0.6, 3.0)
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
