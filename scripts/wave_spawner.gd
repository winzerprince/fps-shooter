class_name WaveSpawner
extends Node3D
## Mama Sabre's billing cycles. Each wave ("cycle") sends more Glitches, a bit faster.
## Glitches come from a fixed pool made once at startup and reused (no new nodes mid-game).
## Spawn points are the Marker3D children of this node.

signal wave_started(wave: int)
signal wave_cleared(wave: int)
signal enemy_killed(enemy: Enemy)

const POOL_SIZE: int = 12
const ENEMY_SCENE: PackedScene = preload("res://scenes/enemy.tscn")

@export var first_wave_delay: float = 1.5 ## seconds before wave 1
@export var wave_break: float = 3.0 ## seconds between waves
@export var spawn_interval: float = 0.6 ## seconds between Glitches within a wave
@export var min_spawn_distance: float = 8.0 ## skip spawn points closer than this to the target

var target: Node3D
var wave: int = 0
var alive: int = 0
var _to_spawn: int = 0
var _spawn_left: float = 0.0
var _break_left: float = 0.0
var _next_point: int = 0
var _spawn_points: Array[Marker3D] = []
var _pool: Array[Enemy] = []


func _ready() -> void:
	for child: Node in get_children():
		if child is Marker3D:
			_spawn_points.append(child)
	for i: int in POOL_SIZE:
		var enemy: Enemy = ENEMY_SCENE.instantiate()
		add_child(enemy)
		enemy.deactivate()
		enemy.died.connect(_on_enemy_died)
		_pool.append(enemy)
	_break_left = first_wave_delay


func _physics_process(delta: float) -> void:
	tick(delta)


## Drives the whole wave cycle: spawn the queue, or count down the break once a wave is clear.
func tick(delta: float) -> void:
	if _to_spawn > 0:
		_spawn_left -= delta
		if _spawn_left <= 0.0 and _spawn_one():
			_spawn_left = spawn_interval
	elif alive == 0:
		_break_left -= delta
		if _break_left <= 0.0:
			start_next_wave()


func start_next_wave() -> void:
	wave += 1
	_to_spawn = enemies_for_wave(wave)
	_spawn_left = 0.0
	wave_started.emit(wave)


func active_enemies() -> Array[Enemy]:
	return _pool.filter(func(e: Enemy) -> bool: return not e.is_dead())


static func enemies_for_wave(wave_number: int) -> int:
	return mini(3 + 2 * (wave_number - 1), POOL_SIZE)


static func speed_for_wave(wave_number: int) -> float:
	return minf(3.5 + 0.25 * (wave_number - 1), 5.5)


func _spawn_one() -> bool:
	var enemy: Enemy = _free_enemy()
	if enemy == null:
		return false
	enemy.reset(_pick_spawn_point())
	enemy.move_speed = speed_for_wave(wave)
	enemy.target = target
	alive += 1
	_to_spawn -= 1
	return true


func _free_enemy() -> Enemy:
	for enemy: Enemy in _pool:
		if enemy.is_dead():
			return enemy
	return null


## Takes spawn points in turn, skipping ones too close to the target (no spawning in your face).
func _pick_spawn_point() -> Vector3:
	if _spawn_points.is_empty():
		return global_position
	for i: int in _spawn_points.size():
		var point: Marker3D = _spawn_points[_next_point]
		_next_point = (_next_point + 1) % _spawn_points.size()
		if target == null or point.global_position.distance_to(target.global_position) >= min_spawn_distance:
			return point.global_position
	return _spawn_points[_next_point].global_position


func _on_enemy_died(enemy: Enemy) -> void:
	alive -= 1
	enemy_killed.emit(enemy)
	if alive == 0 and _to_spawn == 0:
		_break_left = wave_break
		wave_cleared.emit(wave)
