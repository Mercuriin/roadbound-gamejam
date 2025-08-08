extends Interactable
class_name Quest

const QuestConstants = preload("res://scripts/quest_constants.gd")
var quest_offer_text: String
var quest_active_text: String
var quest_fail_text: String
var quest_succeed_text: String
var status : QuestConstants.QuestStatus

signal quest_accepted(Quest)
signal quest_finished(Quest)
signal quest_failed(Quest)

func _ready() -> void:
	super._ready()
	add_to_group("quests");
	quest_offer_text = resource.quest_offer_text
	quest_active_text = resource.quest_active_text
	quest_fail_text = resource.quest_fail_text
	quest_succeed_text = resource.quest_succeed_text

func interact(player_inventory, player_stats):
	super.interact(player_inventory, player_stats)
	match status:
		QuestConstants.QuestStatus.AVAILABLE:
			change_status(QuestConstants.QuestStatus.ACTIVE)
			resource.emit_signal(resource.accepted.get_name())
			emit_signal(quest_accepted.get_name(), self)
		QuestConstants.QuestStatus.ACTIVE:
			change_status(QuestConstants.QuestStatus.COMPLETED)
			resource.emit_signal(resource.finished.get_name())
			emit_signal(quest_finished.get_name(), self)

func fail():
	status = QuestConstants.QuestStatus.FAILED
	resource.emit_signal(resource.failed.get_name())
	emit_signal(quest_failed.get_name(), self)

func change_status(to : QuestConstants.QuestStatus):
	status = to
