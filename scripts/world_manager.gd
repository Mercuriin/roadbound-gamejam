extends Node2D
class_name WorldManager

func _ready():
	await get_tree().process_frame
	for interactable in get_tree().get_nodes_in_group("NPC"):
		connect_to_npcs(interactable)
		pass

func connect_to_npcs(npc : NPC):
	if not npc.is_connected("story_impacted", _on_story_impacted):
		npc.connect("story_impacted", _on_story_impacted)
		pass

func _on_story_impacted(quest_id, town_id, npc_family_id, result, weight):
	pass
