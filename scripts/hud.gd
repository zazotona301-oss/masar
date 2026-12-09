extends CanvasLayer

signal action_pressed

var player: Node = null
var theme_res: Theme
var joy_layer: Control
var joy_active := false
var joy_id := -1
var joy_origin := Vector2.ZERO
var joy_pos := Vector2.ZERO
var joy_radius := 118.0
var look_id := -1
var intro_lbl: Label
var hint_lbl: Label
var orbs: Control
var action_btn: Control
var action_glow := 0.0
var action_glow_target := 0.0
var points := 0
var points_flash := 0.0
var ui_ready := false
var t := 0.0
var final_lbl: Label


func setup(p: Node) -> void:
	player = p
	_build_theme()
	_build_joystick()
	_build_texts()
	_build_orbs()
	_build_action()
	ui_ready = true


func _build_theme() -> void:
	theme_res = Theme.new()
	var f = load("res://assets/fonts/Cairo.ttf")
	if f != null:
		theme_res.default_font = f
	theme_res.default_font_size = 24


func _build_joystick() -> void:
	joy_layer = Control.new()
	joy_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	joy_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(joy_layer)
	joy_layer.draw.connect(_draw_joystick)


func _draw_joystick() -> void:
	if not joy_active:
		return
	joy_layer.draw_circle(joy_origin, joy_radius, Color(1, 1, 1, 0.08))
	joy_layer.draw_circle(joy_origin, joy_radius, Color(1, 1, 1, 0.22), false, 2.0)
	joy_layer.draw_circle(joy_pos, 44.0, Color(0.72, 0.95, 1.0, 0.30))
	joy_layer.draw_circle(joy_pos, 44.0, Color(0.85, 0.98, 1.0, 0.65), false, 2.0)


func _build_texts() -> void:
	intro_lbl = Label.new()
	intro_lbl.theme = theme_res
	intro_lbl.text = ""
	intro_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro_lbl.add_theme_font_size_override("font_size", 42)
	intro_lbl.add_theme_color_override("font_color", Color(1, 1, 1))
	intro_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.07, 0.11, 0.92))
	intro_lbl.add_theme_constant_override("outline_size", 16)
	intro_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	intro_lbl.add_theme_constant_override("shadow_offset_y", 3)
	intro_lbl.add_theme_constant_override("shadow_outline_size", 8)
	intro_lbl.set_anchors_preset(Control.PRESET_CENTER_TOP)
	intro_lbl.offset_left = -420.0
	intro_lbl.offset_right = 420.0
	intro_lbl.offset_top = 120.0
	intro_lbl.offset_bottom = 200.0
	intro_lbl.modulate = Color(1, 1, 1, 0)
	add_child(intro_lbl)

	hint_lbl = Label.new()
	hint_lbl.theme = theme_res
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_lbl.add_theme_font_size_override("font_size", 26)
	hint_lbl.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	hint_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.07, 0.11, 0.92))
	hint_lbl.add_theme_constant_override("outline_size", 12)
	hint_lbl.set_anchors_preset(Control.PRESET_CENTER_TOP)
	hint_lbl.offset_left = -560.0
	hint_lbl.offset_right = 560.0
	hint_lbl.offset_top = 214.0
	hint_lbl.offset_bottom = 260.0
	hint_lbl.modulate = Color(1, 1, 1, 0)
	add_child(hint_lbl)

	final_lbl = Label.new()
	final_lbl.theme = theme_res
	final_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	final_lbl.add_theme_font_size_override("font_size", 40)
	final_lbl.add_theme_color_override("font_color", Color(0.86, 1.0, 0.94))
	final_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.06, 0.09, 0.92))
	final_lbl.add_theme_constant_override("outline_size", 16)
	final_lbl.set_anchors_preset(Control.PRESET_CENTER_TOP)
	final_lbl.offset_left = -420.0
	final_lbl.offset_right = 420.0
	final_lbl.offset_top = 150.0
	final_lbl.offset_bottom = 230.0
	final_lbl.modulate = Color(1, 1, 1, 0)
	add_child(final_lbl)


func _build_orbs() -> void:
	orbs = Control.new()
	orbs.set_anchors_preset(Control.PRESET_CENTER_TOP)
	orbs.offset_left = -170.0
	orbs.offset_right = 170.0
	orbs.offset_top = 40.0
	orbs.offset_bottom = 110.0
	orbs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(orbs)
	orbs.draw.connect(_draw_orbs)


