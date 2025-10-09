extends Node2D
class_name NPC
@export var npc_name: String
@export var family_id: String
@export var hometown: String
@onready var collider: Area2D = $Area2D
@onready var speechbubble: Speechbubble = $Speechbubble
@onready var model: Node2D = $Model
const QuestConstants = preload("res://scripts/quest_constants.gd") 
var quest: Quest
var quests: Array[Quest]

var look_at_target

signal story_impacted(quest_id, town_id, npc_family_id, result, weight)

func _ready():
	add_to_group("NPC")
	collider.connect("body_entered", _on_range_entered)
	collider.connect("body_exited", _on_range_exited)
	quest = get_node_or_null("Quest")
	# refactor this into something event driven
	if quest:
		match quest.resource.status:
			QuestConstants.QuestStatus.HIDDEN:
				pass
			QuestConstants.QuestStatus.AVAILABLE:
				speechbubble.text = quest.quest_offer_text
			QuestConstants.QuestStatus.ACTIVE:
				speechbubble.text = quest.quest_active_text
			QuestConstants.QuestStatus.SUCCEEDED:
				speechbubble.text = quest.quest_succeed_text
			QuestConstants.QuestStatus.FAILED:
				speechbubble.text = quest.quest_fail_text
	var questContainer = get_node_or_null("Quests")
	print(questContainer.get_children())
	if questContainer: 
		for e in questContainer.get_children():
			quests.append(e as Quest)
	for q : Quest in quests:
		q.resource.accepted.connect(_on_quest_accepted.bind(q))
		q.resource.failed.connect(_on_quest_failed.bind(q))
		q.resource.succeeded.connect(_on_quest_succeeded.bind(q))
	
func _process(delta):
	if(speechbubble.visible):
		_look_at(look_at_target)
		pass
	pass

func _on_range_entered(body):
	if body.name == "Player":
		look_at_target = body
		print('triggered dialog')
		speechbubble.on_trigger_dialog()
	pass

func _on_range_exited(body):
	speechbubble.on_reset()
	pass

func _on_quest_enabled(_quest : Quest):
	speechbubble.text = _quest.quest_offer_text
	pass

func _on_quest_accepted(_quest):
	speechbubble.text = _quest.quest_active_text
	pass

func _on_quest_succeeded(_quest):
	speechbubble.text = _quest.quest_succeed_text
	emit_signal(story_impacted.get_name(), _quest.resource.id, hometown, family_id, QuestConstants.QuestStatus.SUCCEEDED, _quest.resource.weight)
	pass
	
func _on_quest_failed(_quest):
	speechbubble.text = _quest.quest_fail_text
	emit_signal(story_impacted.get_name(), _quest.resource.id, hometown, family_id, QuestConstants.QuestStatus.FAILED, _quest.resource.weight)
	pass

func _look_at(body):
	if(!body): return
	if global_position.x < body.global_position.x:
		model.scale = Vector2(-1,1)
	else:
		model.scale = Vector2(1,1)
		pass

func save_data() -> Dictionary:
	return {}
	
func load_data(dict):
	pass
