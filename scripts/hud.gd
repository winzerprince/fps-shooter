class_name Hud
extends CanvasLayer
## The Pit's overlay: integrity (health), debt paid (score), billing cycle (wave),
## damage flash, and the "ACCOUNT SUSPENDED" game-over screen.
## process_mode is ALWAYS in the scene, so the HUD keeps working while the game is paused.

signal restart_requested

@onready var health_label: Label = $HealthLabel
@onready var score_label: Label = $ScoreLabel
@onready var wave_label: Label = $WaveLabel
@onready var banner: Label = $Banner
@onready var damage_flash: ColorRect = $DamageFlash
@onready var game_over_panel: Control = $GameOver
@onready var final_score_label: Label = $GameOver/Box/FinalScore
@onready var restart_button: Button = $GameOver/Box/RestartButton


func _ready() -> void:
	game_over_panel.visible = false
	restart_button.pressed.connect(func() -> void: restart_requested.emit())


func set_health(current: int, maximum: int) -> void:
	health_label.text = "INTEGRITY %d%%" % roundi(100.0 * current / maximum)


func set_score(score: int) -> void:
	score_label.text = "DEBT PAID %d CR" % score


func show_wave(wave: int) -> void:
	wave_label.text = "BILLING CYCLE %d" % wave
	banner.text = "BILLING CYCLE %d" % wave
	# A Tween animates a property over time: show the banner, hold, then fade it out.
	banner.modulate.a = 1.0
	var tween: Tween = create_tween()
	tween.tween_interval(1.2)
	tween.tween_property(banner, "modulate:a", 0.0, 0.6)


func flash_damage() -> void:
	damage_flash.color.a = 0.35
	var tween: Tween = create_tween()
	tween.tween_property(damage_flash, "color:a", 0.0, 0.3)


func show_game_over(score: int, wave: int) -> void:
	final_score_label.text = "Debt paid: %d CR\nSurvived to cycle %d" % [score, wave]
	game_over_panel.visible = true
	restart_button.grab_focus()
