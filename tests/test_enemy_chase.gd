extends GutTest
## Integration test: in the real arena, a spawned Glitch walks toward the player over the navmesh.

const MAIN_SCENE: PackedScene = preload("res://scenes/main.tscn")


func test_glitch_closes_distance_to_player() -> void:
	var main: Node3D = MAIN_SCENE.instantiate()
	main.pause_on_game_over = false
	var spawner: WaveSpawner = main.get_node("WaveSpawner")
	spawner.first_wave_delay = 0.0
	add_child_autofree(main)
	var player: Player = main.get_node("Player")
	await wait_physics_frames(3)

	var active: Array[Enemy] = spawner.active_enemies()
	assert_gt(active.size(), 0, "wave 1 should have spawned a Glitch")
	if active.is_empty():
		return
	var glitch: Enemy = active[0]
	var start_distance: float = glitch.global_position.distance_to(player.global_position)

	await wait_physics_frames(120)

	var end_distance: float = glitch.global_position.distance_to(player.global_position)
	assert_lt(end_distance, start_distance - 3.0, "Glitch should get at least 3 m closer in 2 s")
