extends InteractableResource
class_name QuestResource

const QuestConstants = preload("res://scripts/quest_constants.gd")
@export_multiline var quest_offer_text: String
@export_multiline var quest_active_text: String
@export_multiline var quest_fail_text: String
@export_multiline var quest_succeed_text: String
@export var status : QuestConstants.QuestStatus
@export var fail_conditions = {
	"quest_finished" : QuestResource,
	"interactable_used" : InteractableResource
	}
signal accepted(QuestResource)
signal finished(QuestResource)
signal failed(QuestResource)

func is_accepted():
	emit_signal(accepted.get_name(), self)
	
func is_finished():
	emit_signal(accepted.get_name(), self)
	
func is_failed():
	emit_signal(accepted.get_name(), self)
