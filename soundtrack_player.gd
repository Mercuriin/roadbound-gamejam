extends AudioPlayer

@export var delay : int = 30
@export var fade_time : int = 5

func _ready() -> void:
	play_random_track()
	finished.connect(queue_track.bind(delay))
	volume_db = -80
	
	
func play_random_track():
	if playing: return
	if audio_tracks.is_empty(): return
	var track = audio_tracks[randi() % audio_tracks.size()]
	stream = track
	fade_in()
	get_tree().create_timer(track.get_length() - fade_time).timeout.connect(fade_out)
	play()

func queue_track(time_delay):
	get_tree().create_timer(time_delay).timeout.connect(play_random_track)
	
func fade_in():
	var fade = get_tree().create_tween()
	fade.tween_property(self, "volume_db", 0.0, fade_time)
	
func fade_out():
	var fade = get_tree().create_tween()
	fade.tween_property(self, "volume_db", -80.0, fade_time)
