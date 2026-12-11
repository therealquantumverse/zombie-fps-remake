extends Node3D

const ZOMBIE_SCENE = preload("res://scenes/Zombie.tscn")
const SPAWN_RADIUS = 25.0
const SPAWN_DELAY = 2.0

var zombies_per_wave: int = 5
var zombies_alive: int = 0
var zombies_killed_this_wave: int = 0
var wave_active: bool = false

@onready var spawn_timer = $SpawnTimer

func _ready():
	GameState.game_over.connect(_on_game_over)
	GameState.kills_changed.connect(_on_kill_changed)
	spawn_timer.timeout.connect(_spawn_zombie)

func _process(_delta):
	if not wave_active and GameState.health > 0:
		zombies_killed_this_wave = 0
		zombies_alive = 0
		wave_active = true
		GameState.set_wave(GameState.wave + 1)
		zombies_per_wave = 5 + (GameState.wave - 1) * 2
		start_wave()

func start_wave():
	for i in range(zombies_per_wave):
		await get_tree().create_timer(SPAWN_DELAY).timeout
		if GameState.health > 0:
			spawn_zombie()

func spawn_zombie():
	var zombie = ZOMBIE_SCENE.instantiate()
	var player = get_tree().get_first_node_in_group("player")
	
	if player:
		var angle = randf() * TAU
		var spawn_pos = player.global_position + Vector3(cos(angle), 0, sin(angle)) * SPAWN_RADIUS
		zombie.global_position = spawn_pos
	
	get_tree().current_scene.add_child(zombie)
	zombies_alive += 1

func _spawn_zombie():
	pass

func _on_kill_changed(_kills: int):
	zombies_alive -= 1
	zombies_killed_this_wave += 1
	
	if zombies_killed_this_wave >= zombies_per_wave:
		wave_active = false

func _on_game_over():
	wave_active = false