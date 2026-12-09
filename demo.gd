extends Node3D

var main: Node3D
var t := 0.0
var phase := 0

func _ready() -> void:
	main = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout
	main.hud.show_intro("مَسار")

func _process(dt: float) -> void:
	t += dt
	var p = main.player
	if phase == 0 and t > 2.4:
		phase = 1
		p.input_dir = Vector2(0.0, -1.0)
	elif phase == 1 and main.busy:
		phase = 2
		p.input_dir = Vector2.ZERO
	elif phase == 2 and t > 8.2:
		phase = 3
		main._on_choice(1)
	elif phase == 3 and t > 12.0:
		phase = 4
		main.hud.hide_panel()
		main.busy = false
		p.enabled = true
		p.input_dir = Vector2(0.0, -1.0)
	elif phase == 4 and main.busy:
		phase = 5
		p.input_dir = Vector2.ZERO
	elif phase == 5 and t > 18.0:
		phase = 6
		get_tree().quit()
