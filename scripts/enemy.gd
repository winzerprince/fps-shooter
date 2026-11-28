class_name Enemy
extends CharacterBody3D
## A Glitch: a compressed mind from the Sleeper Incident, dumped into the Pit.
## It hunts anything still connected. Chases its target over the navmesh,
## hits it when in reach, and shatters into dead pixels when health hits zero.
## Glitches are pooled: on death they are hidden and switched off, never deleted,
## and the wave spawner brings them back with reset().

signal died(enemy: Enemy)

@export var max_health: int = 100
@export var move_speed: float = 3.5 ## metres per second
@export var repath_interval: float = 0.25 ## seconds between path updates (saves CPU on phones)
@export var hit_flash_time: float = 0.08
@export var attack_damage: int = 10
@export var attack_range: float = 1.6 ## metres, centre to centre
@export var attack_interval: float = 1.0 ## seconds between hits

## One shared white material for every Glitch's hit flash.
static var _hit_material: StandardMaterial3D

var health: int = 0
var target: Node3D
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _repath_left: float = 0.0
var _flash_left: float = 0.0
var _attack_left: float = 0.0

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var body_mesh: MeshInstance3D = $Body
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var death_burst: CPUParticles3D = $DeathBurst


func _ready() -> void:
	if _hit_material == null:
		_hit_material = StandardMaterial3D.new()
		_hit_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_hit_material.albedo_color = Color.WHITE
	health = max_health


func _physics_process(delta: float) -> void:
	_update_flash(delta)
	try_attack(delta)

	if not is_on_floor():
		velocity.y -= gravity * delta

	var direction: Vector3 = _chase_direction(delta)
	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed
	if direction != Vector3.ZERO:
		# Turn to face where it's going (its "eye" is on the -Z side).
		look_at(global_position + direction, Vector3.UP)

	move_and_slide()


## Asks the NavigationAgent3D for the next corner on the path to the target.
func _chase_direction(delta: float) -> Vector3:
	if target == null:
		return Vector3.ZERO
	_repath_left -= delta
	if _repath_left <= 0.0:
		_repath_left = repath_interval
		nav_agent.target_position = target.global_position
	if nav_agent.is_navigation_finished():
		return Vector3.ZERO
	var to_next: Vector3 = nav_agent.get_next_path_position() - global_position
	to_next.y = 0.0
	return to_next.normalized()


## Hits the target if it is close enough and the attack cooldown is over.
## Returns true if a hit landed.
func try_attack(delta: float) -> bool:
	_attack_left = maxf(0.0, _attack_left - delta)
	if target == null or _attack_left > 0.0 or not target.has_method("take_damage"):
		return false
	var offset: Vector3 = target.global_position - global_position
	offset.y = 0.0
	if offset.length() > attack_range:
		return false
	_attack_left = attack_interval
	target.take_damage(attack_damage)
	return true


func is_dead() -> bool:
	return health <= 0


func take_damage(amount: int) -> void:
	if is_dead():
		return
	health = maxi(0, health - amount)
	body_mesh.material_override = _hit_material
	_flash_left = hit_flash_time
	if is_dead():
		die()


func die() -> void:
	deactivate()
	# The burst is top_level, so place it where the body was before it plays.
	death_burst.global_position = body_mesh.global_position
	death_burst.restart()
	died.emit(self)


## Silently switches the Glitch off (no effect, no signal). Used for parking it in the pool.
func deactivate() -> void:
	health = 0
	body_mesh.visible = false
	body_mesh.material_override = null
	# set_deferred: change collision safely after the current physics step, not during it.
	collision_shape.set_deferred("disabled", true)
	set_physics_process(false)
	velocity = Vector3.ZERO


## Brings a dead Glitch back to life at a new spot.
func reset(spawn_position: Vector3) -> void:
	global_position = spawn_position
	health = max_health
	body_mesh.visible = true
	body_mesh.material_override = null
	collision_shape.set_deferred("disabled", false)
	_repath_left = 0.0
	_attack_left = attack_interval
	set_physics_process(true)


func _update_flash(delta: float) -> void:
	if _flash_left > 0.0:
		_flash_left -= delta
		if _flash_left <= 0.0:
			body_mesh.material_override = null
