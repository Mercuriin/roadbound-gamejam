extends CharacterBody2D
class_name Player

const GRAVITY = 200.0
@onready var model: Node2D = $Model
@onready var audio_player: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var step_sfx = [
	preload("res://assets/sfx/steps/FEETHmn-GRASS_AUDIOELK-Fs Grass Shoes Outdoors 06_AUDIOELK_AUDIOELK.wav"),
	preload("res://assets/sfx/steps/FEETHmn-GRASS_AUDIOELK-Fs Grass Shoes Outdoors 09_AUDIOELK_AUDIOELK.wav"),
	preload("res://assets/sfx/steps/FEETHmn-GRASS_AUDIOELK-Fs Grass Shoes Outdoors 11_AUDIOELK_AUDIOELK.wav"),
	preload("res://assets/sfx/steps/FEETHmn-GRASS_AUDIOELK-Fs Grass Shoes Outdoors 13_AUDIOELK_AUDIOELK.wav"),
]
@export var walk_speed = 100
@export var run_multiplier : float = 2.0
@export var inventory = {"time" : 0, "gold": 0}
@export var stats = {}
var speed_multiplier = 1
var current_interactable : Interactable
var current_direction : int = 1
var move_direction := Vector2.ZERO
var interacting := false
var running := false
var input_enabled : bool

signal interacted
signal interaction_progressed(delta: float)
signal interaction_stopped()
signal saved

func _ready():
	add_to_group("player")
	add_to_group("savables")
	await get_tree().process_frame

func _physics_process(delta):
	velocity.y += delta * GRAVITY
	if running: speed_multiplier = run_multiplier
	else: speed_multiplier = 1
	velocity.x = move_direction.x * walk_speed * speed_multiplier
	if velocity.x > 0:
		current_direction = 1
	elif velocity.x < 0:
		current_direction = -1
	model.scale = Vector2(current_direction, 1)
	# "move_and_slide" already takes delta time into account.
	move_and_slide()
	if interacting:
		emit_signal("interaction_progressed", delta, inventory, stats)
	else:
		emit_signal("interaction_stopped")

func _interact():
	if !current_interactable:
		return
	current_interactable.interact(inventory, stats)
	pass

func _handle_movement_input(event: InputEvent):
	if event.is_action_pressed("run"): 
		running = true
	elif event.is_action_released("run"):
		running = false
	if event.is_action_pressed("left"):
		move_direction.x = -1
	elif event.is_action_released("left") and move_direction.x == -1:
		move_direction.x = 0
	elif event.is_action_pressed("right"):
		move_direction.x = 1
	elif event.is_action_released("right") and move_direction.x == 1:
		move_direction.x = 0

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and current_interactable:
		interacting = true
	elif event.is_action_released("interact"):
		interacting = false
	_handle_movement_input(event)

func footstep():
	var sfx = step_sfx[randi() % step_sfx.size()]
	audio_player.stream = sfx
	audio_player.pitch_scale = .75 + randf() * .5
	audio_player.play()

func save_data() -> Dictionary:
	return {}

func load_data(dict):
	pass
