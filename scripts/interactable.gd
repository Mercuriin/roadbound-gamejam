class_name Interactable
extends Area2D

@export var resource : InteractableResource #refactor to task/quest
@export var cost = {} 
@export var stats_required = {} 
@export var prerequisite = {} 
@export var reward = {} 
@export var interaction_duration : float = 0.0
@export var interaction_range : float = 16.0
@onready var collider: CollisionShape2D = $Collider
var used : bool = false
signal player_entered(interactable)
signal player_exited(interactable)

func _ready():
	add_to_group("interactables");
	connect("body_entered", _on_body_entered)
	connect("body_exited", _on_body_exited)
	collider.shape.radius = interaction_range
	cost = resource.cost
	stats_required = resource.stats_required
	prerequisite = resource.prerequisites
	reward = resource.reward

func _on_body_entered(body):
	if body.name == "Player":
		var player = body as Player
		print('can see interaction? ', can_see_interaction(player.inventory, player.stats))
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

func can_see_interaction(player_inventory, player_stats) -> bool:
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
	for key in cost.keys():
		if player_inventory.get(key, 0) < cost[key]:
			return false
	for stat in stats_required.keys():
		if player_stats.get(stat, 0) < stats_required[stat]:
			return false
	return true

func interact(player_inventory, player_stats):
	if not can_interact(player_inventory, player_stats) and not used:
		return false
	for key in cost.keys():
		player_inventory[key] -= cost[key]
	for key in reward.keys():
		player_inventory[key] = player_inventory.get(key,0) + reward[key]
	print("interacted with ", resource.id)
	resource.emit_signal(resource.interacted.get_name())
	used = true
	return true
