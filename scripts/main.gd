extends Node3D

const WorldScript = preload("res://scripts/world.gd")
const PlayerScript = preload("res://scripts/player.gd")
const HudScript = preload("res://scripts/hud.gd")
const NpcScript = preload("res://scripts/npc.gd")
const Props = preload("res://scripts/props.gd")

const Z_M1 := 12.0
const Z_M2 := 2.0
const Z_VILLAGE := -8.0
const Z_M3 := -19.0
const Z_M4 := -28.0
const Z_M5 := -36.0
const Z_PASS := -41.0
const Z_GOAL := -46.0

var world: Node3D
var player: CharacterBody3D
var hud: CanvasLayer
var t := 0.0
var strength := 0
var done := {"m1": false, "m2": false, "m3": false, "m4": false, "m5": false}
var missed := {"m1": false, "m2": false, "m4": false, "m5": false}
var carrying := false
var hold_t := 0.0
var hold_progress := 0.0
var skins := 2
var rescued := -1
var light_dying := false
var light_timer := 0.0
var ended := false
var push_t := 0.0
var push_cd := 0.0
var light_level := 1.2
var light_radius := 8.0
var water_level := 0.0
var content := {}

var lost_man: Node3D
var cave: Node3D
var porter: Node3D
var sack: Node3D
var village: Node3D
var gate_door: Node3D
var gate_open := false
var wall: Node3D
var fake_slab: Node3D
var real_slab: Node3D
var fogs: Array = []
var well: Node3D
var travelers: Array = []
var belt_skins: Array = []
var watered: Array = []
var woman: Node3D
var child: Node3D
var water: Node3D
var beam_node: Node3D
var tree: Node3D
var pass_fogs: Array = []
var puffs: Array = []


func _ready() -> void:
	world = WorldScript.new()
	world.name = "World"
	add_child(world)

	player = PlayerScript.new()
	player.name = "Player"
	add_child(player)
	var start: Vector3 = world.road_point(19.0)
	player.position = Vector3(start.x, start.y + 1.1, start.z)

	hud = HudScript.new()
	hud.name = "Hud"
	add_child(hud)
	hud.setup(player)
	hud.action_pressed.connect(_on_action)
	hud.set_points(0)

	_build_m1()
	_build_m2()
	_build_village()
	_build_m3()
	_build_m4()
	_build_m5()
	_build_pass()
	_build_goal()

	_load_content()
	hud.show_intro(_text("intro", "في الطريق ناس"))
	hud.show_hint(_text("hint", "اسحب للنظر · العصا للمشي · الزرار للي إيدك"), 7.0)
	if has_node("/root/Ota"):
		var ota: Node = get_node("/root/Ota")
		if not ota.content_ready.is_connected(_on_content_ready):
			ota.content_ready.connect(_on_content_ready)


func _load_content() -> void:
	content = {}
	if FileAccess.file_exists("res://data/content.json"):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/content.json"))
		if parsed is Dictionary:
			content = parsed


func _text(key: String, fallback: String) -> String:
	var v := str(content.get(key, fallback))
	return v if v != "" else fallback


func _on_content_ready() -> void:
	_load_content()
	if not ended:
		hud.show_intro(_text("intro", "في الطريق ناس"))


func _npc(opts: Dictionary) -> Node3D:
	var n: Node3D = NpcScript.new()
	opts["world"] = world
	n.setup(opts)
	add_child(n)
	return n


# --- mission 1: a light for the one lost in the dark -------------------------

func _build_m1() -> void:
	cave = Props.cave_face()
	var c: Vector3 = world.road_point(Z_M1, -8.5)
	cave.position = Vector3(c.x, c.y - 0.15, c.z)
	cave.rotation.y = 0.18
	add_child(cave)

	lost_man = _npc({
		"skin": Color(0.60, 0.48, 0.36), "cloth": Color(0.26, 0.25, 0.23),
		"dark": Color(0.20, 0.19, 0.18), "hair": Color(0.78, 0.77, 0.74),
		"speed": 1.5, "lamp": true,
	})
	lost_man.position = cave.position + Vector3(0.15, 0.0, 0.85)
	lost_man.set_lit(0.22)


