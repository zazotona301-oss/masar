extends CharacterBody3D

var speed := 4.6
var gravity := 22.0
var yaw := 0.0
var pitch := -0.06
var input_dir := Vector2.ZERO
var look_pending := Vector2.ZERO
var enabled := true
var cam: Camera3D
var use_touch := false
var bob_t := 0.0
const EYE := 0.68


func _ready() -> void:
	use_touch = DisplayServer.is_touchscreen_available()
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.7
	col.shape = cap
	add_child(col)
	cam = Camera3D.new()
	cam.position = Vector3(0.0, EYE, 0.0)
	cam.fov = 72.0
	cam.near = 0.05
	cam.far = 400.0
	cam.current = true
	add_child(cam)
	up_direction = Vector3.UP
	floor_snap_length = 0.5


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
		pitch = clampf(pitch - look_pending.y * 0.0026, -1.1, 1.05)
		look_pending = Vector2.ZERO

	var b := Basis(Vector3.UP, yaw)
	var target := b * Vector3(wish.x, 0.0, wish.y) * speed
	var k := clampf(10.0 * dt, 0.0, 1.0)
	velocity.x = lerpf(velocity.x, target.x, k)
	velocity.z = lerpf(velocity.z, target.z, k)
	if is_on_floor():
		velocity.y = -0.2
	else:
		velocity.y -= gravity * dt
	move_and_slide()
	rotation.y = yaw
	cam.rotation.x = pitch

	var sp := Vector2(velocity.x, velocity.z).length()
	if sp > 0.4 and is_on_floor():
		bob_t += dt * sp * 2.4
		cam.position.y = EYE + sin(bob_t) * 0.035
	else:
		cam.position.y = lerpf(cam.position.y, EYE, 0.08)
