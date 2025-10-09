extends Interactable
class_name Quest

const QuestConstants = preload("res://scripts/quest_constants.gd")
var quest_offer_text: String
var quest_active_text: String
var quest_fail_text: String
var quest_succeed_text: String
var status : QuestConstants.QuestStatus
var quest_resource: QuestResource

signal quest_accepted()
signal quest_finished()
signal quest_failed()

func _ready() -> void:
	super._ready()
	add_to_group("quests");
	quest_offer_text = resource.quest_offer_text
	quest_active_text = resource.quest_active_text
	quest_fail_text = resource.quest_fail_text
	quest_succeed_text = resource.quest_succeed_text
	resource.persistant = true
	setup_fail_condition()
	

func interact(player_inventory, player_stats):
	print(resource.status)
	match resource.status:
		QuestConstants.QuestStatus.AVAILABLE:
			change_status(QuestConstants.QuestStatus.ACTIVE)
			resource.emit_signal(resource.accepted.get_name())
			#emit_signal(quest_accepted.get_name(), self)
			print(resource.id, "accepted")
		QuestConstants.QuestStatus.PENDING_SUCCESS:
			succeed()
		QuestConstants.QuestStatus.PENDING_FAILURE:
			fail()
		QuestConstants.QuestStatus.ACTIVE:
			super.interact(player_inventory, player_stats)
			succeed()
			#emit_signal(quest_finished.get_name(), self)

func succeed():
	if resource.status == QuestConstants.QuestStatus.SUCCEEDED : return
	if resource.status == QuestConstants.QuestStatus.FAILED : return
	
	change_status(QuestConstants.QuestStatus.SUCCEEDED)
	resource.emit_signal(resource.succeeded.get_name())
	unlock_related()
	print(resource.id, "finished")

func fail():
	if resource.status == QuestConstants.QuestStatus.SUCCEEDED : return
	if resource.status == QuestConstants.QuestStatus.FAILED : return
	
	resource.status = QuestConstants.QuestStatus.FAILED
	resource.emit_signal(resource.failed.get_name())
	print(resource.id, " failed")
	#emit_signal(quest_failed.get_name(), self)

func setup_fail_condition():
	var fail_con_quest = resource.fail_conditions.get("quest_finished") as QuestResource
	var fail_con_interactable = resource.fail_conditions.get("interactable_used") as InteractableResource
	if fail_con_quest:
		fail_con_quest.succeeded.connect(fail)
		print(resource.id, " failcon connected to finishing ", fail_con_quest.id)
	if fail_con_interactable:
		fail_con_interactable.interacted.connect(fail)
		print(resource.id, " failcon connected to finishing ", fail_con_interactable.id)

func unlock_related():
	var unlock_quests = resource.unlocks.get("quests") as Array[QuestResource]
	var unlock_interactables = resource.unlocks.get("interactables") as Array[InteractableResource]
	for q : QuestResource in unlock_quests:
		q.hidden = false
		q.status = QuestConstants.QuestStatus.AVAILABLE
	for i : InteractableResource in unlock_interactables:
		i.hidden = false

func change_status(to : QuestConstants.QuestStatus):
	resource.status = to

func save_data() -> Dictionary:
	return {}

func load_data(dict):
	pass
