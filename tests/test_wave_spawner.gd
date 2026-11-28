extends GutTest

const SPAWNER_SCENE: PackedScene = preload("res://scenes/wave_spawner.tscn")

var spawner: WaveSpawner


func before_each() -> void:
	spawner = SPAWNER_SCENE.instantiate()
	spawner.first_wave_delay = 1.0
	add_child_autofree(spawner)
	# Drive the spawner by hand with tick() so tests don't depend on real time.
	spawner.set_physics_process(false)


func _spawn_whole_wave() -> void:
	for i: int in WaveSpawner.POOL_SIZE + 1:
		spawner.tick(spawner.spawn_interval)


func test_wave_sizes_grow_and_cap_at_pool() -> void:
	assert_eq(WaveSpawner.enemies_for_wave(1), 3)
	assert_eq(WaveSpawner.enemies_for_wave(2), 5)
	assert_eq(WaveSpawner.enemies_for_wave(100), WaveSpawner.POOL_SIZE)


func test_speed_grows_and_caps() -> void:
	assert_almost_eq(WaveSpawner.speed_for_wave(1), 3.5, 0.001)
	assert_gt(WaveSpawner.speed_for_wave(3), WaveSpawner.speed_for_wave(2))
	assert_almost_eq(WaveSpawner.speed_for_wave(100), 5.5, 0.001)


func test_pool_starts_parked() -> void:
	assert_eq(spawner.active_enemies().size(), 0)


func test_first_wave_starts_after_delay() -> void:
	watch_signals(spawner)
	spawner.tick(0.5)
	assert_eq(spawner.wave, 0)
	spawner.tick(0.6)
	assert_eq(spawner.wave, 1)
	assert_signal_emitted_with_parameters(spawner, "wave_started", [1])


func test_wave_one_spawns_three() -> void:
	spawner.tick(1.1)
	_spawn_whole_wave()
	assert_eq(spawner.active_enemies().size(), 3)
	assert_eq(spawner.alive, 3)


func test_killing_all_clears_wave_then_next_starts() -> void:
	watch_signals(spawner)
	spawner.tick(1.1)
	_spawn_whole_wave()
	for enemy: Enemy in spawner.active_enemies():
		enemy.take_damage(enemy.max_health)
	assert_signal_emit_count(spawner, "enemy_killed", 3)
	assert_signal_emitted_with_parameters(spawner, "wave_cleared", [1])

	spawner.tick(spawner.wave_break + 0.1)
	assert_eq(spawner.wave, 2)


func test_no_next_wave_while_enemies_alive() -> void:
	spawner.tick(1.1)
	_spawn_whole_wave()
	spawner.tick(100.0)
	assert_eq(spawner.wave, 1)
