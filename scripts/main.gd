extends Node3D

const WorldScript = preload("res://scripts/world.gd")
const PlayerScript = preload("res://scripts/player.gd")
const HudScript = preload("res://scripts/hud.gd")

const FALLBACK := {
	"game": {"title": "مَسار", "subtitle": "المرحلة الأولى", "intro": "امشِ نحو الحجر المتوهج."},
	"stations": [{
		"id": "gully_stone",
		"title": "حجر الاختيار",
		"situation": "أمامك وادٍ يفصل بينك وبين شجرة الضوء. الحجر المتوهج يهمس: «الجسر لا يُبنى بالعجلة».",
		"prompt": "ماذا تفعل؟",
		"choices": [
			{"id": "jump", "text": "تقفز فورًا", "correct": false, "outcome": "تنزلق قدمك على الحافة المبللة وترجع إلى مكانك."},
			{"id": "examine", "text": "تتوقف وتفحص الحافة أولًا", "correct": true, "outcome": "تجد حجرًا ثابتًا وتخطو عليه بثبات، ويظهر جسر من الضوء."}
		],
		"unlock": {"id": "light_bridge", "message": "انفتح جسر الضوء", "detail": "المهارة الجديدة: التأنّي."},
		"retry": "حاول مرة أخرى."
	}],
	"ending": {"title": "نهاية المرحلة الأولى", "text": "عبرت الوادي."}
}

var world: Node3D
var player: CharacterBody3D
var hud: CanvasLayer
var data: Dictionary = {}
var station: Dictionary = {}
var stations_data: Array = []
var station_nodes: Array = []
var solved_flags: Array = []
var active := 0
var solved := false
var busy := false
var reached_end := false
var station_root: Node3D
var ring: MeshInstance3D
var crystal: MeshInstance3D
var bridge: Node3D
var bridge_mat: StandardMaterial3D
var bridge_col: CollisionShape3D
var goal_tree: Node3D
var goal_mats: Array = []
var station_z: Array = []
var last_stage := 0
const STAGE_NUM := ["١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩", "١٠"]
var t := 0.0


func _ready() -> void:
	world = WorldScript.new()
	world.name = "World"
	add_child(world)

	player = PlayerScript.new()
	player.name = "Player"
	add_child(player)
	var start_y: float = world.height_at(0.0, 16.0)
	player.position = Vector3(0.0, start_y + 1.1, 16.0)

	hud = HudScript.new()
	hud.name = "Hud"
	add_child(hud)
	hud.setup(player)
	hud.choice_made.connect(_on_choice)
	hud.continue_pressed.connect(_on_continue)

	_build_stations()
	_build_bridge()
	_build_goal()
	_load_data()


func _process(dt: float) -> void:
	t += dt
	if ring != null:
		ring.rotation.y += dt * 0.6
	if crystal != null:
		crystal.position.y = 1.55 + sin(t * 1.4) * 0.12
		crystal.rotation.y += dt * 0.9
	if player != null and not busy:
		for i in station_nodes.size():
			if bool(solved_flags[i]):
				continue
			var nd: Dictionary = station_nodes[i]
			var root: Node3D = nd["root"]
			var d: float = player.global_position.distance_to(root.global_position + Vector3(0.0, 1.0, 0.0))
			if d < 2.6:
				_open_station(i)
				break
	if player != null and player.position.y < -6.0:
		player.position = Vector3(0.0, world.height_at(0.0, 16.0) + 1.1, 16.0)
		player.velocity = Vector3.ZERO
		hud.show_hint("سقطت في الوادي. رجعت إلى البداية.", 3.0)
	if player != null and solved and not reached_end and player.position.z < -33.0:
		reached_end = true
		player.enabled = false
		var end_txt := "عبرت الوادي. أول مهارة حقيقية صارت معك."
		var end_title := "نهاية المرحلة الأولى"
		var e: Dictionary = data.get("ending", {})
		if not e.is_empty():
			end_title = str(e.get("title", end_title))
			end_txt = str(e.get("text", end_txt))
		hud.show_message(end_title, end_txt, "إغلاق")


func _load_data() -> void:
	if FileAccess.file_exists("user://trainings.json"):
		var local = JSON.parse_string(FileAccess.get_file_as_string("user://trainings.json"))
		if local is Dictionary:
			_apply_data(local)
			return
	if not OS.has_feature("web"):
		if FileAccess.file_exists("res://data/trainings.json"):
			var txt := FileAccess.get_file_as_string("res://data/trainings.json")
			var parsed = JSON.parse_string(txt)
			if parsed is Dictionary:
				_apply_data(parsed)
				return
		_apply_data(FALLBACK)
		return
	var url := "trainings.json"
	var base = JavaScriptBridge.eval("document.baseURI", true)
	if base != null:
		url = str(base) + "trainings.json?t=" + str(int(Time.get_unix_time_from_system()))
	var req := HTTPRequest.new()
	req.timeout = 8.0
	add_child(req)
	req.request_completed.connect(_on_data)
	var err := req.request(url, [], HTTPClient.METHOD_GET, "")
	if err != OK:
		_apply_data(FALLBACK)