func _tick_m1(dt: float) -> void:
	if lost_man == null:
		return
	if done["m1"]:
		return
	var p: Vector3 = player.global_position
	var d: float = p.distance_to(lost_man.global_position)
	var k: float = clampf(1.0 - (d - 2.4) / 5.5, 0.0, 1.0)
	lost_man.set_lit(maxf(0.22, k))
	if hold_t > 0.0:
		hold_t -= dt
		if d < 3.4:
			hold_progress += dt
			if hold_progress > 1.25:
				_finish_m1()
				return
		else:
			hold_t = 0.0
			hold_progress = 0.0
			player.light_target = 0.0
	if p.z < 4.0:
		missed["m1"] = true


func _finish_m1() -> void:
	done["m1"] = true
	hold_t = 0.0
	hold_progress = 0.0
	player.light_target = 0.0
	lost_man.set_lit(1.0)
	lost_man.set_lamp(true)
	lost_man.follow = player
	lost_man.follow_dist = 3.4
	light_level = 1.9
	light_radius = 12.0
	player.set_light(light_level, light_radius)
	_gain()


# --- mission 2: the fallen load ---------------------------------------------

func _build_m2() -> void:
	porter = _npc({
		"pose": "sit", "skin": Color(0.52, 0.38, 0.28),
		"cloth": Color(0.44, 0.37, 0.27), "dark": Color(0.32, 0.27, 0.21),
		"hair": Color(0.16, 0.13, 0.11), "speed": 1.7,
	})
	porter.position = world.road_point(Z_M2, -3.0)

	sack = Props.sack()
	sack.position = world.road_point(Z_M2, -1.7)
	add_child(sack)


func _tick_m2(dt: float) -> void:
	if carrying:
		player.speed_mul = 0.55
		if player.global_position.distance_to(gate_door.global_position) < 4.6:
			_finish_m2()
	elif not done["m2"]:
		if player.position.z < -3.0:
			missed["m2"] = true
	if push_t > 0.0 and not gate_open:
		push_t += dt
		if push_t > 1.5:
			push_t = 0.0
			_open_gate()


func _pick_sack() -> void:
	carrying = true
	sack.reparent(player.carry_anchor, false)
	sack.position = Vector3(0.0, -0.06, 0.0)
	sack.rotation = Vector3(-0.10, 0.0, 0.0)
	sack.scale = Vector3(0.92, 0.98, 0.92)
	player.carrying = true
	player.speed_mul = 0.55
	porter.pose = "stand"
	porter.avatar.position.y = 0.0
	porter.walk_to(world.road_point(Z_VILLAGE + 2.0, -1.0))


func _finish_m2() -> void:
	carrying = false
	player.carrying = false
	player.speed_mul = 1.0
	sack.visible = false
	done["m2"] = true
	_open_gate()
	porter.walk_to(world.road_point(Z_VILLAGE - 3.0, 2.4))
	_gain()


# --- the village gate -------------------------------------------------------

func _build_village() -> void:
	village = Node3D.new()
	add_child(village)
	var g: Vector3 = world.road_point(Z_VILLAGE, 0.0)
	var arch: Node3D = Props.gate_arch(4.6, 3.5)
	arch.position = g
	village.add_child(arch)
	gate_door = Props.wooden_door(3.7, 3.2)
	gate_door.position = g
	village.add_child(gate_door)
	for i in 2:
		var h: Node3D = Props.house(5.0 + float(i) * 0.8, 3.1, 4.0)
		var hp: Vector3 = world.road_point(Z_VILLAGE - 1.5 + float(i) * 3.0, 6.5 + float(i) * 2.0)
		h.position = hp
		h.rotation.y = -0.35 + float(i) * 0.2
		village.add_child(h)


func _open_gate() -> void:
	if gate_open:
		return
	gate_open = true
	var tw := create_tween()
	tw.tween_property(gate_door, "position:x", gate_door.position.x + 3.9, 1.3)


# --- mission 3: the two doors ----------------------------------------------

