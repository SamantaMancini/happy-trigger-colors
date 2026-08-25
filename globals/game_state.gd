extends Node

@export var datas : Array[Dictionary]
@export var max_counter : int
@export var counter_cube: int
@export var margin = 60
@export var confetti : Array[PackedScene]
@export var attemps: int = 3
@export var time: float
@onready var timer: Timer = $Timer

enum states { MENU, PAUSE, GAME}
var current_state : states = states.MENU
var index_data : int
var cubes = []
var start_game = false
var ref_level : Node2D


func _ready() -> void:
	EventSystem.cube_die.connect(cube_clear)
	EventSystem.spawn_confetti.connect(perfect_shoot)
	EventSystem.change_color.connect(shuffle_items)
	EventSystem.end_game.connect(end_game)
	EventSystem.change_scene.connect(change_scene)
	EventSystem.right.connect(right_cube)
	EventSystem.error.connect(wrong_cube)
	EventSystem.start_game.connect(_start_game_)
	EventSystem.pause_game.connect(_pause_game)
	
	
	if not start_game:
		return

	if cubes.is_empty():
		return
	timer.wait_time = time
	
func _process(_delta: float) -> void:
	if current_state == states.PAUSE:
		get_tree().paused = true
	
	if current_state == states.GAME:
		if get_tree().paused:
			get_tree().paused = false
			
	if not start_game:
		return
		
	if counter_cube == max_counter:
		await get_tree().create_timer(1).timeout
		EventSystem.end_game.emit()
		EventSystem.suprise_level.emit("fade_in")
		
func _start_game_():
	start_game = true
	current_state = states.GAME
	shuffle_items()
	timer.wait_time = time
	timer.start()


func _pause_game():
	match current_state:
		states.GAME:
			current_state = states.PAUSE
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		states.PAUSE:
			current_state = states.GAME
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

	
func change_scene(scene: PackedScene):
	get_tree().change_scene_to_packed(scene)
	
func check_all_cubes_hidden():
	if not start_game:
		return
		
	for cube in cubes:
		if cube.is_visible_in_tree():
			return

	EventSystem.change_color.emit()

	

func shuffle_items():
	if datas.is_empty() or cubes.is_empty():
		printerr("Shuffle annullato: non ci sono risorse disponibili al momento.")
		return
	
	
	var available_resources = datas[0].values()
	for i in range(cubes.size()):
		var resource_index = i % available_resources.size()
		var nuova_risorsa = available_resources[resource_index]
		
		cubes[i].items = nuova_risorsa

		var colore_nome = nuova_risorsa.name.to_lower() 
		
		if datas[0].has(colore_nome):
			var matching_weapon = datas[1][colore_nome]
			cubes[i].weapon = matching_weapon
			cubes[i].update_color()
		else:
			cubes[i].weapon = null 

func cube_clear(item: ItemData, cube: Node2D):
	if not datas[0].has(item.name):
		return
	
	counter_cube += 1

	if cubes.has(cube):
		cubes.erase(cube)
		cube.queue_free()
		datas[0].erase(item.name)
	
	if cubes.size() == 1:
		EventSystem.last_cube.emit(time)
		
func _on_timer_timeout() -> void:
	if cubes.size() <= 0:
		return
	if ref_level == null:
		return
	if current_state == states.GAME:
		var random_index = cubes.pick_random()
		var screen_size = ref_level.get_viewport_rect().size
		var random_x = randf_range(margin, screen_size.x - margin)
		var random_y = randf_range(margin, screen_size.y - margin)
		random_index.global_position = Vector2(random_x, random_y)
		random_index.hide_sprite()
		random_index.show_cube()


func end_game():
	timer.stop()
	start_game = false
	

func check_color(color: String, color_2: String) -> bool:
	return color == color_2

func check_counters(id: String, item_max_counter: int) -> bool:
	if datas[2].has(id):
		return datas[2][id] >= item_max_counter
	return 0
	
func update_counters(id: String):
	if datas[2].is_empty():
		return
		
	if datas[2].has(id):
		datas[2][id] += 1

func selected_bullet(color_rect: ColorRect = null, bullet: Sprite2D = null, sprite_on: bool = false)  -> BulletData:
	if datas[1].is_empty():
		return

	var color_keys = datas[1].keys()
	
	if index_data >= 0 and index_data < color_keys.size():
		var current_color_key = color_keys[index_data]
		var bullet_res = datas[1][current_color_key]
		
		if bullet_res is BulletData:
			if sprite_on:
				color_rect.color = Color(current_color_key)
				bullet.texture = bullet_res.sprite
				bullet.region_rect = bullet_res.rect_region
		return datas[1][current_color_key]
	return null

func select_up_bullet():
	if datas[1].size() > 0:
		index_data -= 1
		if index_data < 0:
			index_data = datas[1].size() - 1
		
func select_down_bullet():
	if datas[1].size() > 0:
		index_data += 1
		if index_data > datas[1].size() - 1:
			index_data = 0


func perfect_shoot(cube: Node2D):
	if cubes.has(cube):
		pick_confetti_scene(0, confetti, cube)
		

func right_cube(on_confetti: bool, cube: Node2D):
	if on_confetti:
		if cubes.has(cube):
			pick_confetti_scene(2, confetti, cube)

func wrong_cube(on_confetti: bool, cube: Node2D):
	if on_confetti:
		if cubes.has(cube):
			pick_confetti_scene(1, confetti, cube)


func pick_confetti_scene(id: int, c: Array[PackedScene], object: Node2D):
	var instance_confetti = c[id].instantiate()
	instance_confetti.global_position = object.global_position
	ref_level.add_child(instance_confetti)

func damage_cube(damange: float, color: String):
	datas[0][color].health -= damange
	if datas[0][color].health <= 0:
		update_counters(color)
		datas[0][color].health = datas[0][color].max_health
