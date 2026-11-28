extends GutTest


func test_forward_input_moves_along_negative_z() -> void:
	var dir: Vector3 = Player.wish_direction(Basis.IDENTITY, Vector2(0, -1))
	assert_almost_eq(dir, Vector3(0, 0, -1), Vector3.ONE * 0.001)


func test_diagonal_is_not_faster() -> void:
	var dir: Vector3 = Player.wish_direction(Basis.IDENTITY, Vector2(1, -1))
	assert_almost_eq(dir.length(), 1.0, 0.001)


func test_direction_follows_body_yaw() -> void:
	# Body turned 90 degrees left: "forward" now points along -X.
	var facing: Basis = Basis(Vector3.UP, PI / 2.0)
	var dir: Vector3 = Player.wish_direction(facing, Vector2(0, -1))
	assert_almost_eq(dir, Vector3(-1, 0, 0), Vector3.ONE * 0.001)


func test_no_input_means_no_movement() -> void:
	assert_eq(Player.wish_direction(Basis.IDENTITY, Vector2.ZERO), Vector3.ZERO)


func _make_player() -> Player:
	var player: Player = preload("res://scenes/player.tscn").instantiate()
	add_child_autofree(player)
	return player


func test_damage_reduces_health_and_signals() -> void:
	var player: Player = _make_player()
	watch_signals(player)
	player.take_damage(10)
	assert_eq(player.health, player.max_health - 10)
	assert_signal_emitted_with_parameters(player, "health_changed", [player.max_health - 10, player.max_health])


func test_player_dies_once_at_zero() -> void:
	var player: Player = _make_player()
	watch_signals(player)
	player.take_damage(player.max_health + 20)
	player.take_damage(10)
	assert_eq(player.health, 0)
	assert_signal_emit_count(player, "died", 1)
	assert_false(player.is_physics_processing())


func test_pitch_is_clamped() -> void:
	assert_almost_eq(Player.clamp_pitch(3.0), Player.MAX_PITCH, 0.0001)
	assert_almost_eq(Player.clamp_pitch(-3.0), -Player.MAX_PITCH, 0.0001)
	assert_almost_eq(Player.clamp_pitch(0.5), 0.5, 0.0001)
