extends Node3D
## Sector Zero: the Glitchpit's intake-chamber arena.
## Bakes the navmesh (the walkable floor map enemies use for pathfinding) at startup,
## then points every Glitch at the player. The wave spawner comes in milestone 4.

@onready var arena: NavigationRegion3D = $Arena
@onready var player: Player = $Player


func _ready() -> void:
	# Builds the navmesh from the arena's static colliders (floor, walls, pillars).
	# The arena is small, so doing it once at startup is quick.
	arena.bake_navigation_mesh(false)
	for node: Node in get_tree().get_nodes_in_group("enemies"):
		var enemy: Enemy = node
		enemy.target = player
