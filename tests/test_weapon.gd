extends GutTest

const WEAPON_SCENE: PackedScene = preload("res://scenes/weapon.tscn")


class DummyTarget:
	extends StaticBody3D
	var damage_taken: int = 0

	func take_damage(amount: int) -> void:
		damage_taken += amount


var weapon: Weapon


func before_each() -> void:
	weapon = WEAPON_SCENE.instantiate()
	add_child_autofree(weapon)


func test_first_shot_fires() -> void:
	assert_true(weapon.try_fire())


func test_cannot_fire_again_during_cooldown() -> void:
	weapon.try_fire()
	assert_false(weapon.try_fire())


func test_can_fire_after_cooldown() -> void:
	weapon.try_fire()
	weapon.tick(1.0 / weapon.fire_rate)
	assert_true(weapon.try_fire())


func test_fire_emits_signal_and_shows_flash() -> void:
	watch_signals(weapon)
	weapon.try_fire()
	assert_signal_emitted(weapon, "fired")
	assert_true(weapon.muzzle_flash.visible)


func test_flash_hides_after_flash_time() -> void:
	weapon.try_fire()
	weapon.tick(weapon.flash_time + 0.01)
	assert_false(weapon.muzzle_flash.visible)


func test_hit_damages_target_in_front() -> void:
	var target: DummyTarget = DummyTarget.new()
	var shape: CollisionShape3D = CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	target.add_child(shape)
	target.position = Vector3(0, 0, -5)
	add_child_autofree(target)
	await wait_physics_frames(2)

	watch_signals(weapon)
	weapon.try_fire()
	assert_eq(target.damage_taken, weapon.damage)
	assert_signal_emitted(weapon, "hit")
