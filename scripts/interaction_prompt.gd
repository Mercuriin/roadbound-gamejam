extends Control
class_name InteractionPrompt

@onready var progress_bar: TextureProgressBar = $TextureProgressBar

@export var duration : float = 2
@export var offset : Vector2 = Vector2.ZERO
@export var interactable : Interactable
@onready var cost: HBoxContainer = $Cost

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

func setup(_interactable):
	interactable = _interactable
	print('setting up')
	var children = cost.get_children()
	# slightly convoluted way to map out the cost to the ui-icons
	for n in children.size():
		if n >= interactable.cost.size():
			children[n].hide()
			continue

		if interactable.cost.values().get(n) <= 0:
			cost.get_child(n).hide()
		else:
			print('index is: ', n)
			cost.get_child(n).show()
		var icon = cost.get_child(n) as ResourceIcon
		icon.set_sprite(icon.resource_type.get(interactable.cost.keys().get(n), -1))
		icon.set_amount(interactable.cost.values().get(n))
