extends CanvasLayer

signal choice_made(index: int)
signal continue_pressed

var player: Node = null
var theme_res: Theme
var joy_layer: Control
var joy_active := false
var joy_id := -1
var joy_origin := Vector2.ZERO
var joy_pos := Vector2.ZERO
var joy_radius := 120.0
var look_id := -1
var panel: PanelContainer
var title_lbl: Label
var body_lbl: RichTextLabel
var choice_box: VBoxContainer
var hint_lbl: Label
var banner: Label
var intro_lbl: Label
var ui_ready := false


func setup(p: Node) -> void:
	player = p
	_build_theme()
	_build_joystick()
	_build_panel()
	_build_texts()
	ui_ready = true


func _panel_style(alpha: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.08, 0.11, alpha)
	sb.set_corner_radius_all(22)
	sb.border_color = Color(0.55, 0.85, 0.95, 0.35)
	sb.set_border_width_all(1)
	sb.content_margin_left = 26.0
	sb.content_margin_right = 26.0
	sb.content_margin_top = 22.0
	sb.content_margin_bottom = 22.0
	return sb


func _btn_style(col: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 20.0
	sb.content_margin_right = 20.0
	sb.content_margin_top = 14.0
	sb.content_margin_bottom = 14.0
	return sb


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
	joy_layer.draw_circle(joy_origin, joy_radius, Color(1, 1, 1, 0.10))
	joy_layer.draw_circle(joy_origin, joy_radius, Color(1, 1, 1, 0.28), false, 2.0)
	joy_layer.draw_circle(joy_pos, 46.0, Color(0.72, 0.95, 1.0, 0.35))
	joy_layer.draw_circle(joy_pos, 46.0, Color(0.85, 0.98, 1.0, 0.75), false, 2.0)


func _build_panel() -> void:
	panel = PanelContainer.new()
	panel.theme = theme_res
	panel.add_theme_stylebox_override("panel", _panel_style(0.90))
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = 46.0
	panel.offset_right = -46.0
	panel.offset_top = -410.0
	panel.offset_bottom = -40.0
	panel.visible = false
	add_child(panel)

	var margin := MarginContainer.new()
	panel.add_child(margin)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	margin.add_child(vb)

	title_lbl = Label.new()
	title_lbl.add_theme_font_size_override("font_size", 34)
	title_lbl.add_theme_color_override("font_color", Color(0.85, 0.97, 1.0))
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vb.add_child(title_lbl)

	body_lbl = RichTextLabel.new()
	body_lbl.bbcode_enabled = true
	body_lbl.fit_content = true
	body_lbl.scroll_active = false
	body_lbl.custom_minimum_size = Vector2(0, 120)
	body_lbl.add_theme_font_size_override("normal_font_size", 25)
	body_lbl.add_theme_color_override("default_color", Color(0.93, 0.95, 0.96))
	vb.add_child(body_lbl)

	choice_box = VBoxContainer.new()
	choice_box.add_theme_constant_override("separation", 12)
	vb.add_child(choice_box)


func _build_texts() -> void:
	intro_lbl = Label.new()
	intro_lbl.theme = theme_res
	intro_lbl.text = ""
	intro_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro_lbl.add_theme_font_size_override("font_size", 40)
	intro_lbl.add_theme_color_override("font_color", Color(1, 1, 1))
	intro_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.07, 0.11, 0.92))
	intro_lbl.add_theme_constant_override("outline_size", 14)
	intro_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	intro_lbl.add_theme_constant_override("shadow_offset_y", 3)
	intro_lbl.add_theme_constant_override("shadow_outline_size", 8)
	intro_lbl.set_anchors_preset(Control.PRESET_CENTER_TOP)
	intro_lbl.offset_left = -400.0
	intro_lbl.offset_right = 400.0
	intro_lbl.offset_top = 60.0
	intro_lbl.offset_bottom = 140.0
	intro_lbl.modulate = Color(1, 1, 1, 0)
	add_child(intro_lbl)

	hint_lbl = Label.new()
	hint_lbl.theme = theme_res
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_lbl.add_theme_font_size_override("font_size", 24)
	hint_lbl.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	hint_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.07, 0.11, 0.92))
	hint_lbl.add_theme_constant_override("outline_size", 10)
	hint_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	hint_lbl.add_theme_constant_override("shadow_offset_y", 3)
	hint_lbl.add_theme_constant_override("shadow_outline_size", 6)
	hint_lbl.set_anchors_preset(Control.PRESET_CENTER_TOP)
	hint_lbl.offset_left = -560.0
	hint_lbl.offset_right = 560.0
	hint_lbl.offset_top = 168.0
	hint_lbl.offset_bottom = 214.0
	hint_lbl.modulate = Color(1, 1, 1, 0)
	add_child(hint_lbl)

	banner = Label.new()
	banner.theme = theme_res
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.add_theme_font_size_override("font_size", 34)
	banner.add_theme_color_override("font_color", Color(0.75, 0.98, 1.0))
	banner.add_theme_color_override("font_outline_color", Color(0.02, 0.06, 0.10, 0.92))
	banner.add_theme_constant_override("outline_size", 10)
	banner.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	banner.add_theme_constant_override("shadow_offset_y", 2)
	banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	banner.offset_left = -600.0
	banner.offset_right = 600.0
	banner.offset_top = 236.0
	banner.offset_bottom = 300.0
	banner.modulate = Color(1, 1, 1, 0)
	add_child(banner)


