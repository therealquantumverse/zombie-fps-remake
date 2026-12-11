extends CharacterBody3D

var health: int = 100
var speed: float = 2.5
var damage: int = 15
var attack_range: float = 2.0
var attack_cooldown: float = 1.0
var can_attack: bool = true
var target: Node3D = null
var nav_agent: NavigationAgent3D

@onready var mesh = $MeshInstance3D
@onready var animation_player = $AnimationPlayer

func _ready():
	nav_agent = $NavigationAgent3D
	target = get_tree().get_first_node_in_group("player")
	collision_layer = 2
	collision_mask = 1

func _physics_process(_delta):
	if target and GameState.health > 0:
		nav_agent.target_position = target.global_position
		
		if not nav_agent.is_navigation_finished():
			var next_path_position = nav_agent.get_next_path_position()
			var direction = (next_path_position - global_position).normalized()
			direction.y = 0
			velocity = direction * speed
			look_at(global_position + direction, Vector3.UP)
		else:
			velocity = Vector3.ZERO
		
		var distance = global_position.distance_to(target.global_position)
		if distance <= attack_range and can_attack:
			attack()
	
	move_and_slide()

func take_damage(amount: int, hit_position: Vector3):
	health -= amount
	
	if health <= 0:
		die()
	else:
		flash_red()

func attack():
	can_attack = false
	GameState.take_damage(damage)
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

func die():
	GameState.add_kill()
	GameState.add_score(100)
	queue_free()

func flash_red():
	var tween = create_tween()
	tween.tween_property(mesh, "material_override:albedo_color", Color.RED, 0.1)
	tween.tween_property(mesh, "material_override:albedo_color", Color(0.2, 0.8, 0.2), 0.1)