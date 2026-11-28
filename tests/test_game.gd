extends GutTest
## Game-loop tests on the real main scene: score, health HUD, game over.

const MAIN_SCENE: PackedScene = preload("res://scenes/main.tscn")

var main: Node3D
var player: Player
var spawner: WaveSpawner
var hud: Hud


func before_each() -> void:
	main = MAIN_SCENE.instantiate()
	main.pause_on_game_over = false
	add_child_autofree(main)
	player = main.get_node("Player")
	spawner = main.get_node("WaveSpawner")
	hud = main.get_node("HUD")
	spawner.set_physics_process(false)


func test_kill_adds_score() -> void:
	spawner.enemy_killed.emit(null)
	assert_eq(main.score, main.SCORE_PER_KILL)
	assert_string_contains(hud.score_label.text, str(main.SCORE_PER_KILL))


func test_player_damage_updates_hud() -> void:
	player.take_damage(30)
	assert_eq(player.health, 70)
	assert_eq(hud.health_label.text, "INTEGRITY 70%")


func test_player_death_is_game_over() -> void:
	player.take_damage(player.max_health)
	assert_true(main.is_game_over)
	assert_true(hud.game_over_panel.visible)


func test_no_score_after_game_over() -> void:
	player.take_damage(player.max_health)
	spawner.enemy_killed.emit(null)
	assert_eq(main.score, 0)
