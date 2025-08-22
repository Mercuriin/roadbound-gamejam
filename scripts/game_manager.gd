class_name GameManager
extends Node

@onready var button_prompt: InteractionPrompt = $UI/ButtonPrompt
@onready var cutscene_manager: CutsceneManager = $CutsceneManager
@onready var black_fade: ColorRect = $UI/PanelContainer/Black_Fade
@onready var start_prompt: Label = $UI/PanelContainer/Start_Prompt
@onready var end_note: Label = $UI/PanelContainer/End_Note
@onready var spawn_position: Node2D = $CutsceneManager/SpawnPosition
@onready var end_level_roadsign: EndLevelRoadsign = $CutsceneManager/EndLevelRoadsign
@onready var end_target_position: Node2D = $CutsceneManager/EndTargetPosition
@onready var sun: Sun = $SunLayer/Sun

var game_started = false
var current_day : int = 1
var time_left: int = 24
var player : Player
var camera : Camera2D
var cutscene_active : bool = false
var game_ready: bool = false
var label_tween: Tween = null
var current_time: float = 6.0

func _ready():
	await get_tree().process_frame
	player = get_tree().get_nodes_in_group("player").front() as Player
	if player:
		print('player registered')
		camera = player.get_node_or_null("LookAhead/Camera2D")
		player.global_position = spawn_position.global_position - Vector2(100, 0)
		end_target_position.global_position = end_level_roadsign.global_position + Vector2(100, 0)
		player.inventory.set('time', 24)
		print(player.inventory.get_or_add('time'))
		if camera:
			camera.limit_left = (spawn_position.global_position.x + player.global_position.x) / 2
			camera.limit_right = (end_target_position.global_position.x + end_level_roadsign.global_position.x) / 2
	for interactable in get_tree().get_nodes_in_group("interactables"):
		connect_to_interactable(interactable)
	cutscene_manager.connect("cutscene_ended", _on_cutscene_ended)
	end_level_roadsign.connect("player_entered", _on_entered_interactable)
	end_level_roadsign.connect("player_exited", _on_exited_interactable)
	end_level_roadsign.connect("end_level", _end_level)
	var load_timer = get_tree().create_timer(1)
	load_timer.connect("timeout", _load_game)
	
func connect_to_interactable(interactable : Interactable):
	if not interactable.is_connected("player_entered", _on_entered_interactable):
		interactable.connect("player_entered", _on_entered_interactable)
		pass
	if not interactable.is_connected("player_exited", _on_exited_interactable):
		interactable.connect("player_exited", _on_exited_interactable)
		pass
	if not interactable.resource.is_connected("interacted", _on_interacted):
		interactable.resource.connect("interacted", _on_interacted)
		

func _on_entered_interactable(interactable):
	print('entered')
	button_prompt.setup(interactable)
	if player.is_connected("interaction_progressed", button_prompt._on_interaction_progressed):
		player.disconnect("interaction_progressed", button_prompt._on_interaction_progressed)
		player.disconnect("interaction_stopped", button_prompt._on_interaction_stopped)
	#button_prompt.interactable = interactable
	player.connect("interaction_progressed", button_prompt._on_interaction_progressed)
	player.connect("interaction_stopped", button_prompt._on_interaction_stopped)
	button_prompt.visible = true
	
func _on_exited_interactable(interactable):
	if player.is_connected("interaction_progressed", button_prompt._on_interaction_progressed):
		player.disconnect("interaction_progressed", button_prompt._on_interaction_progressed)
		player.disconnect("interaction_stopped", button_prompt._on_interaction_stopped)
	button_prompt.interactable = null
	button_prompt.visible = false

func _on_interacted(interactable : InteractableResource):
	print('interacted with ', interactable.id)
	var added_time = interactable.cost.get('time')
	sun.move_by_hours(added_time)
	current_time = current_time + added_time
	pass

func _on_cutscene_ended():
	game_started = true

func _load_game():
	var color_tween = get_tree().create_tween()
	color_tween.tween_property(black_fade, "modulate:a", 0.0, 5)
	color_tween.tween_callback(_set_game_ready)

func _set_game_ready():
	game_ready = true
	label_tween = create_tween().set_loops()
	label_tween.tween_property(start_prompt, "modulate:a", 1.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	label_tween.tween_property(start_prompt, "modulate:a", 0.4, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _end_level():
	print("ending initiated")
	game_ready = false
	cutscene_active = true
	cutscene_manager.start_outro_sequence()
	cutscene_manager.connect("cutscene_ended", _fade_to_black)

func _fade_to_black():
	print("fading to black")
	var color_tween = get_tree().create_tween()
	color_tween.tween_property(black_fade, "modulate:a", 1.0, 3)
	color_tween.tween_property(end_note, "modulate:a", 1.0, 3)
	cutscene_manager.disconnect("cutscene_ended", _fade_to_black)

func _input(event: InputEvent) -> void:
	if !game_ready: return
	if event.is_action("left") or event.is_action("right") or event.is_action("interact"):
		if !game_started:
			if label_tween and label_tween.is_valid():
				label_tween.kill()
			label_tween = create_tween()
			label_tween.tween_property(start_prompt,"modulate:a", 0.0, 1.5)
			cutscene_manager.start_intro_sequence()
			get_viewport().set_input_as_handled()
