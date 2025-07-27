extends Node2D

@onready var parent = $".."
@export var lookahead_distance: float = 80.0
@export var smooth_speed: float = 5.0
@export var flip_threshold : float = 32.0

var current_direction : int = 0
var previous_position : Vector2 = Vector2.ZERO
var accumulated_opposite_distance : float = 0
var target_offset : Vector2 = Vector2.ZERO
var velocity := Vector2.ZERO

func _ready(): previous_position = parent.global_position

func _physics_process(delta: float) -> void:
	velocity = parent.velocity
	
	var current_pos = parent.global_position
	var delta_x = current_pos.x - previous_position.x
	
	if delta_x != 0:
		var movement_direction = sign(delta_x)
		if movement_direction != current_direction:
			accumulated_opposite_distance += abs(delta_x)
			if accumulated_opposite_distance >= flip_threshold:
				current_direction = movement_direction
				accumulated_opposite_distance = 0.0
		else:
			accumulated_opposite_distance = 0.0

	previous_position = current_pos
	
	target_offset = Vector2(current_direction * lookahead_distance, 0)
	global_position = global_position.lerp(parent.global_position + target_offset, smooth_speed * delta)