func _on_data(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result == 0 and code == 200:
		var parsed = JSON.parse_string(body.get_string_from_utf8())
		if parsed is Dictionary:
			_apply_data(parsed)
			return
	_apply_data(FALLBACK)


func _apply_data(d: Dictionary) -> void:
	data = d
	var stations: Array = d.get("stations", [])
	stations_data = stations
	if stations.size() > 0:
		station = stations[0]
	_rebuild_stations()
	if station_nodes.size() > 0:
		var nd0: Dictionary = station_nodes[0]
		var r0: MeshInstance3D = nd0["ring"]
		r0.visible = true
	var g: Dictionary = d.get("game", {})
	var intro := str(g.get("intro", ""))
	if intro != "":
		hud.show_intro(intro)
	hud.show_hint("اسحب على الشاشة للنظر · العصا للحركة · اقترب من الحجر المتوهج", 7.0)


func _build_stations() -> void:
	station_z.clear()
	for i in stations_data.size():
		var sd: Dictionary = stations_data[i]
		station_z.append(float(sd.get("z", 13.0 - float(i) * 3.3)))
	for i in station_z.size():
		_build_one_station(i)


func _rebuild_stations() -> void:
	for nd in station_nodes:
		var r: Node3D = nd["root"]
		if r != null and is_instance_valid(r):
			remove_child(r)
			r.queue_free()
	station_nodes.clear()
	solved_flags.clear()
	active = 0
	solved = false
	last_stage = 0
	_build_stations()


func _build_one_station(idx: int) -> void:
	var z: float = float(station_z[idx])
	var x: float = float(stations_data[idx].get("x", 0.0))
	var y: float = world.height_at(x, z)
	station_root = Node3D.new()
	station_root.position = Vector3(x, y, z)
	add_child(station_root)

	var ped := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.6
	cm.bottom_radius = 0.85
	cm.height = 1.0
	cm.radial_segments = 8
	cm.rings = 1
	ped.mesh = cm
	ped.position.y = 0.5
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color(0.56, 0.57, 0.6)
	pm.roughness = 0.9
	ped.material_override = pm
	station_root.add_child(ped)

	crystal = MeshInstance3D.new()
	var pr := PrismMesh.new()
	pr.size = Vector3(0.42, 0.8, 0.42)
	crystal.mesh = pr
	crystal.position.y = 1.55
	var cxm := StandardMaterial3D.new()
	cxm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cxm.albedo_color = Color(0.7, 0.97, 1.0)
	cxm.emission_enabled = true
	cxm.emission = Color(0.55, 0.92, 1.0)
	cxm.emission_energy_multiplier = 2.6
	crystal.material_override = cxm
	station_root.add_child(crystal)

	ring = MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 1.75
	tm.outer_radius = 1.9
	tm.rings = 28
	tm.ring_segments = 6
	ring.mesh = tm
	ring.position.y = 0.07
	var rm := StandardMaterial3D.new()
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rm.albedo_color = Color(0.6, 0.95, 1.0, 0.8)
	rm.emission_enabled = true
	rm.emission = Color(0.5, 0.9, 1.0)
	rm.emission_energy_multiplier = 2.2
	ring.material_override = rm
	station_root.add_child(ring)
	station_nodes.append({"root": station_root, "ring": ring, "crystal": crystal})
	solved_flags.append(false)
	if idx > 0:
		ring.visible = false
		cxm.emission_energy_multiplier = 0.35


func _open_station(idx: int) -> void:
	if idx < 0 or idx >= stations_data.size():
		return
	active = idx
	station = stations_data[idx]
	if station.is_empty():
		return
	var st := int(station.get("stage", 1))
	if st != last_stage:
		last_stage = st
		var idx_txt: int = clampi(st - 1, 0, STAGE_NUM.size() - 1)
		hud.show_banner("المرحلة %s: %s" % [STAGE_NUM[idx_txt], str(station.get("stage_title", ""))])
	busy = true
	player.enabled = false
	player.input_dir = Vector2.ZERO
	hud.show_situation(station)


func _on_choice(i: int) -> void:
	var choices: Array = station.get("choices", [])
	if i < 0 or i >= choices.size():
		return
	var ch: Dictionary = choices[i]
	var correct := bool(ch.get("correct", false))
	if correct and not bool(solved_flags[active]):
		solved_flags[active] = true
		_light_station(active)
		var u: Dictionary = station.get("unlock", {})
		if str(u.get("message", "")) != "":
			hud.show_banner(str(u.get("message", "")))
		if bool(u.get("bridge", false)):
			_open_bridge()
		if active >= stations_data.size() - 1:
			solved = true
			_finish()
		else:
			_advance(active + 1)
	hud.show_outcome(ch, station, correct)


func _light_station(idx: int) -> void:
	if idx < 0 or idx >= station_nodes.size():
		return
	var nd: Dictionary = station_nodes[idx]
	var cr: MeshInstance3D = nd["crystal"]
	if cr != null and cr.material_override != null:
		var m: StandardMaterial3D = cr.material_override
		var tw := create_tween()
		tw.tween_property(m, "emission_energy_multiplier", 4.5, 0.8)


func _advance(idx: int) -> void:
	if idx >= station_nodes.size():
		return
	var nd: Dictionary = station_nodes[idx]
	var r: MeshInstance3D = nd["ring"]
	r.visible = true
	var cr: MeshInstance3D = nd["crystal"]
	if cr != null and cr.material_override != null:
		var m: StandardMaterial3D = cr.material_override
		var tw := create_tween()
		tw.tween_property(m, "emission_energy_multiplier", 2.6, 1.0)


func _on_continue() -> void:
	hud.hide_panel()
	busy = false
	player.enabled = true


func _open_bridge() -> void:
	if bridge != null:
		bridge.visible = true
		if bridge_col != null:
			bridge_col.disabled = false
		var tw := create_tween()
		tw.tween_property(bridge_mat, "albedo_color:a", 0.72, 1.2)
		tw.parallel().tween_property(bridge_mat, "emission_energy_multiplier", 1.3, 1.2)


func _finish() -> void:
	var u: Dictionary = station.get("unlock", {})
	var detail := str(u.get("detail", ""))
	for m in goal_mats:
		var mat: StandardMaterial3D = m
		var tw2 := create_tween()
		tw2.tween_property(mat, "emission_energy_multiplier", 3.2, 1.6)
	player.speed = 5.2
	if detail != "":
		hud.show_hint(detail, 5.0)


func _build_bridge() -> void:
	var z0 := -5.0
	var z1 := -19.0
	var y0: float = world.height_at(0.0, z0) + 0.05
	var y1: float = world.height_at(0.0, z1) + 0.05
	var mid_z: float = (z0 + z1) * 0.5
	var length: float = absf(z1 - z0)
	var dy: float = y1 - y0
	var pitch: float = asin(clampf(dy / length, -0.9, 0.9))
	var mid_y: float = (y0 + y1) * 0.5

	bridge = Node3D.new()
	bridge.visible = false
	add_child(bridge)

	bridge_mat = StandardMaterial3D.new()
	bridge_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bridge_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bridge_mat.albedo_color = Color(0.55, 0.90, 1.0, 0.0)
	bridge_mat.emission_enabled = true
	bridge_mat.emission = Color(0.5, 0.9, 1.0)
	bridge_mat.emission_energy_multiplier = 0.3

	var deck := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2.8, 0.22, length)
	deck.mesh = bm
	deck.position = Vector3(0.0, mid_y, mid_z)
	deck.rotation.x = pitch
	deck.material_override = bridge_mat
	bridge.add_child(deck)

	for k in 11:
		var plank := MeshInstance3D.new()
		var pm2 := BoxMesh.new()
		pm2.size = Vector3(3.0, 0.3, 0.26)
		plank.mesh = pm2
		var f: float = float(k) / 10.0
		var fz: float = lerpf(z0 - 0.3, z1 + 0.3, f)
		var fy: float = lerpf(y0, y1, f) + 0.14
		plank.position = Vector3(0.0, fy, fz)
		plank.material_override = bridge_mat
		bridge.add_child(plank)

	for side in [-1.0, 1.0]:
		var rail := MeshInstance3D.new()
		var rm2 := BoxMesh.new()
		rm2.size = Vector3(0.1, 0.45, length)
		rail.mesh = rm2
		rail.position = Vector3(side * 1.32, mid_y + 0.36, mid_z)
		rail.rotation.x = pitch
		rail.material_override = bridge_mat
		bridge.add_child(rail)

	var body := StaticBody3D.new()
	bridge_col = CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.8, 0.5, length)
	bridge_col.shape = shape
	bridge_col.position = Vector3(0.0, mid_y - 0.12, mid_z)
	bridge_col.rotation.x = pitch
	bridge_col.disabled = true
	body.add_child(bridge_col)
	bridge.add_child(body)