func _build_m3() -> void:
	var w: Vector3 = world.road_point(Z_M3, 0.0)
	wall = Props.door_wall(1.9)
	wall.position = w
	add_child(wall)
	var c1: float = float(wall.get_meta("c1"))
	var c2: float = float(wall.get_meta("c2"))

	# the one that looks open: light pours through, a pane stops you
	fake_slab = Props.stone_slab(2.0, 4.5, 0.05)
	fake_slab.position = Vector3(w.x + c1, w.y, w.z)
	add_child(fake_slab)
	# a warm lit yard behind it, so the opening looks inviting from far away
	var yard := Node3D.new()
	var floor_mi: MeshInstance3D = Props.box(Vector3(3.0, 0.2, 3.4), Vector3(0.0, 0.0, 0.0), Props.mat(Color(0.62, 0.55, 0.40)))
	yard.add_child(floor_mi)
	var back: MeshInstance3D = Props.box(Vector3(3.4, 3.2, 0.3), Vector3(0.0, 1.6, -3.0), Props.mat(Color(0.72, 0.62, 0.44)))
	yard.add_child(back)
	var lamp: MeshInstance3D = Props.sph(0.16, Vector3(0.0, 2.2, -2.2), Props.glow_mat(Color(1.0, 0.88, 0.60), 3.4), 8)
	yard.add_child(lamp)
	var fl := OmniLight3D.new()
	fl.light_color = Color(1.0, 0.86, 0.62)
	fl.light_energy = 2.6
	fl.omni_range = 8.0
	fl.shadow_enabled = false
	fl.position = Vector3(0.0, 2.0, -1.8)
	yard.add_child(fl)
	yard.position = Vector3(w.x + c1, w.y, w.z)
	add_child(yard)

	# the one that looks shut: a stone door that gives way up close
	real_slab = Props.stone_slab(2.0, 4.5, 1.0)
	real_slab.position = Vector3(w.x + c2, w.y, w.z)
	add_child(real_slab)

	for i in 6:
		var f: MeshInstance3D = Props.fog_ball(2.4 + float(i % 3) * 0.6, 0.09)
		var fz: float = Z_M3 + 5.4 - float(i) * 1.5
		var side := -1.0 if i % 2 == 0 else 1.0
		var fx: float = world.path_x(fz) + side * 2.6
		f.position = Vector3(fx, world.height_at(fx, fz) + 1.2, fz)
		f.set_meta("mat", f.material_override)
		f.set_meta("alpha", 0.13)
		add_child(f)
		fogs.append(f)


func _tick_m3(dt: float) -> void:
	if done["m3"]:
		return
	var p: Vector3 = player.global_position
	var rd: float = p.distance_to(real_slab.global_position + Vector3(0, 1.0, 0))
	var fade: float = clampf((rd - 2.2) / 6.0, 0.0, 1.0)
	for f in fogs:
		var m: StandardMaterial3D = f.get_meta("mat")
		var near: float = player.global_position.distance_to(f.global_position)
		var inside: float = clampf((near - 1.2) / 2.2, 0.0, 1.0)
		m.albedo_color.a = lerpf(0.02, 0.09, fade) * inside
	if rd < 2.6:
		(real_slab.get_meta("mat") as StandardMaterial3D).albedo_color.a = 0.14
		_set_slab_solid(real_slab, false)
	if push_cd > 0.0:
		push_cd -= dt
	if push_cd <= 0.0 and p.distance_to(fake_slab.global_position + Vector3(0, 1.0, 0)) < 1.7:
		_push_back()
	if p.z < Z_M3 - 2.2:
		done["m3"] = true
		for f in fogs:
			f.visible = false
		_gain()


func _set_slab_solid(slab: Node3D, on: bool) -> void:
	for c in slab.get_children():
		if c is StaticBody3D:
			var b := c as StaticBody3D
			for cc in b.get_children():
				if cc is CollisionShape3D:
					(cc as CollisionShape3D).disabled = not on


func _push_back() -> void:
	push_cd = 1.7
	var back := Vector3(0.0, 0.0, 2.4)
	player.global_position += back
	player.velocity = Vector3.ZERO
	_spawn_puff(fake_slab.global_position + Vector3(0, 1.2, 1.4), 1.6)


func _spawn_puff(at: Vector3, r: float) -> void:
	var f: MeshInstance3D = Props.fog_ball(r, 0.5)
	f.position = at
	add_child(f)
	puffs.append({"node": f, "life": 0.0})


