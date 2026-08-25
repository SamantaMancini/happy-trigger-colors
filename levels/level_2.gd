extends Node2D
@warning_ignore_start("unused_parameter")
@onready var camera_2d: Camera2D = $Camera2D
@onready var button: TextureButton = $Node2D/ButtonNode/Button
@onready var animation_player: AnimationPlayer = $Animation/AnimationPlayer
@onready var animation: Node2D = $Animation
@onready var node_2d: Node2D = $Node2D

var count = 3000
var ref_sprite = []
var items = []
var active_all_confetti = 0

func _ready() -> void:
	EventSystem.pause_game.connect(toggle_paused)
	button.toggled.connect(play_stop_confetti)
	if button.button_pressed:
		play_stop_confetti(true)

func _process(delta: float) -> void:
	if items.is_empty() and GameState_1.current_state == GameState_1.states.GAME:
		$Node2D/ButtonNode3/ButtonTetris.disabled = false
		$Node2D/ButtonNode3/ButtonTetris.mouse_filter = $Node2D/ButtonNode3/ButtonTetris.MOUSE_FILTER_STOP
	else:
		$Node2D/ButtonNode3/ButtonTetris.disabled = true
		$Node2D/ButtonNode3/ButtonTetris.mouse_filter = $Node2D/ButtonNode3/ButtonTetris.MOUSE_FILTER_IGNORE
	

func show_img():
	animation.show()
	animation_player.play("scale")

func show_confetti():
	var confetti_regions = [ 
	Rect2(13.0, 31.0, 26.0, 34.0),
	Rect2(52.0, 52.0, 29.0, 34.0), 
	Rect2(84.0, 32.0, 27.0, 32.0)
	]
	var confetti_texture = preload("res://assets/confetti/confetti.png")
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	
	var viewport_size = get_viewport_rect().size
	var cam_pos = camera_2d.global_position
	var min_x = cam_pos.x - (viewport_size.x / 2)
	var max_x = cam_pos.x + (viewport_size.x / 2)
	var top_y = cam_pos.y - (viewport_size.y / 2)
	var bottom_y = cam_pos.y + (viewport_size.y / 2)
	
	for i in range(count):
		var sprite = Sprite2D.new()
		sprite.region_enabled = true
		sprite.region_rect = confetti_regions[rng.randi() % confetti_regions.size()]
		sprite.texture = confetti_texture
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.modulate = Color(rng.randf_range(5, 10), rng.randf_range(5, 10), rng.randf_range(5, 10))
		
		var starting_y: float
		if i < count * 0.4:
			starting_y = rng.randf_range(top_y, bottom_y - 100)
		else: 
			starting_y = rng.randf_range(top_y - 300, top_y - 20)
			
		sprite.global_position = Vector2(
			rng.randf_range(min_x, max_x),
			starting_y
		)
		
		var scale_c = rng.randf_range(0.06, 0.08)
		sprite.scale = Vector2(scale_c, scale_c)
		
		if starting_y < top_y:
			sprite.modulate.a = 0.0
			
		add_child(sprite)
		ref_sprite.append(sprite)
		active_all_confetti += 1

		var tween = create_tween()
		
		var distance_to_cover = (bottom_y + 50) - sprite.global_position.y
		var duration = distance_to_cover * rng.randf_range(0.012, 0.018) 
		var start_delay = 0.0 if starting_y >= top_y else rng.randf_range(0.0, 3.0)
		
		if starting_y < top_y:
			tween.tween_property(sprite, "modulate:a", 1.0, 0.3).set_delay(start_delay)
		
		var target_y = bottom_y + 50
		tween.parallel().tween_property(sprite, "global_position:y", target_y, duration)\
			.set_trans(Tween.TRANS_LINEAR).set_delay(start_delay)
		
		var target_rotation = rng.randf_range(-6.28, 6.28)
		tween.parallel().tween_property(sprite, "rotation", target_rotation, duration).set_delay(start_delay)
		
		tween.parallel().tween_property(sprite, "modulate:a", 0.0, duration * 0.2).set_delay(start_delay + (duration * 0.8))
		tween.tween_callback(func(): _on_all_confetti_finished())
		tween.tween_callback(sprite.queue_free)
		

func _on_stop_confetti():
	for sprite in ref_sprite:
		if is_instance_valid(sprite):
			sprite.queue_free()

func play_stop_confetti(is_pressed:bool) -> void:
	if is_pressed:
		show_confetti()
		button.texture_normal = preload("res://assets/buttons/stop.png")
	else:
		_on_stop_confetti()
		button.texture_normal = preload("res://assets/buttons/play.png")

func _on_all_confetti_finished():
	active_all_confetti -= 1
	if active_all_confetti == 0:
		if button.button_pressed:
			button.button_pressed = false


func _on_button_candles_pressed() -> void:
	$Node2D/ButtonNode2.queue_free()
	$Candles.queue_free()
	show_img()


func _on_button_candles_mouse_entered() -> void:
	$Node2D/ButtonNode2/Label.show()


func _on_button_candles_mouse_exited() -> void:
	$Node2D/ButtonNode2/Label.hide()


func _on_gift_button_pressed() -> void:
	var url = "https://store.steampowered.com/app/2982610/Stonemachia/"
	OS.shell_open(url)


func _on_gift_button_mouse_entered() -> void:
	$Node2D/Gift/Label.show()

func _on_gift_button_mouse_exited() -> void:
	$Node2D/Gift/Label.hide()


func _on_ballon_button_mouse_entered() -> void:
	$Node2D/Balloons/Label.show()


func _on_ballon_button_mouse_exited() -> void:
	$Node2D/Balloons/Label.hide()


func _on_ballon_button_pressed() -> void:
	$Node2D/Balloons.queue_free()
	$Node2D/Gift.show()


func _on_button_tetris_mouse_entered() -> void:
	$Node2D/ButtonNode3/Label.show() # Replace with function body.


func _on_button_tetris_mouse_exited() -> void:
	$Node2D/ButtonNode3/Label.hide()


func _on_button_tetris_pressed() -> void:
	if $CanvasLayer/TetrisImage.is_visible_in_tree():
		$CanvasLayer/TetrisImage.hide()
	else:
		$CanvasLayer/TetrisImage.show()


func _on_tetris_body_entered(body: Node2D) -> void:
	if body.is_in_group("items"):
		if not items.has(body):
			items.append(body)


func _on_tetris_body_exited(body: Node2D) -> void:
	if body.is_in_group("items"):
		if items.has(body):
			items.erase(body)

func toggle_paused():
	var is_paused = not get_tree().paused
	get_tree().paused = is_paused
	if is_paused:
		set_buttons_disabled(TextureButton.MOUSE_FILTER_IGNORE)
	else:
		set_buttons_disabled(TextureButton.MOUSE_FILTER_STOP)

func set_buttons_disabled(filter: TextureButton.MouseFilter):
	for child in node_2d.get_children():
		for b in child.get_children():
			if b is TextureButton:
				b.mouse_filter = filter
	
