extends CharacterBody3D

const SPEED = 6.0
const JUMP_VELOCITY = 4.5
const MOUSE_SENSITIVITY = 0.002
const TOUCH_SENSITIVITY = 0.003

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var can_shoot = true
var fire_rate = 0.15
var is_reloading = false

@onready var camera = $Camera3D
@onready var weapon = $Camera3D/Weapon

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	GameState.health_changed.connect(_on_health_changed)

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		camera.rotate_x(-event.relative.y * MOUSE_SENSITIVITY)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)

func _physics_process(delta):
	if GameState.is_game_over:
		return
	
	if not is_on_floor():
		velocity.y -= gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()

func _process(_delta):
	if Input.is_action_just_pressed("reload"):
		reload_weapon()
	
	if Input.is_action_pressed("shoot") and can_shoot and not is_reloading:
		shoot()

func shoot():
	if GameState.shoot():
		can_shoot = false
		weapon.shoot()
		await get_tree().create_timer(fire_rate).timeout
		can_shoot = true

func reload_weapon():
	if is_reloading:
		return
	
	if GameState.reserve_ammo <= 0:
		return
	
	is_reloading = true
	weapon.reload()
	await get_tree().create_timer(1.5).timeout
	GameState.reload()
	is_reloading = false

func _on_health_changed(_health: float):
	pass