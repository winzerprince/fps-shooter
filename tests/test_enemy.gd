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


func test_reset_revives() -> void:
	enemy.take_damage(enemy.max_health)
	enemy.reset(Vector3(3, 0, 4))
	assert_eq(enemy.health, enemy.max_health)
	assert_true(enemy.body_mesh.visible)
	assert_true(enemy.is_physics_processing())
	assert_eq(enemy.global_position, Vector3(3, 0, 4))
