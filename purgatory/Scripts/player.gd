extends CharacterBody3D

# Onready variables
@onready var cam = $Camera
@onready var ray = $Camera/RayCast

# Movement stuff
var dir : Vector3
var spd : float = 8
var jump_velocity : float = 4
var grav : float = 0.15

# Interaction stuff
var target

func _ready() -> void:
	Global.player = self
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

# Camera stuff
var mouse_sensitivity = 0.1
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotation_degrees.y -= event.screen_relative.x * mouse_sensitivity
		cam.rotation_degrees.x -= event.screen_relative.y * mouse_sensitivity
		cam.rotation_degrees.x = clamp(cam.rotation_degrees.x, -90, 90)

func _physics_process(_delta) -> void:
	# Find if colliding with the floor
	if is_on_floor():
		# Find if the jump button is pressed
		if Input.is_action_just_pressed("jump"):
			# Add jump velocity
			velocity.y += jump_velocity
	else:
		# If not on the floor, subtract gravity
		velocity.y -= grav
	
	# Get possible interaction object
	if ray.is_colliding():
		target = ray.get_collider()
		if target is Area3D:
			# Check if the player is pressing left click
			if Input.is_action_just_pressed("left_click"):
				# Check if the player is parrying
				if target.get_collision_layer_value(5):
					# If so, parry the bullet
					var par = target.get_parent()
					# Check if parried first
					if !par.parried:
						par.just_parried = true
			# Check if the player is pressing right click
			if Input.is_action_just_pressed("right_click"):
				# Check if the player is deflecting
				if target.get_collision_layer_value(5) or target.get_collision_layer_value(6):
					# If so, deflect the bullet
					var par = target.get_parent()
					par.queue_free()
	
	# Find direction
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	dir = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	# Shmoove if moving
	if dir:
		velocity.x = dir.x * spd * Global.dtime
		velocity.z = dir.z * spd * Global.dtime
	else:
		velocity.x = move_toward(velocity.x, 0, spd)
		velocity.z = move_toward(velocity.z, 0, spd)

	move_and_slide()