# --- mission 4: two skins, three thirsty ------------------------------------

func _build_m4() -> void:
	var w: Vector3 = world.road_point(Z_M4, 5.2)
	well = Props.well()
	well.position = w
	add_child(well)

	# the three of them sit along the roadside facing the path, spread out in a
	# row and in different poses so all three read from the road at once
	var specs := [
		{"dx": -3.6, "dz": -1.6, "pose": "sit", "skin": Color(0.66, 0.48, 0.34), "cloth": Color(0.34, 0.40, 0.44)},
		{"dx": -1.2, "dz": 1.4, "pose": "stand", "skin": Color(0.52, 0.36, 0.26), "cloth": Color(0.46, 0.40, 0.30)},
		{"dx": 3.2, "dz": -0.2, "pose": "sit", "skin": Color(0.72, 0.56, 0.42), "cloth": Color(0.40, 0.34, 0.42)},
	]
	for i in specs.size():
		var sp: Dictionary = specs[i]
		var n: Node3D = _npc({
			"pose": sp["pose"], "skin": sp["skin"], "cloth": sp["cloth"],
			"dark": (sp["cloth"] as Color).darkened(0.25), "speed": 1.6,
		})
		var pos: Vector3 = world.road_point(Z_M4 + float(sp["dz"]), float(sp["dx"]))
		n.position = pos
		n.rotation.y = PI * 0.92 + float(i) * 0.2
		travelers.append(n)

	# two full skins hanging on the belt, one on each hip, so the player can see
	# how many he still carries
	for i in 2:
		var s: Node3D = Props.waterskin()
		s.scale = Vector3(1.05, 1.05, 1.05)
		s.position = Vector3(-0.50 + float(i) * 1.00, 1.86, 0.32)
		s.rotation = Vector3(0.0, 0.0, deg_to_rad(16.0) * (1.0 - float(i) * 2.0))
		player.avatar.add_child(s)
		belt_skins.append(s)


func _nearest_traveler(r: float) -> int:
	var best := -1
	var bd := r
	for i in travelers.size():
		if watered.has(i):
			continue
		var d: float = player.global_position.distance_to(travelers[i].global_position)
		if d < bd:
			bd = d
			best = i
	return best


func _tick_m4(dt: float) -> void:
	if done["m4"]:
		return
	if player.position.z < -32.0:
		missed["m4"] = true


func _give_water() -> void:
	var i: int = _nearest_traveler(2.8)
	if i < 0 or skins <= 0:
		return
	skins -= 1
	if belt_skins.size() > 0:
		var s: Node3D = belt_skins.pop_back()
		# the skin leaves the belt in front of the player's eyes, so what is left
		# on the belt always matches how many he can still hand over
		var tw := create_tween()
		tw.set_parallel(true)
		tw.tween_property(s, "position", s.position + Vector3(0.0, 0.55, 0.25), 0.40)
		tw.tween_property(s, "scale", Vector3(0.05, 0.05, 0.05), 0.40)
		tw.chain().tween_callback(func() -> void: s.visible = false)
	var tr: Node3D = travelers[i]
	tr.hold(Props.waterskin())
	watered.append(i)
	if skins == 0 and not done["m4"]:
		done["m4"] = true
		_gain()


# --- mission 5: the light is running out ------------------------------------

