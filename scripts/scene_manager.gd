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
@onready var prop_container: Node2D = $PropContainer

var rule_path = "res://data/names/biome_rules_%s.json"
var game_started = false
var current_day: int = 1
var time_left: int = 24
#var player : Player
var camera: Camera2D
var cutscene_active: bool = false
var game_ready: bool = false
var label_tween: Tween = null
var current_time: float = 6.0
var spawn_rules := {}
var spawn_grid := []
var props : Dictionary
var tile_size := 16

var region_details: Array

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
	cutscene_manager.connect("cutscene_ended", _on_cutscene_ended)
	end_level_roadsign.connect("player_entered", _on_entered_interactable)
	end_level_roadsign.connect("player_exited", _on_exited_interactable)
	end_level_roadsign.connect("end_level", _end_level)
	var load_timer = get_tree().create_timer(1)
	load_timer.connect("timeout", _start_game)
	load_level(GameManager.current_scene_data)
	for interactable in get_tree().get_nodes_in_group("interactables"):
		connect_to_interactable(interactable)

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
	spawn_rules = JSON.parse_string(FileAccess.get_file_as_string(rule_path % data.biome))
	RngManager.setup_scene_rng(data.name)
	setup_areas(data.scene_size)
	
	for i in range(int(spawn_rules.scene_size.get(data.scene_size).width / tile_size)):
		spawn_grid.append({})

	populate()
	load_data(data.get("save_data"))

func setup_areas(scene_size):
	var scene_size_details = spawn_rules.scene_size.get(scene_size)
	var scene_layout: Array = scene_size_details.layout
	var current_start_coord = 0
	
	for region_idx in scene_layout.size():
		var region_name = scene_layout[region_idx].name
		var region_width = scene_layout[region_idx].fraction * scene_size_details.width
		var start_coord = current_start_coord
		var end_coord = current_start_coord + region_width
		current_start_coord = end_coord
		
		region_details.append(
		{
			'name' : region_name,
			'width': region_width,
			'start': start_coord,
			'end': end_coord
		})
	Debug.log(JSON.stringify(region_details, '\t', false), self)

func populate():
	var scene_size_configs = spawn_rules.scene_size.get(data.scene_size)
	#var min_assets = scene_size_configs.asset_count.min
	#var max_assets = scene_size_configs.asset_count.max
	#var asset_count = RngManager.prop_rng.randi_range(min_assets, max_assets)
	#Debug.log("actual asset count is: %d" % asset_count, self)
	
	#select region
	for region in region_details:
		var region_spawn_rules = spawn_rules.region.get(region.name)
		var base_asset_count = RngManager.prop_rng.randi_range(
			scene_size_configs.assets_per_region_base.min, 
			scene_size_configs.assets_per_region_base.max
		)
		var spawn_count = int(base_asset_count * region_spawn_rules.prop_density)
		Debug.log("spawn count for region %s: %d" %[region.name, spawn_count], self)
		for i in range(spawn_count):
			var prop = generate_prop(region.start, region.end)
			var tile = int(prop.posX / 16)
			if spawn_grid[tile].is_empty():
				spawn_grid[tile].get_or_add(prop.posX, prop)
				props.get_or_add(prop.id, {"posX": prop.posX, "type": prop.prop_type})
			else:
				# TODO: handle collision
				Debug.log('Collision at tile %d' % tile, self)
			#props.get_or_add(prop.id, {"posX": prop.posX, "type": prop.prop_type})
	Debug.log('final prop count placed: %d' % props.keys().size(), self)
	#Debug.log(JSON.stringify(props, "\t", false), self)
	spawn_props(props)

func spawn_props(props : Dictionary):
	for prop in props.keys():
		# dynamic loading disabled for now, due to not all assets being implemented yet
		# var asset = load(prop.type) 
		var asset : PackedScene = load("res://scenes/pine.tscn")
		var instance : Node2D = asset.instantiate()
		instance.global_position.x = props[prop].posX
		prop_container.add_child(instance)
		# instantiate here?

func load_data(saved_data):
	if saved_data == null:
		Debug.log("no savedata existing", self)
		return

func save_data(data_to_save):
	pass

func generate_prop(pos_x_min, pos_x_max) -> Dictionary:
	var id = str(RngManager.prop_rng.randi()).pad_zeros(10)
	var posX = RngManager.prop_rng.randf_range(pos_x_min, pos_x_max)# * spawn_rules.scene_size.get(data.scene_size).width
	var prop_type = generate_prop_type()
	
	var prop_data = {
		"id": id,
		"posX": posX,
		"prop_type": prop_type
	}
	return prop_data

func generate_prop_type():
	var prop_type = ""
	var types = spawn_rules.region.outskirts_far.natural.deco as Array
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
