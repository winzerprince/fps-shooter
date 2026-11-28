extends Node3D
## Sector Zero: the Glitchpit's intake-chamber arena, and the game loop's referee.
## Bakes the navmesh, wires spawner -> score, player -> health/game over, HUD -> restart.

const SCORE_PER_KILL: int = 100

## Tests turn this off: pausing the whole tree would also freeze the test runner.
@export var pause_on_game_over: bool = true

var score: int = 0
var is_game_over: bool = false

@onready var arena: NavigationRegion3D = $Arena
@onready var player: Player = $Player
@onready var spawner: WaveSpawner = $WaveSpawner
@onready var hud: Hud = $HUD


func _ready() -> void:
	# Builds the navmesh (walkable-floor map for pathfinding) from the arena's static colliders.
	arena.bake_navigation_mesh(false)

	spawner.target = player
	spawner.enemy_killed.connect(_on_enemy_killed)
	spawner.wave_started.connect(hud.show_wave)
	player.health_changed.connect(_on_player_health_changed)
	player.died.connect(_on_player_died)
	hud.restart_requested.connect(restart)

	hud.set_health(player.health, player.max_health)
	hud.set_score(score)


func _on_enemy_killed(_enemy: Enemy) -> void:
	if is_game_over:
		return
	score += SCORE_PER_KILL
	hud.set_score(score)


func _on_player_health_changed(current: int, maximum: int) -> void:
	hud.set_health(current, maximum)
	hud.flash_damage()


func _on_player_died() -> void:
	is_game_over = true
	hud.show_game_over(score, spawner.wave)
	if pause_on_game_over:
		get_tree().paused = true


## "Re-financing...": unpause and reload the arena from scratch.
func restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
