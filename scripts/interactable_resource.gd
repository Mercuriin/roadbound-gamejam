extends Resource
class_name InteractableResource

@export var id : String = ""
@export_multiline var description : String = ""
@export var cost : Dictionary = {"time": 0, "gold": 0} # what it actually costs to use the interactable
@export var reward : Dictionary = {}
@export var stats_required : Dictionary = {}
@export var prerequisites : Dictionary = {"reputation": 0} # what it needs to see the interactable
@export var hidden : bool
@export var persistant : bool

signal interacted(InteractableResource)
