extends Node3D

@onready var raycast = $RayCast3D
@onready var muzzle_flash = $MuzzleFlash
@onready var gun_mesh = $GunMesh

func shoot():
	muzzle_flash.visible = true
	await get_tree().create_timer(0.05).timeout
	muzzle_flash.visible = false
	
	raycast.force_raycast_update()
	if raycast.is_colliding():
		var collider = raycast.get_collider()
		if collider and collider.has_method("take_damage"):
			collider.take_damage(50, raycast.get_collision_point())

func reload():
	pass