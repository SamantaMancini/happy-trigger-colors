extends Node2D
class_name Cube

@export var items : ItemData
@export var weapon: BulletData

@onready var color_rect: ColorRect = $ColorRect
@onready var sprite_2d: Sprite2D = $ColorRect/Sprite2D
@onready var progress_bar: ProgressBar = $ProgressBar


var count_attemps = 0
var active_bullet = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()
	if GameState_1 == null:
		print("ERRORE: GameState_1 non esiste!")
		return

	if not GameState_1.cubes.has(self):
		GameState_1.cubes.append(self)
	EventSystem.end_game.connect(stop_timer)
	EventSystem.last_cube.connect(speed_timer)
	
	
	
func _process(_delta: float) -> void:
	if GameState_1.start_game:
		progress_bar.value = items.health
	if not is_visible_in_tree():
		$ColorRect/Area2D/CollisionShape2D.disabled = true
		hide_sprite()
		
func update_color():
	if items == null:
		return
		
	if weapon == null:
		return
		
	color_rect.color = items.color
	sprite_2d.region_rect = weapon.rect_region
	progress_bar.value = items.health

func show_cube():
	show()
	$Timer.start()
	$ColorRect/Area2D/CollisionShape2D.disabled = false
	
func stop_timer():
	$Timer.stop()
	
func speed_timer(time: float):
	$Timer.wait_time = time
	$Timer.start()
	
	
func hide_sprite():
	sprite_2d.hide()
	
func _on_timer_timeout() -> void:
	if not is_visible_in_tree():
		return
	hide()
	GameState_1.check_all_cubes_hidden()
	sprite_2d.hide()


func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	active_bullet = GameState_1.selected_bullet()
	if event.is_action_pressed("shoot"):
		if GameState_1.check_color(active_bullet.name, items.name):
			
			if count_attemps == 0:
				EventSystem.spawn_confetti.emit(self)
				EventSystem.show_victory.emit("Perfect", Color.WHITE)
			else:
				EventSystem.right.emit(true, self)
				EventSystem.show_victory.emit("Great", Color.WEB_GREEN)
			
			count_attemps = 0
			GameState_1.damage_cube(1, items.name)
			if GameState_1.check_counters(items.name, items.counter):
				EventSystem.cube_die.emit(self.items, self)
				EventSystem.show_image.emit(self.items)
				EventSystem.reset_icon_player.emit()
		else:
			$"ColorRect".screen_shake(15, 0.1)
			count_attemps += 1
			EventSystem.error.emit(true, self)
			if count_attemps >= GameState_1.attemps:
				$ColorRect/Area2D/CollisionShape2D.disabled = true
				sprite_2d.show()
				
func _on_area_2d_mouse_entered() -> void:
	active_bullet = GameState_1.selected_bullet()
	if GameState_1.check_color(active_bullet.name, items.name):
		EventSystem.right.emit(false, null)
	else:
		EventSystem.error.emit(false, null)


func _on_area_2d_mouse_exited() -> void:
	EventSystem.reset_icon_player.emit()
	
