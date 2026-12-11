extends Node

var score: int = 0
var kills: int = 0
var wave: int = 1
var health: float = 100.0
var max_health: float = 100.0
var ammo: int = 30
var max_ammo: int = 30
var reserve_ammo: int = 90
var is_game_over: bool = false
var is_paused: bool = false

signal score_changed(new_score: int)
signal kills_changed(new_kills: int)
signal wave_changed(new_wave: int)
signal health_changed(new_health: float)
signal ammo_changed(current: int, reserve: int)
signal game_over

func add_score(points: int):
	score += points
	score_changed.emit(score)

func add_kill():
	kills += 1
	kills_changed.emit(kills)

func set_wave(new_wave: int):
	wave = new_wave
	wave_changed.emit(wave)

func take_damage(damage: float):
	health = max(0, health - damage)
	health_changed.emit(health)
	if health <= 0 and not is_game_over:
		is_game_over = true
		game_over.emit()

func heal(amount: float):
	health = min(max_health, health + amount)
	health_changed.emit(health)

func shoot():
	if ammo > 0:
		ammo -= 1
		ammo_changed.emit(ammo, reserve_ammo)
		return true
	return false

func reload():
	if reserve_ammo > 0 and ammo < max_ammo:
		var needed = max_ammo - ammo
		var to_reload = min(needed, reserve_ammo)
		ammo += to_reload
		reserve_ammo -= to_reload
		ammo_changed.emit(ammo, reserve_ammo)
		return true
	return false

func reset():
	score = 0
	kills = 0
	wave = 1
	health = max_health
	ammo = max_ammo
	reserve_ammo = 90
	is_game_over = false
	is_paused = false
	score_changed.emit(score)
	kills_changed.emit(kills)
	wave_changed.emit(wave)
	health_changed.emit(health)
	ammo_changed.emit(ammo, reserve_ammo)