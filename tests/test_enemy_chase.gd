extends GutTest
## Integration test: in the real arena, a Glitch walks toward the player over the baked navmesh.

const MAIN_SCENE: PackedScene = preload("res://scenes/main.tscn")


func test_glitch_closes_distance_to_player() -> void:
	var main: Node3D = MAIN_SCENE.instantiate()
	add_child_autofree(main)
	var glitch: Enemy = main.get_node("GlitchA")
	var player: Player = main.get_node("Player")
	await wait_physics_frames(2)
	var start_distance: float = glitch.global_position.distance_to(player.global_position)

	await wait_physics_frames(120)

	var end_distance: float = glitch.global_position.distance_to(player.global_position)
	assert_lt(end_distance, start_distance - 3.0, "Glitch should get at least 3 m closer in 2 s")
