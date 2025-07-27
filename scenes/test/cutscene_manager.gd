extends Node2D
class_name CutsceneManager

@onready var start_target_position: Node2D = $StartTargetPosition
@onready var end_target_position: Node2D = $EndTargetPosition
@onready var player: Player = $"../Player"
@onready var color_rect: TextureRect = $"../UI/PanelContainer/Radial_Fade"

@export var walk_duration := 5.0
var cutscene_active := false
signal cutscene_ended

func start_intro_sequence():
	if cutscene_active: return
	cutscene_active = true
	var movement_tween = get_tree().create_tween()
	var color_tween = get_tree().create_tween()
	movement_tween.tween_property(player, "global_position", start_target_position.global_position, walk_duration)
	color_tween.tween_property(color_rect, "modulate:a", 0.0, walk_duration)
	movement_tween.tween_callback(Callable(self, "end_cutscene"))
	
func start_outro_sequence():
	if cutscene_active: return
	cutscene_active = true
	var movement_tween = get_tree().create_tween()
	var color_tween = get_tree().create_tween()
	movement_tween.tween_property(player, "global_position", end_target_position.global_position, walk_duration)
	color_tween.tween_property(color_rect, "modulate:a", 1.0, walk_duration)
	movement_tween.tween_callback(Callable(self, "end_cutscene"))
	
func end_cutscene():
	cutscene_active = false
	emit_signal("cutscene_ended")
