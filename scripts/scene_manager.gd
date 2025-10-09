extends Node
class_name SceneManager

@onready var button_prompt: InteractionPrompt = $UI/ButtonPrompt
@onready var cutscene_manager: CutsceneManager = $CutsceneManager
@onready var black_fade: ColorRect = $UI/PanelContainer/Black_Fade
@onready var start_prompt: Label = $UI/PanelContainer/Start_Prompt
@onready var end_note: Label = $UI/PanelContainer/End_Note
@onready var spawn_position: Node2D = $CutsceneManager/SpawnPosition
@onready var end_level_roadsign: EndLevelRoadsign = $CutsceneManager/EndLevelRoadsign
@onready var end_target_position: Node2D = $CutsceneManager/EndTargetPosition
@onready var sun: Sun = $SunLayer/Sun
@onready var player: CharacterBody2D = $Player

var game_started = false
var current_day: int = 1
var time_left: int = 24
#var player : Player
var camera: Camera2D
var cutscene_active: bool = false
var game_ready: bool = false
var label_tween: Tween = null
var current_time: float = 6.0
var spawn_rules
var spawn_grid := []
var props := {}
var tile_size := 16

var data := {
	"name": null,
	"biome": null,
	"scene_size": null,
	"save_data": null
}

var scene_save_data := {}

signal saving(save_data: Dictionary)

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
	load_timer.connect("timeout", _start_game)

func connect_to_interactable(interactable: Interactable):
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

func _on_interacted(interactable: InteractableResource):
	print('interacted with ', interactable.id)
	var added_time = interactable.cost.get('time')
	sun.move_by_hours(added_time)
	current_time = current_time + added_time
	pass

func _on_cutscene_ended():
	game_started = true

func _start_game():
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
	#save_data()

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
			label_tween.tween_property(start_prompt, "modulate:a", 0.0, 1.5)
			cutscene_manager.start_intro_sequence()
			get_viewport().set_input_as_handled()

func load_level(scene_data: Dictionary):
	data = scene_data
	#data.name = scene_data.get("name")
	#data.biome = scene_data.get("biome")
	#data.scene_size = scene_data.get("scene_size")
	#data.save_data = scene_data.get("save_data")
	if FileAccess.file_exists("res://data/names/biome_rules_plains.json"):
		#var spawn_rules_file = FileAccess.open("res://data/names/biome_rules_plains.json", FileAccess.READ)
		spawn_rules = JSON.parse_string(FileAccess.get_file_as_string("res://data/names/biome_rules_plains.json"))
	RngManager.setup_scene_rng(data.name)
	spawn_grid.resize(spawn_rules.scene_size.get(data.scene_size).width / tile_size)
	print(spawn_grid.size())
	populate()
	load_data(data.get("save_data"))

func populate():
	var min_assets = spawn_rules.scene_size.get(data.scene_size).asset_count.min
	var max_assets = spawn_rules.scene_size.get(data.scene_size).asset_count.max
	print("asset count range is: %d - %d" % [min_assets, max_assets])
	var asset_count = RngManager.prop_rng.randi_range(min_assets, max_assets)
	print("actual asset count is: %d" % asset_count)
	for i in range(100):
		var prop = generate_prop()
		var tile = int(prop.posX / 16)
		if spawn_grid[tile]:
			print('Collision')
		else:
			spawn_grid[tile] = prop
		print(spawn_grid[tile])
		props.get_or_add(prop.id, {"posX": prop.posX, "type": prop.prop_type})
	print(JSON.stringify(props, "\t"))

func load_data(save_data):
	if save_data == null:
		print("no savedata existing")
		return

func save_data(save_data):
	pass

func generate_prop() -> Dictionary:
	var id = str(RngManager.prop_rng.randi()).pad_zeros(10)
	var posX = RngManager.prop_rng.randf() * 16000 # data.scene_size
	var prop_type = generate_prop_type()
	
	var prop_data = {
		"id": id,
		"posX": posX,
		"prop_type": prop_type
	}
	return prop_data

func generate_prop_type():
	var prop_type = ""
	var types = spawn_rules.outskirts_far.deco.flora as Array
	var total_probability = 0.0
	for type in types:
		total_probability += type.probability
	var roll = RngManager.prop_rng.randf() * total_probability
	var cumulative = 0.0
	
	for type in types:
		cumulative += type.probability
		if roll <= cumulative:
			prop_type = type.asset_path
			return prop_type
	return prop_type
