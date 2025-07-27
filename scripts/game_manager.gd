class_name GameManager
extends Node

@onready var button_prompt: Control = $UI/ButtonPrompt

var current_day : int = 1
var time_left: int = 24
var player : Player

func _ready():
	await get_tree().process_frame
	player = get_tree().get_nodes_in_group("player").front()
	if player:
		print('player registered')
	for interactable in get_tree().get_nodes_in_group("interactables"):
		connect_to_interactable(interactable)
		
func connect_to_interactable(interactable : Interactable):
	if not interactable.is_connected("body_entered", _on_entered_interactable):
		interactable.connect("body_entered", _on_entered_interactable.bind(interactable))
		pass
	if not interactable.is_connected("body_exited", _on_exited_interactable):
		interactable.connect("body_exited", _on_exited_interactable.bind(interactable))
		pass

func _on_entered_interactable(_body, interactable):
	if interactable.used: return
	button_prompt.interactable = interactable
	player.connect("interaction_progressed", button_prompt._on_interaction_progressed)
	player.connect("interaction_stopped", button_prompt._on_interaction_stopped)
	button_prompt.visible = true
	
func _on_exited_interactable(_body, interactable):
	if interactable.used: return
	player.disconnect("interaction_progressed", button_prompt._on_interaction_progressed)
	player.disconnect("interaction_stopped", button_prompt._on_interaction_stopped)
	button_prompt.interactable = null
	button_prompt.visible = false
