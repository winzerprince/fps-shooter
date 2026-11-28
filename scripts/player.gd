class_name Player
extends CharacterBody3D
## RUNNER-0: the debt-runner's body inside the Glitchpit.
## Handles WASD movement, mouse look, gravity, jump and health ("integrity").

signal health_changed(current: int, maximum: int)
signal died

@export var max_health: int = 100
@export var move_speed: float = 6.0 ## metres per second
@export var jump_velocity: float = 5.0 ## upward speed at jump start
@export var mouse_sensitivity: float = 0.0025 ## radians turned per pixel of mouse motion

## How far you can look up/down (about 89 degrees), so the camera never flips.
const MAX_PITCH: float = 1.55

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var health: int = 0

@onready var head: Node3D = $Head


func _ready() -> void:
	health = max_health
	# "Captured" hides the cursor and locks it to the window, so mouse motion turns the view.
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion: InputEventMouseMotion = event
		# Yaw (left/right) turns the whole body; pitch (up/down) only tilts the head.
		rotate_y(-motion.relative.x * mouse_sensitivity)
		head.rotation.x = clamp_pitch(head.rotation.x - motion.relative.y * mouse_sensitivity)
	elif event.is_action_pressed("ui_cancel"):
		# Esc frees the mouse; click the window to grab it again.
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction: Vector3 = wish_direction(transform.basis, input_dir)
	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed

	move_and_slide()


func is_dead() -> bool:
	return health <= 0


func take_damage(amount: int) -> void:
	if is_dead():
		return
	health = maxi(0, health - amount)
	health_changed.emit(health, max_health)
	if is_dead():
		die()


## RUNNER-0 flatlines: stop moving and looking, free the mouse so the menu can be clicked.
func die() -> void:
	set_physics_process(false)
	set_process_unhandled_input(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	died.emit()


## Turns 2D stick/WASD input into a flat world direction, relative to where the body faces.
## Always length 1 (or 0), so diagonals aren't faster.
static func wish_direction(facing: Basis, input_dir: Vector2) -> Vector3:
	var dir: Vector3 = facing * Vector3(input_dir.x, 0.0, input_dir.y)
	dir.y = 0.0
	return dir.normalized()


static func clamp_pitch(pitch: float) -> float:
	return clampf(pitch, -MAX_PITCH, MAX_PITCH)
