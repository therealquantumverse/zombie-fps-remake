extends CanvasLayer

@onready var score_label: Label = $ScoreLabel
@onready var health_bar: ProgressBar = $HealthBar
@onready var ammo_label: Label = $AmmoLabel
@onready var wave_label: Label = $WaveLabel
@onready var game_over_panel: Panel = $GameOverPanel
@onready var final_score_label: Label = $GameOverPanel/FinalScoreLabel
@onready var final_kills_label: Label = $GameOverPanel/FinalKillsLabel
@onready var restart_button: Button = $GameOverPanel/RestartButton

func _ready():
	GameState.score_changed.connect(_update_score)
	GameState.health_changed.connect(_update_health)
	GameState.ammo_changed.connect(_update_ammo)
	GameState.wave_changed.connect(_update_wave)
	GameState.game_over.connect(_show_game_over)
	
	_update_score(GameState.score)
	_update_health(GameState.health)
	_update_ammo(GameState.ammo, GameState.reserve_ammo)
	_update_wave(GameState.wave)

func _update_score(score: int):
	score_label.text = "SCORE: %d" % score

func _update_health(health: float):
	health_bar.value = health

func _update_ammo(current: int, reserve: int):
	ammo_label.text = "%d / %d" % [current, reserve]

func _update_wave(wave: int):
	wave_label.text = "WAVE %d" % wave

func _show_game_over():
	game_over_panel.visible = true
	final_score_label.text = "SCORE: %d" % GameState.score
	final_kills_label.text = "KILLS: %d" % GameState.kills
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_restart_pressed():
	GameState.reset()
	get_tree().reload_current_scene()