@tool
extends TextureRect
class_name ResourceIcon

@export var type : resource_type : 
	set(value) :
		if !Engine.is_editor_hint(): return
		type = value
		_set_sprite()
@export var sprite_width : int = 24 :
	set(value) :
		sprite_width = value
		_set_columns()
@export var sprite_height : int = 24 :
	set(value) : 
		sprite_height = value
		_set_rows()
var columns : int
var rows : int

func _ready():
	columns = texture.atlas.get_width() / sprite_width
	rows = texture.atlas.get_height() / sprite_height

enum resource_type {
	log, wood, branch, bone, coal, clay, log_pine, wood_pine, log_rotten, wood_rotten,
	sandstone, rock_shiny, rock_black, rock_white, platinum, brick, rock_cursed, rock_gold, rock_smooth,
	ruby, opal, smaragd, amethyst, jaspis, sea_gem, saphir, garnet, blood_gem, 
	gold_ore, silver_ore, copper_ore, iron_ore, cinnabar, turquoise, bloodstone, sulfur_ore, titanium_ore, copper_coin,
	gold_nugget, silver_nugget, copper_nugget, iron_nugget, cinnebar_nugger, turquoise_nugget, bloodstone_nugget, sulfur_nugget, titanium_nugget, silver_coin,
	gold_bar, silver_bar, copper_bar, iron_bar, cinnebar_bar, turquoise_bar, bloodstone_bar, sulfur_bar, titanium_bar, gold_coin,
	mushroom, chili, apple, wheat, flour, bread, milk, egg, rice, juice, medicine,
	honey, steak, fish, pork, sausage, flesh, feather,
	plume, jerky, black_pelt, wolf_pelt, leather, exotic_pelt, white_pelt, dark_leather, direwolf_pelt, gold_fur, gold_pelt,
	dew_leaf, healing_herb, sun_herb, dog_rose, flower, cotton, blood_thorn,
	healing_potion, healing_essence, mana_potion, mana_essence, stamina_potion, stamina_essence, ominous_potion, ominous_essence, flask, vial, bottle, time, gold}

func _set_columns():
	columns = texture.atlas.get_width() / sprite_width
	
func _set_rows():
	rows = texture.atlas.get_height() / sprite_height

func set_amount(value):
	var label = get_child(0) as Label
	label.text = str(value)

func set_sprite(value):
	print(value)
	var column
	var row
	print('columns: ', columns)
	print('type: ', type)
	if columns != 0 : 
		column = value % columns
		row = value / columns
		print(texture.region)
		texture.region = Rect2(
			column * sprite_width, 
			row * sprite_height, 
			sprite_width, 
			sprite_height)
		print(texture.region)

func _set_sprite():
	#var _texture = texture as AtlasTexture
	var column
	var row
	if columns != 0 : 
		column = type % columns
		row = type / columns
		print(texture.region)
		texture.region = Rect2(
			column * sprite_width, 
			row * sprite_height, 
			sprite_width, 
			sprite_height)
		print(texture.region)
	#	texture = _texture
