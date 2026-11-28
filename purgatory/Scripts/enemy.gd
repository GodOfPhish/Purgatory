extends CharacterBody3D

# Movement stuff
@onready var ray : RayCast3D = $RayCast
var spd : float = 4
var grav : float = 0.15
var stop_dist : float = 10

# Attack stuff
var bullet = preload("res://Scenes/enemy_bullet.tscn")
var stagger_timer : float = 0
var atk_time : float = 120
var atk_timer : float = 0
var bullet_spd : float = 0.1
var bullet_dmg : float = 10

# Health stuff
var health = 100

func _ready() -> void:
	atk_timer = atk_time

func _physics_process(_delta) -> void:
	# Check if dead
	if health <= 0:
		Global.money += randi_range(50, 75)
		queue_free()
	
	# Find if colliding with the floor
	if !is_on_floor():
		# If not on the floor, check height above ground
		if !ray.is_colliding():
			velocity.y -= grav
		else:
			velocity.y = 0
	
	# Look towards the player
	look_at(Global.player.global_position)
	
	# Figure out if too far from the player
	if global_position.distance_to(Global.player.global_position) >= stop_dist:
		# Find direction and move if too far from the player
		var dir := global_position.direction_to(Global.player.global_position).normalized()
		velocity.x = dir.x * spd * Global.dtime
		velocity.z = dir.z * spd * Global.dtime
	else:
		# If close enough to the player, count down to firing
		if stagger_timer <= 0:
			if atk_timer >= 0:
				atk_timer -= 1 * Global.dtime
				# If the time is ripe, fire!
				if atk_timer <= 0:
					var new_bullet = bullet.instantiate()
					new_bullet.par = self
					new_bullet.dir = global_position.direction_to(Global.player.global_position).normalized()
					new_bullet.spd = bullet_spd
					new_bullet.dmg = bullet_dmg
					new_bullet.top_level = true
					add_child(new_bullet)
					new_bullet.global_position = Vector3(global_position.x, global_position.y, global_position.z)
					atk_timer = atk_time
		else:
			stagger_timer -= 1 * Global.dtime
		# If close enough to the player, stop moving
		velocity.x = move_toward(velocity.x, 0, spd)
		velocity.z = move_toward(velocity.z, 0, spd)

	move_and_slide()
