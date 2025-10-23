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
@onready var landscape_container: Node2D = $LandscapeContainer

var rule_path = "res://data/names/biome_rules_%s.json"
var props_path = "res://data/names/props.json"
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
var landscape_grid := []
var props : Dictionary
var landscapes_by_type : Dictionary
var tile_size := 16
var max_spawn_retrys := 2

var region_details: Array

var data := {
	"name": null,
	"biome": null,
	"scene_size": null,
	"save_data": null
}

var scene_save_data := {}

signal saving(save_data: Dictionary)
signal end_level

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
	for prop in get_tree().get_nodes_in_group("savables"):
		connect_to_savable(prop)
	end_level.connect(GameManager.load_next_scene)

func connect_to_savable(savable: Node2D):
	if not savable.is_connected("saved", _on_prop_saved):
		savable.connect("saved", _on_prop_saved)
	pass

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
	var added_time = interactable.cost.get('time')
	sun.move_by_hours(added_time)
	current_time = current_time + added_time
	pass

func _on_prop_saved(name, state):
	print('changed state of %s to %s' % [name, state])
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
	save_data()

func _fade_to_black():
	print("fading to black")
	var color_tween = get_tree().create_tween()
	color_tween.tween_property(black_fade, "modulate:a", 1.0, 3)
	color_tween.tween_property(end_note, "modulate:a", 1.0, 3)
	cutscene_manager.disconnect("cutscene_ended", _fade_to_black)
	color_tween.finished.connect(send_end_level_signal)
	#end_level.emit()

func send_end_level_signal():
	end_level.emit()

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
		landscape_grid.append({})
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
	#Debug.log(JSON.stringify(region_details, '\t', false), self)

func populate():
	var scene_size_configs = spawn_rules.scene_size.get(data.scene_size)

	# Select region
	for region in region_details:
		var region_spawn_rules = spawn_rules.region.get(region.name)
		
		# Setup landscapes layer
		var landscape_count = RngManager.prop_rng.randi_range(
			region_spawn_rules.landscapes.min,
			region_spawn_rules.landscapes.max
		)
		
		for i in range(landscape_count):
			var landscape = generate_landscape(region)
			var tile = int(landscape.posX / tile_size)
			var affected_tile_radius = landscape.size / tile_size / 2 #divide by half-width
			var affected_from = tile - affected_tile_radius
			var affected_to = tile + affected_tile_radius
			var can_spawn = true
			print('affected %d tiles from %d to %d' % [affected_tile_radius*2, affected_from, affected_to])
			for affected_tile in range(affected_from, affected_to):
				if not landscape_grid[affected_tile].is_empty():
					can_spawn = false
					break
			if can_spawn:
				for affected_tile in range(affected_from, affected_to):
					#mark with type
					# TODO: double check if adding marks like this is fine
					landscape_grid[affected_tile].get_or_add(landscape.path, landscape)
				
				landscape_grid[tile].get_or_add(landscape.posX, landscape)

				var landscape_type_slot : Dictionary = landscapes_by_type.get_or_add(landscape.type, {}) as Dictionary
				landscape_type_slot.get_or_add(landscape.id, {
					"posX": landscape.posX, 
					"path": landscape.path, 
					"pos_start": landscape.pos_start, 
					"pos_end": landscape.pos_end,
					"size": landscape.size
				})

		# Setup default prop spawn layer
		var base_asset_count = RngManager.prop_rng.randi_range(
			scene_size_configs.assets_per_region_base.min, 
			scene_size_configs.assets_per_region_base.max
		)
		var spawn_count = int(base_asset_count * region_spawn_rules.prop_density)
		Debug.log("spawn count for region %s: %d" %[region.name, spawn_count], self)
		for i in range(spawn_count):
			var prop = generate_prop(region)
			var tile = int(prop.posX / tile_size)
			if spawn_grid[tile].is_empty():
				spawn_grid[tile].get_or_add(prop.posX, prop)
				props.get_or_add(prop.id, {"posX": prop.posX, "type": prop.prop_type})
			else:
				# TODO: handle collision
				if not check_collision(prop, spawn_grid[tile]):
					spawn_grid[tile].get_or_add(prop.posX, prop)
					props.get_or_add(prop.id, {"posX": prop.posX, "type": prop.prop_type})
				else:
					Debug.log('Prop Collision at tile %d' % tile, self)
			#props.get_or_add(prop.id, {"posX": prop.posX, "type": prop.prop_type})
	Debug.log('final prop count placed: %d' % props.keys().size(), self)
	#Debug.log(JSON.stringify(props, "\t", false), self)
	Debug.log(JSON.stringify(landscapes_by_type, "\t", false), self)
	spawn_landscapes()
	spawn_props()

func check_collision(prop, collisionTile):
	for collision in collisionTile.values():
		if not collision.get("posX"):
			print('failed at: ', collision)
		if not prop.get("posX"):
			print('failed at: ', prop)
		if abs(prop.posX - collision.posX) < (prop.size + collision.size) * .5:
			return true
		return false

