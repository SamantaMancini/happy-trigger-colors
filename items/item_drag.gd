extends CharacterBody2D

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
# Called when the node enters the scene tree for the first time.

func _process(_delta: float) -> void:
	if GameState_1.current_state == GameState_1.states.PAUSE:
		$CollisionShape2D.disabled = true
	else:
		$CollisionShape2D.disabled = false
		
func _physics_process(delta: float) -> void:
	var slow_gravity = gravity * 0.03
	if not is_on_floor():
		velocity.y += slow_gravity * delta
	else:
		velocity.y = 0
	move_and_slide()


	
