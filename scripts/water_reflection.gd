extends ColorRect

@onready var mat := get_material() as ShaderMaterial

func _ready():
	if not mat:
		return
	# get the top Y of this rect in global/screen pixels
	var top_global_y = global_position.y
	var viewport_h = get_viewport_rect().size.y
	if viewport_h > 0.0:
		var screen_uv_y = top_global_y / viewport_h
		mat.set_shader_parameter("reflection_line", screen_uv_y)
