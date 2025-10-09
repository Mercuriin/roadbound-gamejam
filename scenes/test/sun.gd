extends Sprite2D
class_name Sun

@export var radius := 128
@export var speed := 0.01
@export var speed_night := 1.0
var angle : float = 0.0
@export var center := Vector2(0,0)
@export_range(0.0, 1.0, 0.01) var sun_progress : float = 0.0:
	set(value):
		sun_progress = value
		set_sun_progress(value)
var tween: Tween
var sun_progress_target : float = 0.0
var daylight: float = 0.0
@onready var directional_light_2d: DirectionalLight2D = $DirectionalLight2D
@onready var twilight_light: PointLight2D = $"../TwilightLight"
@onready var point_light_2d: PointLight2D = $PointLight2D
@onready var stars: Node2D = $"../Stars"

func _ready() -> void:
	sun_progress = 0.0

func move_by_hours(value):
	var progress = clamp(value, 0.0, 24.0) /24.0
	sun_progress_target = clamp(sun_progress_target + progress, 0.0, 1.0)
	if tween and tween.is_running():
		tween.kill()
	tween = get_tree().create_tween()
	tween.tween_property(self, "sun_progress", sun_progress_target, 10.0)
	
#func _process(delta: float) -> void:
	#var is_night := sin(angle) > 0
	#var omega := speed_night if is_night else speed
	#
	#angle = fmod(angle + omega * delta, TAU)
	#var x = center.x + cos(angle) * radius
	#var y = center.y + sin(angle) * radius
	#position = Vector2(x, y)

func set_sun_progress(progress: float) -> void:
	progress = clamp(progress, 0.0, 1.0)
	daylight = sin(progress * PI)
	twilight_light.energy = sin(daylight * PI)
	var twilight_tint = 0.1 - progress * 0.1
	twilight_light.color = Color.from_hsv(twilight_tint, twilight_light.energy, 1, 1)
	directional_light_2d.color = Color.from_hsv(twilight_tint, twilight_light.energy, 1, 1)
	point_light_2d.color = Color.from_hsv(twilight_tint, twilight_light.energy, 1, 1)
	directional_light_2d.energy = daylight
	var angle := PI * (1.0 - progress)
	position = center + Vector2(cos(angle), -sin(angle)) * radius

func save_data() -> Dictionary:
	return {}

func load_data(dict):
	pass