func show_intro(text: String) -> void:
	intro_lbl.text = text
	var tw := create_tween()
	tw.tween_property(intro_lbl, "modulate:a", 1.0, 0.8)
	tw.tween_interval(2.4)
	tw.tween_property(intro_lbl, "modulate:a", 0.0, 1.2)


func show_hint(text: String, hold: float) -> void:
	hint_lbl.text = text
	var tw := create_tween()
	tw.tween_property(hint_lbl, "modulate:a", 1.0, 0.6)
	tw.tween_interval(hold)
	tw.tween_property(hint_lbl, "modulate:a", 0.0, 1.2)


func show_banner(text: String) -> void:
	hint_lbl.modulate = Color(1, 1, 1, 0)
	banner.text = text
	var tw := create_tween()
	tw.tween_property(banner, "modulate:a", 1.0, 0.5)
	tw.tween_interval(3.0)
	tw.tween_property(banner, "modulate:a", 0.0, 1.4)


func _make_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.theme = theme_res
	b.custom_minimum_size = Vector2(0, 74)
	b.add_theme_font_size_override("font_size", 25)
	b.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
	b.add_theme_stylebox_override("normal", _btn_style(Color(0.16, 0.28, 0.34, 0.95)))
	b.add_theme_stylebox_override("hover", _btn_style(Color(0.22, 0.38, 0.45, 0.98)))
	b.add_theme_stylebox_override("pressed", _btn_style(Color(0.30, 0.50, 0.58, 1.0)))
	b.add_theme_stylebox_override("focus", _btn_style(Color(0.16, 0.28, 0.34, 0.95)))
	b.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return b


func _clear_choices() -> void:
	for c in choice_box.get_children():
		choice_box.remove_child(c)
		c.queue_free()


func show_situation(station: Dictionary) -> void:
	hint_lbl.modulate = Color(1, 1, 1, 0)
	title_lbl.text = str(station.get("title", ""))
	body_lbl.text = str(station.get("situation", "")) + "\n\n[b]" + str(station.get("prompt", "")) + "[/b]"
	_clear_choices()
	var choices: Array = station.get("choices", [])
	for i in choices.size():
		var ch: Dictionary = choices[i]
		var b := _make_button(str(ch.get("text", "")))
		b.pressed.connect(_on_choice.bind(i))
		choice_box.add_child(b)
	panel.visible = true
	await get_tree().process_frame
	_fit_panel()


func _fit_panel() -> void:
	var h: float = panel.get_combined_minimum_size().y
	panel.offset_top = -h - 28.0
	panel.offset_bottom = -28.0


func show_outcome(choice: Dictionary, station: Dictionary, solved: bool) -> void:
	body_lbl.text = str(choice.get("outcome", ""))
	_clear_choices()
	var label := "متابعة"
	if not solved:
		label = str(station.get("retry", "حاول مرة أخرى"))
	var b := _make_button(label)
	b.pressed.connect(_on_continue)
	choice_box.add_child(b)
	panel.visible = true
	await get_tree().process_frame
	_fit_panel()


func show_message(title: String, text: String, btn: String) -> void:
	title_lbl.text = title
	body_lbl.text = text
	_clear_choices()
	var b := _make_button(btn)
	b.pressed.connect(_on_continue)
	choice_box.add_child(b)
	panel.visible = true
	await get_tree().process_frame
	_fit_panel()


func hide_panel() -> void:
	panel.visible = false


func _on_choice(i: int) -> void:
	choice_made.emit(i)


func _on_continue() -> void:
	continue_pressed.emit()


func _input(event: InputEvent) -> void:
	if not ui_ready:
		return
	if panel != null and panel.visible:
		return
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		var vs := joy_layer.get_viewport_rect().size
		if t.pressed:
			if t.position.x < vs.x * 0.5 and joy_id == -1:
				joy_id = t.index
				joy_origin = t.position
				joy_pos = t.position
				joy_active = true
				joy_layer.queue_redraw()
			elif look_id == -1:
				look_id = t.index
		else:
			if t.index == joy_id:
				joy_id = -1
				joy_active = false
				if player != null:
					player.input_dir = Vector2.ZERO
				joy_layer.queue_redraw()
			if t.index == look_id:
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
