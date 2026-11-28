extends GutTest

const ENEMY_SCENE: PackedScene = preload("res://scenes/enemy.tscn")

var enemy: Enemy


func before_each() -> void:
	enemy = ENEMY_SCENE.instantiate()
	add_child_autofree(enemy)


func test_starts_at_full_health() -> void:
	assert_eq(enemy.health, enemy.max_health)
	assert_false(enemy.is_dead())


func test_damage_reduces_health() -> void:
	enemy.take_damage(25)
	assert_eq(enemy.health, enemy.max_health - 25)


func test_health_never_goes_below_zero() -> void:
	enemy.take_damage(enemy.max_health + 50)
	assert_eq(enemy.health, 0)


func test_four_rifle_hits_kill() -> void:
	watch_signals(enemy)
	for i: int in 4:
		enemy.take_damage(25)
	assert_true(enemy.is_dead())
	assert_signal_emitted(enemy, "died")
	assert_false(enemy.body_mesh.visible)


func test_dies_only_once() -> void:
	watch_signals(enemy)
	enemy.take_damage(enemy.max_health)
	enemy.take_damage(enemy.max_health)
	assert_signal_emit_count(enemy, "died", 1)


class DummyTarget:
	extends Node3D
	var damage_taken: int = 0

	func take_damage(amount: int) -> void:
		damage_taken += amount


func _make_target(at: Vector3) -> DummyTarget:
	var dummy: DummyTarget = DummyTarget.new()
	dummy.position = at
	add_child_autofree(dummy)
	enemy.target = dummy
	enemy.set_physics_process(false)
	return dummy


func test_attacks_target_in_range() -> void:
	var dummy: DummyTarget = _make_target(Vector3(1, 0, 0))
	assert_true(enemy.try_attack(0.0))
	assert_eq(dummy.damage_taken, enemy.attack_damage)


func test_attack_has_cooldown() -> void:
	var dummy: DummyTarget = _make_target(Vector3(1, 0, 0))
	enemy.try_attack(0.0)
	assert_false(enemy.try_attack(0.1))
	assert_true(enemy.try_attack(enemy.attack_interval))
	assert_eq(dummy.damage_taken, enemy.attack_damage * 2)


func test_no_attack_out_of_range() -> void:
	var dummy: DummyTarget = _make_target(Vector3(5, 0, 0))
	assert_false(enemy.try_attack(0.0))
	assert_eq(dummy.damage_taken, 0)


func test_deactivate_is_silent() -> void:
	watch_signals(enemy)
	enemy.deactivate()
	assert_true(enemy.is_dead())
	assert_signal_not_emitted(enemy, "died")


func test_reset_revives() -> void:
	enemy.take_damage(enemy.max_health)
	enemy.reset(Vector3(3, 0, 4))
	assert_eq(enemy.health, enemy.max_health)
	assert_true(enemy.body_mesh.visible)
	assert_true(enemy.is_physics_processing())
	assert_eq(enemy.global_position, Vector3(3, 0, 4))
