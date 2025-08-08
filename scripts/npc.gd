extends Node2D

@onready var collider: Area2D = $Area2D
@onready var speechbubble: Speechbubble = $Speechbubble
@onready var model: Node2D = $Model
const QuestConstants = preload("res://scripts/quest_constants.gd")
var quest: Quest
var quests: Array[Quest]

var look_at_target

func _ready():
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
			QuestConstants.QuestStatus.COMPLETED:
				speechbubble.text = quest.quest_succeed_text
			QuestConstants.QuestStatus.FAILED:
				speechbubble.text = quest.quest_fail_text
	var questHolder = get_node_or_null("Quests")
	if questHolder: quests = questHolder.get_children() as Array[Quest]
	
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
	speechbubble.hide()
	pass

func _look_at(body):
	if(!body): return
	if global_position.x < body.global_position.x:
		model.scale = Vector2(-1,1)
	else:
		model.scale = Vector2(1,1)
		pass
