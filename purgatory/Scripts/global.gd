extends Node

# Global Variables
var dtime : float = 60
var money : int = 0

# Player
var player : CharacterBody3D

# UI
var pause_menu : bool

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(delta: float) -> void:
	# Get dtime
	dtime = delta * 60
	
	# Pause if needed
	if pause_menu:
		get_tree().paused = true
	else:
		get_tree().paused = false
	
	# Debug quit
	if Input.is_action_just_pressed("quit"):
		get_tree().quit()

# Global functions
func mean(nums : Array, weight : Array):
	var total : float = 0
	var total_weight : float = 0
	for i in nums.size():
		total += nums[i] * weight[i]
		total_weight += weight[i]
	return (total / total_weight)