func _build_m5() -> void:
	# a woman pinned under a fallen beam
	var wp: Vector3 = world.road_point(Z_M5, -4.6)
	woman = _npc({
		"pose": "lie", "skin": Color(0.70, 0.55, 0.44),
		"cloth": Color(0.44, 0.30, 0.34), "dark": Color(0.34, 0.24, 0.27),
		"hair": Color(0.30, 0.26, 0.24), "speed": 1.5,
	})
	woman.position = wp
	woman.rotation.y = 0.5

	beam_node = Props.beam(3.6)
	beam_node.position = wp + Vector3(0.0, 1.05, 0.0)
	beam_node.rotation.y = 0.35
	add_child(beam_node)

	# the pool sits in the basin, a hand's depth above its floor
	water = Props.water_plane(7.5, 12.0)
	var wm: MeshInstance3D = water.get_meta("mesh")
	var pool_x: float = world.path_x(Z_M5) + 7.6
	var water_y: float = world.height_at(pool_x, Z_M5) + 0.35
	wm.position = Vector3(pool_x, water_y, Z_M5)
	add_child(water)
	water_level = wm.position.y

	# a child on a rock standing in the water
	var cp: Vector3 = world.road_point(Z_M5 + 0.6, 7.6)
	var rock_top: float = water_y + 0.55
	var rock: MeshInstance3D = Props.cyl(0.95, 1.25, 1.6, Vector3(cp.x, rock_top - 0.80, cp.z), Props.mat(Color(0.36, 0.35, 0.32)), 9)
	add_child(rock)
	child = _npc({
		"pose": "sit", "skin": Color(0.74, 0.58, 0.45),
		"cloth": Color(0.40, 0.48, 0.52), "dark": Color(0.30, 0.36, 0.40),
		"hair": Color(0.20, 0.16, 0.14), "speed": 2.0,
	})
	child.ground_lock = true
	child.position = Vector3(cp.x, rock_top, cp.z)


func _tick_m5(dt: float) -> void:
	var p: Vector3 = player.global_position
	if not light_dying and p.z < -32.0:
		light_dying = true
	if light_dying and rescued < 0:
		light_timer += dt
		var k: float = clampf(light_timer / 55.0, 0.0, 1.0)
		player.set_light(lerpf(light_level, 0.45, k), lerpf(light_radius, 4.5, k))
	if water != null and rescued != 1:
		var wm: MeshInstance3D = water.get_meta("mesh")
		wm.position.y = minf(wm.position.y + dt * 0.035, water_level + 1.9)
		if child != null and wm.position.y > water_level + 0.75:
			child.position.y -= dt * 0.35
	if rescued >= 0 and not done["m5"]:
		done["m5"] = true
		player.can_run = true
		_gain()


func _rescue(which: int) -> void:
	if rescued >= 0:
		return
	rescued = which
	if which == 0:
		woman.pose = "stand"
		woman.avatar.rotation.z = 0.0
		woman.avatar.position.y = 0.0
		woman.rotation.y = 0.0
		var tw := create_tween()
		tw.tween_property(beam_node, "rotation:z", 1.1, 0.9)
		tw.parallel().tween_property(beam_node, "position:y", beam_node.position.y - 0.35, 0.9)
		woman.follow = player
		woman.follow_dist = 2.8
	else:
		child.pose = "stand"
		child.avatar.position.y = 0.0
		child.walk_to(world.road_point(Z_M5 - 0.5, 2.0))
		child.follow = player
		child.follow_dist = 2.8


# --- the dark pass ----------------------------------------------------------

func _build_pass() -> void:
	# boulders piled along both sides of the narrow pass, not flat walls
	var rng := RandomNumberGenerator.new()
	rng.seed = 9917
	var rock_a := Props.mat(Color(0.34, 0.33, 0.31))
	var rock_b := Props.mat(Color(0.29, 0.28, 0.26))
	for i in 4:
		var z: float = Z_PASS - 3.0 + float(i) * 2.2
		var x: float = world.path_x(z)
		for side in [-1.0, 1.0]:
			var bx: float = x + 7.2 * side
			for k in 5:
				var ox: float = rng.randf_range(-1.5, 1.5)
				var oz: float = rng.randf_range(-2.2, 2.2)
				var r: float = rng.randf_range(0.9, 1.9)
				var h: float = rng.randf_range(2.0, 4.6)
				var base: float = world.height_at(bx + ox, z + oz)
				var rock: MeshInstance3D = Props.sph(r, Vector3(bx + ox, base + h * 0.42, z + oz), rock_a if k % 2 == 0 else rock_b, 9)
				rock.scale = Vector3(1.05, h / (r * 2.0), 0.95)
				rock.rotation = Vector3(rng.randf_range(-0.18, 0.18), rng.randf_range(0.0, TAU), rng.randf_range(-0.18, 0.18))
				add_child(rock)
				# a couple of fallen stones at the foot of each pile
				if k < 2:
					var s2: float = rng.randf_range(0.3, 0.6)
					var st: MeshInstance3D = Props.sph(s2, Vector3(bx + ox + rng.randf_range(-1.4, 1.4), base + s2 * 0.6, z + oz + rng.randf_range(-1.4, 1.4)), rock_b, 7)
					st.scale = Vector3(1.2, 0.8, 1.1)
					add_child(st)
		var fog: MeshInstance3D = Props.box(Vector3(9.5, 6.4, 4.2), Vector3(x, world.height_at(x, z) + 2.6, z), Props.alpha_mat(Color(0.05, 0.05, 0.07), 0.52))
		fog.set_meta("mat", fog.material_override)
		add_child(fog)
		pass_fogs.append(fog)


