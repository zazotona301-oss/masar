extends Node

# Procedural prop builders. Every builder returns a Node3D placed at the origin;
# the caller positions it.


static func mat(c: Color, rough: float = 0.95) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = 0.0
	return m


static func glow_mat(c: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = energy
	return m


static func alpha_mat(c: Color, a: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c.r, c.g, c.b, a)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_receive_shadows = true
	return m


static func box(size: Vector3, pos: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = pos
	mi.material_override = m
	return mi


static func cyl(rt: float, rb: float, h: float, pos: Vector3, m: Material, segs: int = 10) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = rt
	cm.bottom_radius = rb
	cm.height = h
	cm.radial_segments = segs
	cm.rings = 1
	mi.mesh = cm
	mi.position = pos
	mi.material_override = m
	return mi


static func sph(r: float, pos: Vector3, m: Material, segs: int = 10) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radial_segments = segs
	sm.rings = maxi(4, segs / 2)
	sm.radius = r
	sm.height = r * 2.0
	mi.mesh = sm
	mi.position = pos
	mi.material_override = m
	return mi


static func solid(root: Node3D, size: Vector3, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position = pos
	body.add_child(cs)
	root.add_child(body)


# --- lantern -----------------------------------------------------------------

static func lantern() -> Node3D:
	var n := Node3D.new()
	var glass := sph(0.11, Vector3.ZERO, glow_mat(Color(1.0, 0.78, 0.42), 3.2), 8)
	n.add_child(glass)
	var cap := cyl(0.06, 0.09, 0.06, Vector3(0, 0.13, 0), mat(Color(0.30, 0.24, 0.18)), 8)
	n.add_child(cap)
	var base := cyl(0.09, 0.06, 0.05, Vector3(0, -0.13, 0), mat(Color(0.30, 0.24, 0.18)), 8)
	n.add_child(base)
	var lt := OmniLight3D.new()
	lt.light_color = Color(1.0, 0.80, 0.52)
	lt.light_energy = 2.1
	lt.omni_range = 8.0
	lt.shadow_enabled = false
	n.add_child(lt)
	n.set_meta("light", lt)
	n.set_meta("glass", glass)
	return n


# --- dark cave mouth for the lost man ---------------------------------------

static func cave_face() -> Node3D:
	var n := Node3D.new()
	var r1 := mat(Color(0.44, 0.41, 0.37))
	var r2 := mat(Color(0.37, 0.35, 0.32))
	var r3 := mat(Color(0.50, 0.47, 0.42))
	var masses := [
		[Vector3(-4.3, 1.6, 0.0), Vector3(3.2, 4.2, 3.0), r1],
		[Vector3(4.2, 1.4, -0.2), Vector3(3.0, 3.8, 2.8), r2],
		[Vector3(-3.2, 3.6, -0.6), Vector3(2.2, 2.4, 2.2), r3],
		[Vector3(3.4, 3.4, -0.5), Vector3(2.0, 2.2, 2.0), r1],
		[Vector3(0.0, 4.1, -0.9), Vector3(2.6, 2.0, 2.0), r2],
		[Vector3(-6.6, 0.9, 0.5), Vector3(1.9, 2.3, 1.9), r3],
		[Vector3(6.3, 0.8, 0.3), Vector3(1.7, 2.1, 1.7), r2],
	]
	for m in masses:
		var sp: MeshInstance3D = sph(1.0, m[0], m[2], 10)
		sp.scale = m[1]
		n.add_child(sp)
	# a hole rather than a box: the near face is culled so you look inside
	var dark := mat(Color(0.035, 0.035, 0.04))
	dark.cull_mode = BaseMaterial3D.CULL_FRONT
	dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var room: MeshInstance3D = box(Vector3(3.0, 3.4, 3.2), Vector3(0.0, 1.7, -1.2), dark)
	n.add_child(room)
	solid(n, Vector3(3.2, 4.2, 3.0), Vector3(-4.3, 1.6, 0.0))
	solid(n, Vector3(3.0, 3.8, 2.8), Vector3(4.2, 1.4, -0.2))
	return n


# --- heavy sack --------------------------------------------------------------

static func sack() -> Node3D:
	var n := Node3D.new()
	var cloth := mat(Color(0.52, 0.42, 0.27))
	var cloth2 := mat(Color(0.44, 0.35, 0.22))
	var rope := mat(Color(0.26, 0.20, 0.12))
	# a cloth bag: stacked lumps that taper toward a gathered, tied neck, so the
	# silhouette stays soft and never reads as a round pot with a lid
	var b1 := sph(0.34, Vector3(0, 0.34, 0), cloth, 12)
	b1.scale = Vector3(1.14, 0.90, 0.84)
	n.add_child(b1)
	var b2 := sph(0.30, Vector3(0.02, 0.57, 0.0), cloth, 12)
	b2.scale = Vector3(1.04, 0.88, 0.80)
	n.add_child(b2)
	var b3 := sph(0.23, Vector3(-0.02, 0.76, 0), cloth2, 10)
	b3.scale = Vector3(0.94, 0.84, 0.74)
	n.add_child(b3)
	var back := sph(0.22, Vector3(0, 0.50, -0.13), cloth2, 10)
	back.scale = Vector3(1.0, 0.9, 0.7)
	n.add_child(back)
	# gathered neck above the tie, cloth flopping over it
	n.add_child(cyl(0.07, 0.17, 0.20, Vector3(0, 0.90, 0), cloth2, 10))
	n.add_child(cyl(0.095, 0.095, 0.045, Vector3(0, 0.97, 0), rope, 10))
	var flop := sph(0.10, Vector3(0.05, 1.00, 0.02), cloth, 8)
	flop.scale = Vector3(1.3, 0.50, 1.15)
	n.add_child(flop)
	# two carrying straps, hugging the side that faces the body
	var strap := mat(Color(0.31, 0.24, 0.14))
	for sg in [-1.0, 1.0]:
		var st := box(Vector3(0.055, 0.70, 0.035), Vector3(0.15 * sg, 0.52, -0.20), strap)
		st.rotation_degrees = Vector3(0, 0, -9.0 * sg)
		n.add_child(st)
	# a stitched patch on the outside
	n.add_child(box(Vector3(0.14, 0.12, 0.025), Vector3(-0.10, 0.40, 0.27), cloth2))
	return n


# --- village ----------------------------------------------------------------

static func house(w: float, h: float, d: float) -> Node3D:
	var n := Node3D.new()
	var wall := mat(Color(0.62, 0.52, 0.38))
	var roof := mat(Color(0.35, 0.28, 0.21))
	n.add_child(box(Vector3(w, h, d), Vector3(0, h * 0.5, 0), wall))
	var pr := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(w * 1.12, h * 0.5, d * 1.12)
	pr.mesh = pm
	pr.position = Vector3(0, h + h * 0.25, 0)
	pr.material_override = roof
	n.add_child(pr)
	var door := mat(Color(0.22, 0.17, 0.12))
	n.add_child(box(Vector3(w * 0.26, h * 0.55, 0.08), Vector3(0, h * 0.28, d * 0.5 + 0.02), door))
	n.add_child(box(Vector3(w * 0.16, h * 0.16, 0.08), Vector3(w * 0.28, h * 0.62, d * 0.5 + 0.02), door))
	solid(n, Vector3(w, h, d), Vector3(0, h * 0.5, 0))
	return n


static func gate_arch(width: float, height: float) -> Node3D:
	var n := Node3D.new()
	var stone := mat(Color(0.52, 0.49, 0.43))
	n.add_child(box(Vector3(0.9, height, 0.9), Vector3(-width * 0.5, height * 0.5, 0), stone))
	n.add_child(box(Vector3(0.9, height, 0.9), Vector3(width * 0.5, height * 0.5, 0), stone))
	n.add_child(box(Vector3(width + 1.2, 0.7, 1.0), Vector3(0, height + 0.3, 0), stone))
	solid(n, Vector3(0.9, height, 0.9), Vector3(-width * 0.5, height * 0.5, 0))
	solid(n, Vector3(0.9, height, 0.9), Vector3(width * 0.5, height * 0.5, 0))
	return n


static func wooden_door(width: float, height: float) -> Node3D:
	var n := Node3D.new()
	var wood := mat(Color(0.36, 0.26, 0.16))
	var plank := mat(Color(0.30, 0.21, 0.13))
	n.add_child(box(Vector3(width, height, 0.18), Vector3(0, height * 0.5, 0), wood))
	for i in 4:
		var x := -width * 0.35 + float(i) * (width * 0.23)
		n.add_child(box(Vector3(0.10, height * 0.94, 0.22), Vector3(x, height * 0.5, 0), plank))
	n.add_child(box(Vector3(width * 0.92, 0.12, 0.26), Vector3(0, height * 0.62, 0), plank))
	n.add_child(box(Vector3(width * 0.92, 0.12, 0.26), Vector3(0, height * 0.30, 0), plank))
	solid(n, Vector3(width, height, 0.18), Vector3(0, height * 0.5, 0))
	return n


# --- the two doors ----------------------------------------------------------

static func door_wall(gap: float, pillar: float = 1.4, h: float = 4.6) -> Node3D:
	# A stone wall across the road with two openings. Returns the wall; meta
	# "c1"/"c2" are the local x centres of the two openings.
	var n := Node3D.new()
	var stone := mat(Color(0.55, 0.52, 0.46))
	var stone2 := mat(Color(0.46, 0.44, 0.40))
	var span: float = gap * 2.0 + pillar * 3.0
	var x0 := -span * 0.5
	n.add_child(box(Vector3(pillar, h, 1.1), Vector3(x0 + pillar * 0.5, h * 0.5, 0), stone))
	solid(n, Vector3(pillar, h, 1.1), Vector3(x0 + pillar * 0.5, h * 0.5, 0))
	var c1: float = x0 + pillar + gap * 0.5
	var xm := x0 + pillar + gap
	n.add_child(box(Vector3(pillar, h, 1.1), Vector3(xm + pillar * 0.5, h * 0.5, 0), stone2))
	solid(n, Vector3(pillar, h, 1.1), Vector3(xm + pillar * 0.5, h * 0.5, 0))
	var c2: float = xm + pillar + gap * 0.5
	var xr := xm + pillar + gap
	n.add_child(box(Vector3(pillar, h, 1.1), Vector3(xr + pillar * 0.5, h * 0.5, 0), stone))
	solid(n, Vector3(pillar, h, 1.1), Vector3(xr + pillar * 0.5, h * 0.5, 0))
	n.add_child(box(Vector3(span, 0.7, 1.2), Vector3(0, h + 0.35, 0), stone2))
	n.set_meta("gap", gap)
	n.set_meta("span", span)
	n.set_meta("c1", c1)
	n.set_meta("c2", c2)
	return n


static func stone_slab(w: float, h: float, alpha: float = 1.0) -> Node3D:
	var n := Node3D.new()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.58, 0.55, 0.50, alpha)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.95
	var mi := box(Vector3(w, h, 0.30), Vector3(0, h * 0.5, 0), m)
	n.add_child(mi)
	n.set_meta("mesh", mi)
	n.set_meta("mat", m)
	solid(n, Vector3(w, h, 0.30), Vector3(0, h * 0.5, 0))
	return n


static func fog_ball(r: float, a: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radial_segments = 10
	sm.rings = 6
	sm.radius = r
	sm.height = r * 1.5
	mi.mesh = sm
	var m := alpha_mat(Color(0.86, 0.88, 0.90), a)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


# --- well, skins, water -----------------------------------------------------

static func well() -> Node3D:
	var n := Node3D.new()
	var stone := mat(Color(0.50, 0.48, 0.44))
	var ring := cyl(0.95, 1.05, 0.9, Vector3(0, 0.45, 0), stone, 14)
	n.add_child(ring)
	var inner := cyl(0.72, 0.72, 0.2, Vector3(0, 0.88, 0), mat(Color(0.10, 0.09, 0.08)), 14)
	n.add_child(inner)
	var post := mat(Color(0.34, 0.25, 0.16))
	n.add_child(box(Vector3(0.16, 2.2, 0.16), Vector3(-0.95, 1.1, 0), post))
	n.add_child(box(Vector3(0.16, 2.2, 0.16), Vector3(0.95, 1.1, 0), post))
	n.add_child(box(Vector3(2.2, 0.14, 0.14), Vector3(0, 2.1, 0), post))
	solid(n, Vector3(2.0, 0.9, 2.0), Vector3(0, 0.45, 0))
	return n


static func waterskin() -> Node3D:
	var n := Node3D.new()
	var leather := mat(Color(0.38, 0.22, 0.12))
	var leather2 := mat(Color(0.30, 0.17, 0.09))
	var wood := mat(Color(0.66, 0.52, 0.32))
	# one flat leather body, like a goatskin flask
	var belly := sph(0.21, Vector3(0, 0.0, 0), leather, 14)
	belly.scale = Vector3(1.0, 1.18, 0.58)
	n.add_child(belly)
	# short neck rising from the shoulder of the flask
	n.add_child(cyl(0.06, 0.10, 0.16, Vector3(0, 0.26, 0), leather2, 10))
	# cord tied round the neck
	n.add_child(cyl(0.075, 0.075, 0.03, Vector3(0, 0.21, 0), mat(Color(0.72, 0.64, 0.44)), 10))
	# wooden stopper, unmistakable
	n.add_child(cyl(0.065, 0.055, 0.10, Vector3(0, 0.39, 0), wood, 10))
	n.add_child(sph(0.045, Vector3(0, 0.45, 0), wood, 8))
	# shoulder strap: a leather band over the flask and up past the neck
	var strap := mat(Color(0.27, 0.16, 0.09))
	var band := box(Vector3(0.055, 0.34, 0.025), Vector3(0.02, 0.02, 0.13), strap)
	band.rotation_degrees = Vector3(0, 0, 8)
	n.add_child(band)
	var loop := box(Vector3(0.055, 0.18, 0.025), Vector3(0.05, 0.26, 0.10), strap)
	loop.rotation_degrees = Vector3(0, 0, 26)
	n.add_child(loop)
	# a lighter belly seam so the flask does not read as a plain ball
	n.add_child(box(Vector3(0.02, 0.34, 0.02), Vector3(0, -0.02, 0.125), leather2))
	return n


static func water_plane(w: float, d: float) -> Node3D:
	var n := Node3D.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 4711
	var rx: float = w * 0.5
	var rz: float = d * 0.5
	# wet mud shore, an oval a little wider than the water so the pool has a
	# natural edge instead of a straight cut across the ground
	var mud := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.0
	cm.bottom_radius = 1.0
	cm.height = 0.6
	cm.radial_segments = 28
	mud.mesh = cm
	mud.scale = Vector3(rx + 1.15, 1.0, rz + 1.15)
	mud.position = Vector3(0, -0.30, 0)
	mud.material_override = mat(Color(0.33, 0.28, 0.20))
	n.add_child(mud)
	# stones along the shore
	var shore := mat(Color(0.42, 0.37, 0.29))
	for i in 22:
		var a: float = TAU * float(i) / 22.0 + rng.randf_range(-0.07, 0.07)
		var px: float = cos(a) * (rx + 1.0 + rng.randf_range(-0.1, 0.3))
		var pz: float = sin(a) * (rz + 1.0 + rng.randf_range(-0.1, 0.3))
		var r: float = rng.randf_range(0.18, 0.34)
		var st := sph(r, Vector3(px, 0.0, pz), shore, 7)
		st.scale = Vector3(1.2, 0.55, 1.0)
		n.add_child(st)
	# the water surface itself, an oval so it never reads as a flat rectangle
	var mi := MeshInstance3D.new()
	var wm := CylinderMesh.new()
	wm.top_radius = 1.0
	wm.bottom_radius = 1.0
	wm.height = 0.06
	wm.radial_segments = 40
	mi.mesh = wm
	mi.scale = Vector3(rx, 1.0, rz)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.10, 0.24, 0.29, 0.90)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.10
	m.metallic = 0.30
	mi.material_override = m
	mi.position = Vector3(0, 0.02, 0)
	n.add_child(mi)
	# ripple lines on the surface
	var rip := alpha_mat(Color(0.62, 0.80, 0.86), 0.16)
	for i in 10:
		var rw: float = rng.randf_range(0.9, 2.6)
		var px2: float = rng.randf_range(-rx * 0.6, rx * 0.6)
		var pz2: float = rng.randf_range(-rz * 0.6, rz * 0.6)
		var line := box(Vector3(rw, 0.012, 0.05), Vector3(px2, 0.055, pz2), rip)
		line.rotation_degrees = Vector3(0, rng.randf_range(-25.0, 25.0), 0)
		n.add_child(line)
	n.set_meta("mesh", mi)
	n.set_meta("mat", m)
	return n


static func beam(length: float) -> Node3D:
	var n := Node3D.new()
	var wood := mat(Color(0.38, 0.28, 0.18))
	var b := cyl(0.22, 0.26, length, Vector3(0, 0, 0), wood, 8)
	b.rotation.z = PI * 0.5
	n.add_child(b)
	n.add_child(box(Vector3(0.5, 0.5, 0.5), Vector3(length * 0.42, 0.1, 0.0), mat(Color(0.30, 0.26, 0.20))))
	return n


# --- goal tree --------------------------------------------------------------

static func goal_tree() -> Node3D:
	var n := Node3D.new()
	var trunk := mat(Color(0.30, 0.23, 0.17))
	n.add_child(cyl(0.42, 0.85, 5.0, Vector3(0, 2.5, 0), trunk, 10))
	var leaf_a := glow_mat(Color(0.55, 0.95, 0.78), 0.9)
	var leaf_b := glow_mat(Color(0.72, 1.0, 0.86), 1.6)
	var spots := [
		[Vector3(0, 5.6, 0), 2.2], [Vector3(1.5, 5.0, 0.4), 1.5],
		[Vector3(-1.4, 5.1, -0.5), 1.5], [Vector3(0.3, 6.6, -0.3), 1.4],
		[Vector3(-0.4, 4.6, 1.4), 1.3],
	]
	for i in spots.size():
		var p: Vector3 = spots[i][0]
		var r: float = spots[i][1]
		var m: StandardMaterial3D = leaf_b if i % 2 == 0 else leaf_a
		n.add_child(sph(r, p, m, 10))
	var lt := OmniLight3D.new()
	lt.position = Vector3(0, 5.2, 0)
	lt.light_color = Color(0.65, 1.0, 0.85)
	lt.light_energy = 3.0
	lt.omni_range = 14.0
	lt.shadow_enabled = false
	n.add_child(lt)
	n.set_meta("light", lt)
	return n
