extends InteractableResource
class_name QuestResource

const QuestConstants = preload("res://scripts/quest_constants.gd")
@export_multiline var quest_offer_text: String
@export_multiline var quest_active_text: String
## Dialog that displays when the quest is "done" but needs to be confirmed still
@export_multiline var quest_pending_resolve_text: String
@export_multiline var quest_fail_text: String
@export_multiline var quest_succeed_text: String
## The impact this quest will have on the world
@export var weight : int
@export var status : QuestConstants.QuestStatus
@export var fail_conditions = {
	"quest_finished" : QuestResource,
	"interactable_used" : InteractableResource
	}
@export var unlocks = {
	"interactables" : [QuestResource],
	"quests" : [InteractableResource]
}
signal accepted(QuestResource)
signal succeeded(QuestResource)
signal failed(QuestResource)

func is_accepted():
	emit_signal(accepted.get_name(), self)
	
func is_succeeded():
	emit_signal(succeeded.get_name(), self)
	
func is_failed():
	emit_signal(failed.get_name(), self)
