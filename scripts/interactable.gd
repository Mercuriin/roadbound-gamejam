class_name Interactable
extends Area2D

@export var cost = {}
@export var stats_required = {}
@export var prerequisite = {}
@export var reward = {}
signal player_entered(interactable)
signal player_exited(interactable)

func _ready():
	connect("body_entered", Callable(self, "_on_body_entered"))
	connect("body_entered", Callable(self, "_on_body_exited"))

func _on_body_entered(body):
	if body.name == "Player":
		emit_signal("player_entered", self)

func _on_body_exited(body):
	if body.name == "Player":
		emit_signal("player_exited", self)

func can_interact(player_inventory, player_stats) -> bool:
	for key in cost.keys():
		if player_inventory.get(key, 0) < cost[key]:
			return false
	for stat in stats_required.keys():
		if player_stats.get(stat, 0) < stats_required[stat]:
			return false
	return true

func interact(player_inventory, player_stats):
	if not can_interact(player_inventory, player_stats):
		return false
	for key in cost.keys():
		player_inventory[key] -= cost[key]
	for key in reward.keys():
		player_inventory[key] = player_inventory.get(key,0) + reward[key]
	return true