func _build_goal() -> void:
	var gx := 0.0
	var gz := -36.0
	var gy: float = world.height_at(gx, gz)
	goal_tree = Node3D.new()
	goal_tree.position = Vector3(gx, gy, gz)
	add_child(goal_tree)

	var trunk := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.3
	cm.bottom_radius = 0.55
	cm.height = 5.5
	cm.radial_segments = 8
	cm.rings = 1
	trunk.mesh = cm
	trunk.position.y = 2.75
	var tm2 := StandardMaterial3D.new()
	tm2.albedo_color = Color(0.33, 0.26, 0.22)
	trunk.material_override = tm2
	goal_tree.add_child(trunk)

	for k in 3:
		var blob := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radial_segments = 10
		sm.rings = 6
		var r := 2.6 - float(k) * 0.6
		sm.radius = r
		sm.height = r * 1.4
		blob.mesh = sm
		blob.position.y = 5.0 + float(k) * 1.1
		var gm := StandardMaterial3D.new()
		gm.albedo_color = Color(0.55, 0.80, 0.55)
		gm.emission_enabled = true
		gm.emission = Color(0.55, 0.90, 0.80)
		gm.emission_energy_multiplier = 0.25
		blob.material_override = gm
		goal_mats.append(gm)
		goal_tree.add_child(blob)
