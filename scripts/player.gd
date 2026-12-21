extends CharacterBody3D

const SPEED := 5.0
const JUMP_VELOCITY := 6.0

@onready var camera: Camera3D = $Camera3D

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

# Set by the world when the pause menu or inventory is open. Stops movement and mouse look.
var paused := false
# Creative mode: the player can fly.
var flying := false

# Fall tracking: the highest point reached while in the air, and the longest fall that ended on the ground.
var was_airborne := false
var peak_height := 0.0
var landing_fall := 0.0


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if paused:
		return

	# Click to capture the mouse again if it was released.
	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	# Mouse look: turn the body left/right and tilt the camera up/down.
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sensitivity: float = GameState.settings.mouse_sensitivity
		var invert := -1.0 if GameState.settings.invert_mouse_y else 1.0
		rotate_y(-event.relative.x * sensitivity)
		camera.rotate_x(-event.relative.y * sensitivity * invert)
		camera.rotation.x = clampf(camera.rotation.x, -PI / 2.0, PI / 2.0)


func _physics_process(delta: float) -> void:
	if paused:
		velocity = Vector3.ZERO
		return

	if flying:
		# Creative flight: Space rises, Shift descends, no gravity.
		velocity.y = 0.0
		if Input.is_physical_key_pressed(KEY_SPACE):
			velocity.y += SPEED
		if Input.is_physical_key_pressed(KEY_SHIFT):
			velocity.y -= SPEED
	else:
		# Gravity pulls the player down until they touch the ground.
		if not is_on_floor():
			velocity.y -= gravity * delta

		# Space jumps only when standing on the ground.
		if Input.is_physical_key_pressed(KEY_SPACE) and is_on_floor():
			velocity.y = JUMP_VELOCITY

	# WASD movement relative to where the player is facing.
	var input_dir := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W):
		input_dir.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S):
		input_dir.y += 1.0
	if Input.is_physical_key_pressed(KEY_A):
		input_dir.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D):
		input_dir.x += 1.0

	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	if direction != Vector3.ZERO:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)
		velocity.z = move_toward(velocity.z, 0.0, SPEED)

	move_and_slide()

	# Measure falls: remember the peak height while airborne, and the drop when landing.
	if flying:
		was_airborne = false
		peak_height = global_position.y
	elif is_on_floor():
		if was_airborne:
			landing_fall = maxf(landing_fall, peak_height - global_position.y)
		was_airborne = false
		peak_height = global_position.y
	else:
		was_airborne = true
		peak_height = maxf(peak_height, global_position.y)


# Returns the longest fall since the last call, then resets it.
func take_landing_fall() -> float:
	var fall := landing_fall
	landing_fall = 0.0
	return fall
