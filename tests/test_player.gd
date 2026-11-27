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


func test_pitch_is_clamped() -> void:
	assert_almost_eq(Player.clamp_pitch(3.0), Player.MAX_PITCH, 0.0001)
	assert_almost_eq(Player.clamp_pitch(-3.0), -Player.MAX_PITCH, 0.0001)
	assert_almost_eq(Player.clamp_pitch(0.5), 0.5, 0.0001)
