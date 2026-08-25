extends ColorRect

@onready var original_position: Vector2 = position
@export var shake_intensity: float = 0.0
@export var active_shake_time: float = 0.0
@export var max_shake_intensity: float = 0.0  
@export var shake_time: float = 0.0
@export var shake_time_speed: float = 30.0  
@export var intensity: float = 15
@export var time: float = 0.1

var noise = FastNoiseLite.new()

func _ready() -> void:
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	
func _physics_process(delta: float) -> void:
	if active_shake_time > 0:
		shake_time += delta * shake_time_speed
		active_shake_time -= delta
		
		var current_intensity = (active_shake_time / max_shake_intensity) * shake_intensity
		
		position = Vector2(
			noise.get_noise_2d(shake_time, 0) * current_intensity,
			noise.get_noise_2d(0, shake_time) * current_intensity
		)
	else:
		position = position.lerp(Vector2.ZERO, 15.0 * delta)

func screen_shake(intensity_s: float, time_s: float) -> void:
	original_position = position
	noise.seed = randi()
	noise.frequency = 0.2 
	
	shake_intensity = intensity_s
	active_shake_time = time_s
	max_shake_intensity = time_s
	shake_time = 0.0
	
