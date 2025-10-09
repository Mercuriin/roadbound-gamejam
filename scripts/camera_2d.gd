extends Camera2D

#@export var player: Player

@export_category("Improved_Smoothing")
@export var smoothing : bool
@export_range(1, 10) var smoothing_distance : int = 8
var weight : float

func _ready():
	weight = float(11 - smoothing_distance) / 100
#
#func _physics_process(delta: float) -> void:
	#var camera_position : Vector2
	#camera_position = player.global_position
	#global_position = camera_position.floor()
