extends RichTextLabel
class_name Speechbubble

var typing := false;
@export_range(0.05, .5) var typing_speed := 0.1;
@export_range(1, 60) var reset_time := 5;
var reset_timer : Timer

func _ready():
	visible_ratio = 0
	visible_characters = 0
	reset_timer = Timer.new()
	reset_timer.one_shot = true
	reset_timer.wait_time = reset_time
	reset_timer.timeout.connect(on_reset)
	add_child(reset_timer)

func on_trigger_dialog():
	show()
	typing = true
	await _type_out_text()
	
func _type_out_text():
	var current_character	
	while visible_characters < text.length():
		var extra_pause = 0
		current_character = text[visible_characters]
		if(current_character == "!" 
		or current_character == "?"
		or current_character == "."):
			extra_pause = .5
		visible_characters += 1
		await get_tree().create_timer(typing_speed + extra_pause).timeout
	typing = false
	reset_timer.start()

func on_reset():
	visible_characters = 0
	reset_timer.stop()
	hide()
