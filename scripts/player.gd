class_name Player
extends CharacterBody2D

const GRAVITY = 200.0
@export var walk_speed = 100
@export var run_multiplier : float = 2.0
@export var inventory = {"time" : 0, "gold": 0}
@export var stats = {}
var speed_multiplier = 1
var current_interactable : Interactable

signal interaction_progressed(delta: float)
signal interaction_stopped()

func _ready():
	add_to_group("player")
	await get_tree().process_frame

func _physics_process(delta):
	velocity.y += delta * GRAVITY
	speed_multiplier = 1
	if Input.is_key_pressed(KEY_SHIFT): speed_multiplier = run_multiplier
	
	if Input.is_action_pressed("ui_left"):
		velocity.x = -walk_speed * speed_multiplier
	elif Input.is_action_pressed("ui_right"):
		velocity.x =  walk_speed * speed_multiplier
	else:
		velocity.x = 0
	# "move_and_slide" already takes delta time into account.
	move_and_slide()
	if current_interactable and Input.is_action_pressed("ui_accept"):
		emit_signal("interaction_progressed", delta, inventory, stats)
	elif Input.is_action_just_released("ui_accept"):
		emit_signal("interaction_stopped")

func _interact():
	if !current_interactable:
		return
	print('interacted');
	current_interactable.interact(inventory, stats)
	pass

#func _unhandled_input(event: InputEvent) -> void:
	#if event.is_action_pressed("ui_accept"):
		#
		#_interact()
