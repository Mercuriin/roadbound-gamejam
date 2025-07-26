class_name Player
extends CharacterBody2D

const GRAVITY = 200.0
@export var walk_speed = 100
@export var run_multiplier = 2
@export var inventory = {}
@export var stats = {}
var speed_multiplier = 1
var interactable : Interactable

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

func _interact():
	if !interactable:
		print('interacted');
		interactable.interact(inventory, stats)
		return
	pass

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_interact()
