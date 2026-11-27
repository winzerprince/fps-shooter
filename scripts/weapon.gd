class_name Weapon
extends Node3D
## The Debt Collector: a hitscan rifle. "Don't miss. Misses cost extra." (Mama Sabre)
## Hitscan = no bullet travels. A ray is checked instantly from screen center.

signal fired
signal hit(target: Node, point: Vector3)

@export var fire_rate: float = 8.0 ## shots per second while fire is held
@export var damage: int = 25
@export var flash_time: float = 0.05 ## seconds the muzzle flash stays visible

## Hit effects are made once and reused (a "pool"), so shooting never creates new nodes.
const HIT_POOL_SIZE: int = 8
const HIT_EFFECT_SCENE: PackedScene = preload("res://scenes/hit_effect.tscn")

var cooldown_left: float = 0.0
var flash_left: float = 0.0
var _hit_pool: Array[CPUParticles3D] = []
var _next_hit: int = 0

@onready var ray: RayCast3D = $RayCast3D
@onready var muzzle_flash: MeshInstance3D = $Gun/MuzzleFlash


func _ready() -> void:
	muzzle_flash.visible = false
	for i: int in HIT_POOL_SIZE:
		var fx: CPUParticles3D = HIT_EFFECT_SCENE.instantiate()
		# top_level: the effect stays where it was placed instead of following the gun around.
		fx.top_level = true
		add_child(fx)
		_hit_pool.append(fx)


func _process(delta: float) -> void:
	tick(delta)
	if Input.is_action_pressed("fire") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		try_fire()


## Counts down the fire cooldown and hides the muzzle flash when its time is up.
func tick(delta: float) -> void:
	cooldown_left = maxf(0.0, cooldown_left - delta)
	if flash_left > 0.0:
		flash_left -= delta
		if flash_left <= 0.0:
			muzzle_flash.visible = false


## Shoots if the cooldown has finished. Returns true if a shot happened.
func try_fire() -> bool:
	if cooldown_left > 0.0:
		return false
	cooldown_left = 1.0 / fire_rate
	flash_left = flash_time
	muzzle_flash.visible = true
	fired.emit()

	# Check the ray right now instead of waiting for the next physics frame.
	ray.force_raycast_update()
	if ray.is_colliding():
		var target: Node = ray.get_collider()
		var point: Vector3 = ray.get_collision_point()
		_spawn_hit_effect(point, ray.get_collision_normal())
		if target.has_method("take_damage"):
			target.take_damage(damage)
		hit.emit(target, point)
	return true


func _spawn_hit_effect(point: Vector3, normal: Vector3) -> void:
	var fx: CPUParticles3D = _hit_pool[_next_hit]
	_next_hit = (_next_hit + 1) % HIT_POOL_SIZE
	fx.global_position = point + normal * 0.02
	fx.direction = normal
	fx.restart()
