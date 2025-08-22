extends AudioStreamPlayer2D
class_name AudioPlayer

@export var audio_tracks : Array[AudioStreamWAV] = []

func _ready() -> void:
	play_random_track()
	finished.connect(play_random_track)
	
func play_random_track():
	if playing: return
	if audio_tracks.is_empty(): return
	
	var track = audio_tracks[randi() % audio_tracks.size()]
	stream = track
	play()