func spawn_landscapes():
	for landscape_type in landscapes_by_type.keys():
		var landscapes_of_type = landscapes_by_type[landscape_type]
		for landscape_id in landscapes_of_type.keys():
			var landscape_data = landscapes_of_type[landscape_id]
			var asset : PackedScene = load(landscape_data.path)
			if(asset):
				var instance : Node2D = asset.instantiate()
				instance.global_position.x = landscape_data.posX
				instance.name = landscape_id
				landscape_container.add_child(instance)

func spawn_props():
	for prop in props.keys():
		# dynamic loading disabled for now, due to not all assets being implemented yet
		var asset : PackedScene = load(props[prop].type)
		#var asset : PackedScene = load("res://scenes/pine.tscn")
		if(asset):
			var instance : Node2D = asset.instantiate()
			instance.global_position.x = props[prop].posX
			instance.name = prop
			prop_container.add_child(instance)
		else:
			#Debug.log(prop, self)
			pass

func load_data(saved_data):
	if saved_data == null:
		Debug.log("no savedata existing", self)
		return

func save_data():
	for node in get_tree().get_nodes_in_group("interactables") as Array[Interactable]:
		if node.used:
			print('saved', node.name)
			#add to savedata
	for node in get_tree().get_nodes_in_group("quests") as Array[Quest]:
		#if quest state != hidden or available
		#add to savedata
		pass
	#add playerdata to savedata

func generate_landscape(region) -> Dictionary:
	var id = str(RngManager.prop_rng.randi()).pad_zeros(10)
	var posX = floor(RngManager.prop_rng.randf_range(region.start, region.end))	
	var landscape_type = generate_landscape_type(region)
	var pos_start = posX - landscape_type.size/2
	var pos_end = posX + landscape_type.size/2
	# TODO: 
	# region.start + half_width
	# region.end - half_width
	var prop_data = {
		"id": id,
		"path": landscape_type.path,
		"size": landscape_type.size,
		"type": landscape_type.type,
		"posX": posX,
		"pos_start": pos_start,
		"pos_end": pos_end
	}
	return prop_data

func generate_landscape_type(region):
	var landscape_type = ""
	var region_rules = spawn_rules.region.get(region.name)
	var categories = region_rules.spawn_weights_type
	var selected_category = weighted_roll(categories)
	
	var types = region_rules.natural.landscape as Array
	landscape_type = weighted_roll(types, 'probability')
	return landscape_type

func generate_prop(region) -> Dictionary:
	var id = str(RngManager.prop_rng.randi()).pad_zeros(10)
	var posX = -999
	# TODO: 
	# region.start + half_width
	# region.end - half_width
	var prop_type = generate_prop_type(region)
	var requirement = prop_type.get("requires")
	if requirement:
		# spawn within required area
		var valid_areas = landscapes_by_type.get(requirement).values()
		var selected_area_idx = RngManager.prop_rng.randi() % valid_areas.size()
		for retries in range(max_spawn_retrys):
			if valid_areas[selected_area_idx].size < prop_type.size:
				selected_area_idx = (selected_area_idx + 1) % valid_areas.size()
			else: break
		var spawn_area = valid_areas[selected_area_idx]
		var valid_start_pos = spawn_area.pos_start + prop_type.get("extends") / 2
		var valid_end_pos = spawn_area.pos_end - prop_type.get("extends") / 2
		var spawn_position = RngManager.prop_rng.randf_range(valid_start_pos, valid_end_pos)
		posX = floor(spawn_position)
	else:
		posX = floor(RngManager.prop_rng.randf_range(region.start, region.end))
	
	var prop_data = {
		"id": id,
		"posX": posX,
		"prop_type": prop_type.path,
		"size": prop_type.size,
		"extends": prop_type.get("extends")
	}
	return prop_data

func generate_prop_type(region):
	var prop_type = ""
	var region_rules = spawn_rules.region.get(region.name)
	var categories = region_rules.spawn_weights_type
	var selected_category = weighted_roll(categories)
	
	var types = region_rules.natural.deco as Array
	prop_type = weighted_roll(types, 'probability')

	return prop_type

func weighted_roll(collection, weight_key = '', rng : RandomNumberGenerator = RngManager.prop_rng):
	var total_weight := 0.0
	var weighted_list := []
	if typeof(collection) == TYPE_ARRAY:
		for element in collection:
			assert(element.has(weight_key), "trying to roll on invalid collection or with an invalid weight-key %s" % element)
			var weight = element.get(weight_key)
			total_weight += weight
			weighted_list.append({"value": element, "weight": weight})
	elif typeof(collection) == TYPE_DICTIONARY:
		for key in collection.keys():
			var weight = collection[key]
			total_weight += collection[key]
			weighted_list.append({"value": key, "weight": weight})
	
	if total_weight <= 0.0:
		push_error("rolled with 0.0 total weight")
		return null
	
	var roll = rng.randf() * total_weight
	var cumulative = 0.0
	
	for entry in weighted_list:
		cumulative += entry.weight
		if roll <= cumulative:
			return entry.value
	
	return null
