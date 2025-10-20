class_name Interactable
extends Area2D

@export var resource : InteractableResource #refactor to task/quest
@export var cost = {} 
@export var stats_required = {} 
@export var prerequisite = {} 
@export var reward = {} 
@export var interaction_duration : float = 1.0
@export var interaction_range : float = 16.0
@export var intact_model : Node2D
@export var used_model : Node2D

@onready var collider: CollisionShape2D = $Collider
@onready var highlight_material: ShaderMaterial = preload("res://assets/materials/canvasgroup_outline.tres")

var used : bool = false

signal player_entered(interactable)
signal player_exited(interactable)

signal saved(interactable)

func _ready():
	add_to_group("interactables")
	add_to_group("savables")
	connect("body_entered", _on_body_entered)
	connect("body_exited", _on_body_exited)
	collider.shape.radius = interaction_range
	cost = resource.cost
	stats_required = resource.stats_required
	prerequisite = resource.prerequisites
	reward = resource.reward
	if intact_model:
		intact_model.material = null

func _on_body_entered(body):
	if body.name == "Player":
		var player = body as Player
		print('can see interaction? ', can_see_interaction(player.inventory, player.stats))
		if intact_model:
			intact_model.material = highlight_material
		if !can_see_interaction(player.inventory, player.stats) : return
		player.current_interactable = self
		emit_signal("player_entered", self)
		print('player entered')

func _on_body_exited(body):
	if body.name == "Player":
		var player = body as Player		
		if player.current_interactable == self:
			player.current_interactable = null
		emit_signal("player_exited", self)
		print('player exited')
		if intact_model:
			intact_model.material = null

func can_see_interaction(player_inventory, player_stats) -> bool:
	if used or resource.hidden: return false
	for key in cost.keys():
		if key == "gold": continue
		if key == "time": continue		
		if player_inventory.get(key, 0) < cost[key]:
			return false
	for stat in stats_required.keys():
		if player_stats.get(stat, 0) < stats_required[stat]:
			return false
	return true

func can_interact(player_inventory, player_stats) -> bool:
	if used: return false
	for key in cost.keys():
		if player_inventory.get(key, -1) < cost[key]:
			print('cant inventory', key)
			return false
	for stat in stats_required.keys():
		if player_stats.get(stat, -1) < stats_required[stat]:
			print('cant stats', stat)
			return false
	return true

func interact(player_inventory, player_stats):
	if not can_interact(player_inventory, player_stats) or used:
		print('cant interact')
		return false
	for key in cost.keys():
		player_inventory[key] -= cost[key]
	for key in reward.keys():
		player_inventory[key] = player_inventory.get(key,0) + reward[key]
	if(intact_model):
		intact_model.hide()
		if(used_model):
			used_model.show()
	print("interacted with ", resource.id)
	resource.emit_signal(resource.interacted.get_name(), resource)
	if not resource.persistant : used = true
	save_data()
	return true

func save_data() -> Dictionary:
	saved.emit(name, used)
	return {}

func load_data(dict):
	pass
