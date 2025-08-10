extends Interactable
class_name EndLevelRoadsign 

signal end_level

func _ready():
	connect("body_entered", _on_body_entered)
	connect("body_exited", _on_body_exited)

func _on_body_entered(body):
	if body.name == "Player":
		var player = body as Player
		player.current_interactable = self
		emit_signal("player_entered", self)
		print('player entered')

func _on_body_exited(body):
	if body.name == "Player":
		var player = body as Player
		if player.current_interactable == self:
			player.current_interactable = null
		emit_signal("player_exited", self)
		print('player exited')
		
func interact(player_inventory, player_stats):
	print("ending level")
	emit_signal("end_level")
