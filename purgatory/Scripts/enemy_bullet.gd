extends Node3D

# Relationship variables
var par : CharacterBody3D

# Movement variables
var spd : float
var dir : Vector3

# Attack Variables
@onready var hitbox = $Hitbox
@onready var hurtbox = $Hurtbox
@onready var nonparry_mesh = $MeshNonparried
@onready var parry_mesh = $MeshParried
var just_parried
var parried : bool
var dmg

func _process(_float) -> void:
	# Check if just parried
	if just_parried:
		var player_dir_facing = -Global.player.global_transform.basis.z
		player_dir_facing = player_dir_facing.normalized()
		var x_shift : float = player_dir_facing.z * [-1, 1].pick_random()
		var z_shift : float = player_dir_facing.x * [-1, 1].pick_random()
		var bonk_max : float = 1
		var bonk_min : float = 0.95
		var shift_max : float = 0.1
		var shift_min : float = 0.05
		nonparry_mesh.hide()
		parry_mesh.show()
		just_parried = false
		parried = true
		hitbox.set_collision_layer_value(4, true)
		hitbox.set_collision_layer_value(5, false)
		hitbox.set_collision_mask_value(1, false)
		hitbox.set_collision_mask_value(3, true)
		spd *= 2.5
		dmg *= 2
		dir = Vector3(-sign(dir.x) * x_shift * randf_range(bonk_min, bonk_max),
		-dir.y + (randf_range(shift_max, shift_min) * [-1, 1].pick_random()),
		-sign(dir.z) * z_shift * randf_range(bonk_min, bonk_max))
	
	# Shift towars ideal direction if the conditions are right
	if parried:
		var dist_cutoff : float = 2.5
		var dist_away : float = global_position.distance_to(par.global_position)
		var ideal_dir : Vector3 = global_position.direction_to(par.global_position)
		if dist_away >= dist_cutoff:
			var weight = [100 / global_position.distance_to(par.global_position), 1]
			dir = Vector3(Global.mean([dir.x, ideal_dir.x], weight),
			Global.mean([dir.y, ideal_dir.y], weight),
			Global.mean([dir.z, ideal_dir.z], weight))
		elif dist_away >= (dist_cutoff / 2) and dist_away <= dist_cutoff:
			var weight = [25 * sqrt(global_position.distance_to(par.global_position)), 10]
			dir = Vector3(Global.mean([dir.x, ideal_dir.x], weight),
			Global.mean([dir.y, ideal_dir.y], weight),
			Global.mean([dir.z, ideal_dir.z], weight))
	
	# Look towards the player
	look_at(Global.player.global_position)
	
	# Move
	global_position.x += spd * dir.x * Global.dtime
	global_position.y += spd * dir.y * Global.dtime
	global_position.z += spd * dir.z * Global.dtime

func _on_hitbox_area_entered(area: Area3D) -> void:
	var parent = area.get_parent()
	if parent != null:
		if parent.get_collision_layer_value(1):
			queue_free()
		if parent.get_collision_layer_value(3) and parried:
			parent.health -= dmg
			parent.stagger_timer = 30
			queue_free()

func _on_hitbox_body_entered(body: Node3D) -> void:
	if body is StaticBody3D:
		if body.get_collision_layer_value(2):
			queue_free()
