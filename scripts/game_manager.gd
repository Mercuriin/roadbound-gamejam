extends Node

var save_path = "user://savegame.save"
var locations_path = "res://data/names/locations.json"
var biomes_path = "res://data/names/biomes.json"
var global_rng: RandomNumberGenerator
var location_rng: RandomNumberGenerator
var interactables_rng: RandomNumberGenerator
var locations : Array
var current_run : int = 1
var current_location : int = 0
var current_day : int = 1
var save_data = {}
var current_scene_data : Dictionary
var biome_data = FileAccess.open("res://data/names/biomes.json", FileAccess.READ)

func _ready() -> void:
	print('scene: ', get_tree().root.get_child(3).name)
	if(get_tree().root.name):
		pass
	new_game('test', 'test')
	call_deferred("_start_game")

func new_game(name_input: String, seed_input: String = ''):
	RngManager.initialize(seed_input)
	save_data.get_or_add('seed', RngManager.world_seed)
	save_data.get_or_add('family_name', name_input)
	locations = generate_towns()
	#print(JSON.stringify(locations, "\t"))
	# load first scene
	# apply locations[0] to first scene
	save_data['locations'] = locations
	save_game(save_data)
	
func save_game(data: Dictionary):
	for savable in get_tree().get_nodes_in_group('savable'):
		save_data.get_or_add(savable.id, savable.save_data())
		pass
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		file.store_var(data)
		file.close()
		Debug.log('file saved', self)
		#print('file saved')

func load_game() -> Dictionary:
	if not FileAccess.file_exists(save_path):
		return {}
	var file = FileAccess.open(save_path, FileAccess.READ)
	var data = file.get_var()
	file.close()
	RngManager.global_rng = RandomNumberGenerator.new();
	RngManager.global_rng.seed = data.seed
	save_data = data
	return save_data

func generate_towns(num_towns := 10) -> Array:
	#var locations = []
	location_rng = RandomNumberGenerator.new()

	# Load town name data once
	if not FileAccess.file_exists(locations_path):
		return locations
	var locations_file = FileAccess.open(locations_path, FileAccess.READ)
	var town_data = JSON.parse_string(locations_file.get_as_text())
	locations_file.close()

	# Load biome data once
	if not FileAccess.file_exists(biomes_path):
		return locations
	var biomes_file = FileAccess.open(biomes_path, FileAccess.READ)
	var biomes_data = JSON.parse_string(biomes_file.get_as_text())
	biomes_file.close()

	# Ensure save_data has 'locations'
	if not save_data.has("locations"):
		save_data["locations"] = []

	for i in range(num_towns):
		# Pick prefix and suffix
		var prefix = town_data.prefixes[RngManager.global_rng.randi() % town_data.prefixes.size()]
		var suffix = town_data.suffixes[RngManager.global_rng.randi() % town_data.suffixes.size()]
		var town_name = prefix.text + suffix.text

		# Seed global_rng deterministically per town name
		#location_rng.seed = town_name.hash()
		RngManager.setup_scene_rng(town_name)
		# Build list of valid biomes based on prefix and suffix
		var valid_biomes = biomes_data.biomes.duplicate()
		
		if prefix.has("preferred_biomes"):
			var filtered = []
			for b in valid_biomes:
				if b.name in prefix.preferred_biomes:
					filtered.append(b)
			valid_biomes = filtered
		if suffix.has("preferred_biomes"):
			var filtered = []
			for b in valid_biomes:
				if b.name in suffix.preferred_biomes:
					filtered.append(b)
			valid_biomes = filtered
		# Fallback if filtering removed everything
		if valid_biomes.size() == 0:
			valid_biomes = biomes_data.biomes.duplicate()
		# Pick a biome
		
		var biome = valid_biomes[RngManager.location_rng.randi() % valid_biomes.size()]
		var biome_size = biomes_data.sizes[RngManager.location_rng.randi() % biomes_data.sizes.size()]
		#var interactables = generate_interactables(town_name)
		
		# Add to locations array
		# TODO: once the object generation is done, this, or at least the writing of details isnt necessary anymore
		locations.append({"name": town_name, "biome": biome.name, "size": biome_size})
		#locations.append({town_name: {"biome": biome.name, "interactables": interactables}})
	return locations

#func generate_interactables(town_name, amount := 50) -> Dictionary:
	#var interactables = {}
	#interactables_rng = RandomNumberGenerator.new()
	#var interactables_seed = str(RngManager.global_rng.seed) + town_name
	#interactables_rng.seed = interactables_seed.hash()
	#for i in range(amount): # TODO: replace with a proper range parameter
		#var id = str(interactables_rng.randi()).pad_zeros(10) + str(i).pad_zeros(str(amount - 1).length())
		#interactables.get_or_add(id)
	#return interactables
func _start_game():
	var new = load("res://scenes/biomes/plains/plains_s.tscn")
	#var new_instance = new.instantiate()
	var new_data = locations[current_location]
	current_scene_data = {"name": new_data.name, "biome": new_data.biome, "scene_size": new_data.size}
	#new_instance.load_level({"name": new_data.name, "biome": new_data.biome, "scene_size": new_data.size})
	get_tree().change_scene_to_packed(new)

func load_next_scene():
	current_location += 1
	var next = locations[current_location]
	# print("%s, %s, %s" % [next.name, next.biome, next.size])
	# instantiate new scene
	pass