func _tick_pass(dt: float) -> void:
	var target := 0.06 if done["m1"] else 0.52
	for f in pass_fogs:
		var m: StandardMaterial3D = f.get_meta("mat")
		m.albedo_color.a = lerpf(m.albedo_color.a, target, clampf(1.4 * dt, 0.0, 1.0))


# --- the goal ---------------------------------------------------------------

func _build_goal() -> void:
	var g: Vector3 = world.road_point(Z_GOAL, 0.0)
	tree = Props.goal_tree()
	tree.position = g
	add_child(tree)


func _tick_goal(dt: float) -> void:
	if ended:
		return
	if player.position.z < Z_GOAL + 2.0:
		ended = true
		var kept: int = strength
		var line := _text("ending", "خمس نقاط قوة. الطريق لسه مفتوح.")
		if kept < 5:
			line = str(kept) + " نقاط قوة. الطريق لسه مفتوح."
		hud.show_final(line)
		var lt: OmniLight3D = tree.get_meta("light")
		if lt != null:
			var tw := create_tween()
			tw.tween_property(lt, "light_energy", 6.0, 1.6)


# --- shared -----------------------------------------------------------------

func _gain() -> void:
	strength += 1
	hud.set_points(strength)


func _reach() -> String:
	var p: Vector3 = player.global_position
	if not done["m1"] and lost_man != null and p.distance_to(lost_man.global_position) < 3.4:
		return "m1"
	if not done["m2"] and not carrying and sack != null and sack.visible and p.distance_to(sack.global_position) < 3.0:
		return "sack"
	if not gate_open and p.distance_to(gate_door.global_position) < 4.2:
		return "gate"
	if not done["m3"] and real_slab != null and p.distance_to(real_slab.global_position + Vector3(0, 1.0, 0)) < 2.9:
		return "door"
	if not done["m4"] and skins > 0 and _nearest_traveler(2.8) >= 0:
		return "water"
	if not done["m5"] and rescued < 0:
		if woman != null and p.distance_to(woman.global_position) < 3.2:
			return "woman"
		if child != null and p.distance_to(child.global_position) < 3.4:
			return "child"
	return ""


func _on_action() -> void:
	if ended:
		return
	var r := _reach()
	match r:
		"m1":
			hold_t = 1.7
			hold_progress = 0.0
			player.light_target = 1.0
		"sack":
			_pick_sack()
		"gate":
			push_t = 0.01
		"door":
			pass
		"water":
			_give_water()
		"woman":
			_rescue(0)
		"child":
			_rescue(1)


func _process(dt: float) -> void:
	t += dt
	_tick_m1(dt)
	_tick_m2(dt)
	_tick_m3(dt)
	_tick_m4(dt)
	_tick_m5(dt)
	_tick_pass(dt)
	_tick_goal(dt)
	hud.set_action_ready(_reach() != "")

	for i in range(puffs.size() - 1, -1, -1):
		var pf: Dictionary = puffs[i]
		pf["life"] = float(pf["life"]) + dt
		var node: MeshInstance3D = pf["node"]
		var m: StandardMaterial3D = node.material_override
		m.albedo_color.a = maxf(0.0, 0.5 - float(pf["life"]) * 0.35)
		node.scale = Vector3.ONE * (1.0 + float(pf["life"]) * 0.6)
		if float(pf["life"]) > 1.5:
			node.queue_free()
			puffs.remove_at(i)

	if player != null and player.position.y < -12.0:
		var s: Vector3 = world.road_point(19.0)
		player.position = Vector3(s.x, s.y + 1.1, s.z)
		player.velocity = Vector3.ZERO
