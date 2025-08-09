extends Control

@onready var progress_bar: TextureProgressBar = $TextureProgressBar

@export var duration : float = 2
@export var offset : Vector2 = Vector2.ZERO
@export var interactable : Interactable
var total_interaction_duration : float = 0.0

func _physics_process(delta):
	if not interactable: return
	var target_global_pos = interactable.get_global_transform_with_canvas().origin + offset
	position = target_global_pos

func _on_interaction_progressed(delta:float, player_inventory, player_stats):
	if interactable.used: return
	handle_interaction(delta)
	if total_interaction_duration >= interactable.interaction_duration:
		print("interacted")
		interactable.interact(player_inventory, player_stats)
		visible = false
		stop_interaction()
	
func _on_interaction_stopped():
	stop_interaction()

func handle_interaction(delta):
	if interactable.used: return
	total_interaction_duration += delta
	progress_bar.value = total_interaction_duration / interactable.interaction_duration

func stop_interaction():
	total_interaction_duration = 0
	progress_bar.value = 0