func _draw_orbs() -> void:
	var n := 5
	var gap := 52.0
	var x0 := 170.0 - (float(n) - 1.0) * gap * 0.5
	for i in n:
		var c := Vector2(x0 + float(i) * gap, 34.0)
		if i < points:
			var r := 13.0 + points_flash * 4.0
			orbs.draw_circle(c, r + 5.0, Color(0.72, 1.0, 0.86, 0.20 + points_flash * 0.3))
			orbs.draw_circle(c, r, Color(0.80, 1.0, 0.90, 0.95))
		else:
			orbs.draw_circle(c, 11.0, Color(1, 1, 1, 0.10))
			orbs.draw_circle(c, 11.0, Color(1, 1, 1, 0.34), false, 2.0)


func _build_action() -> void:
	action_btn = Control.new()
	action_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	action_btn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(action_btn)
	action_btn.draw.connect(_draw_action)


func _action_center() -> Vector2:
	var sz := action_btn.size
	return Vector2(sz.x - 118.0, sz.y - 132.0)


func _draw_action() -> void:
	var c := _action_center()
	var r := 62.0
	var g := action_glow
	action_btn.draw_circle(c, r + 8.0 + g * 10.0, Color(1.0, 0.92, 0.72, 0.06 + g * 0.12))
	action_btn.draw_circle(c, r, Color(1.0, 1.0, 1.0, 0.07 + g * 0.13))
	action_btn.draw_circle(c, r, Color(1.0, 0.95, 0.80, 0.22 + g * 0.55), false, 2.5)
	# a small hand: palm arc plus three fingers
	var palm := Color(1.0, 0.97, 0.88, 0.30 + g * 0.55)
	action_btn.draw_circle(c + Vector2(0, 8), 15.0, palm)
	for i in 3:
		var x := -9.0 + float(i) * 9.0
		action_btn.draw_line(c + Vector2(x, 2), c + Vector2(x, -16), palm, 5.0)


func _process(dt: float) -> void:
	t += dt
	action_glow = lerpf(action_glow, action_glow_target + sin(t * 3.2) * 0.05 * action_glow_target, clampf(6.0 * dt, 0.0, 1.0))
	points_flash = maxf(0.0, points_flash - dt * 2.0)
	if action_btn != null:
		action_btn.queue_redraw()
	if orbs != null:
		orbs.queue_redraw()


func set_action_ready(ready: bool) -> void:
	action_glow_target = 1.0 if ready else 0.0


func set_points(n: int) -> void:
	points = n
	points_flash = 1.0


func show_intro(text: String) -> void:
	intro_lbl.text = text
	var tw := create_tween()
	tw.tween_property(intro_lbl, "modulate:a", 1.0, 0.9)
	tw.tween_interval(2.6)
	tw.tween_property(intro_lbl, "modulate:a", 0.0, 1.4)


func show_hint(text: String, hold: float) -> void:
	hint_lbl.text = text
	var tw := create_tween()
	tw.tween_property(hint_lbl, "modulate:a", 1.0, 0.6)
	tw.tween_interval(hold)
	tw.tween_property(hint_lbl, "modulate:a", 0.0, 1.2)


func show_final(text: String) -> void:
	final_lbl.text = text
	var tw := create_tween()
	tw.tween_property(final_lbl, "modulate:a", 1.0, 1.2)
	tw.tween_interval(4.0)
	tw.tween_property(final_lbl, "modulate:a", 0.0, 1.6)


func _in_action_rect(p: Vector2) -> bool:
	if action_btn == null:
		return false
	return p.distance_to(_action_center()) < 88.0


func _input(event: InputEvent) -> void:
	if not ui_ready:
		return
	if event is InputEventScreenTouch:
		var tt := event as InputEventScreenTouch
		if tt.pressed and _in_action_rect(tt.position):
			action_pressed.emit()
			return
		var vs := joy_layer.get_viewport_rect().size
		if tt.pressed:
			if tt.position.x < vs.x * 0.45 and joy_id == -1:
				joy_id = tt.index
				joy_origin = tt.position
				joy_pos = tt.position
				joy_active = true
				joy_layer.queue_redraw()
			elif look_id == -1:
				look_id = tt.index
		else:
			if tt.index == joy_id:
				joy_id = -1
				joy_active = false
				if player != null:
					player.input_dir = Vector2.ZERO
				joy_layer.queue_redraw()
			if tt.index == look_id:
				look_id = -1
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if d.index == joy_id:
			joy_pos = d.position
			var v := (joy_pos - joy_origin) / joy_radius
			if v.length() > 1.0:
				v = v.normalized()
			if player != null:
				player.input_dir = v
			joy_layer.queue_redraw()
		elif d.index == look_id:
			if player != null:
				player.add_look(d.relative)
	elif event is InputEventKey:
		var k := event as InputEventKey
		if k.pressed and not k.echo and (k.keycode == KEY_E or k.keycode == KEY_SPACE):
			action_pressed.emit()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and _in_action_rect(mb.position):
			action_pressed.emit()
