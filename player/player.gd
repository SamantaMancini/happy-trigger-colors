extends Node2D
class_name Player

@onready var cross: Sprite2D = $Cross
@export var player_game : bool

var can_drag = false
var current_dragged_obj: Node2D = null
var dragged = false

var bullet_res : BulletData = null
var can_move = false
var item_body = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if GameState_1 != null:
		update_bullet_selection()
		
	EventSystem.start_game.connect(start)
	EventSystem.reset_icon_player.connect(update_bullet_selection)
	EventSystem.right.connect(right_bullet)
	EventSystem.error.connect(error)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if can_move and not get_tree().paused:
		self.global_position = get_global_mouse_position()
	
	if player_game:
		if Input.is_action_just_pressed("start"):
			EventSystem.start_game.emit()

		if Input.is_action_just_pressed("select_down"):
			if can_move and not get_tree().paused:
				GameState_1.select_down_bullet()
				update_bullet_selection()
		if Input.is_action_just_pressed("select_up"):
			if can_move and not get_tree().paused:
				GameState_1.select_up_bullet()
				update_bullet_selection()
	else:
		hide_player()
		
	if Input.is_action_just_pressed("quit") and can_move:
		EventSystem.pause_game.emit()
	
	if dragged:
		current_dragged_obj.global_position = get_global_mouse_position()

func update_bullet_selection():
	bullet_res = GameState_1.selected_bullet()
	cross.modulate = bullet_res.color
	hide_label()

func hide_player():
	$Cross.hide()
	can_move = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	player_game = false

func error(on: bool, _cube: Node2D = null):
	if not on:
		cross.hide()
		$Label.show()
	
func right_bullet(on: bool, _cube: Node2D = null):
	if not on:
		cross.modulate = Color.GREEN
		hide_label()

func hide_label():
	$Label.hide()
	cross.show()

func start():
	can_move = true
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN


func _on_bullet_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
		if Input.is_action_just_pressed("shoot") and event.is_pressed():
			if can_drag and current_dragged_obj == null:
				$Label2.hide()
				current_dragged_obj = item_body
				current_dragged_obj.velocity = Vector2.ZERO
				dragged = true
				get_viewport().set_input_as_handled()
				

		if Input.is_action_just_released("shoot"):
			if dragged:
				can_drag = false
				current_dragged_obj = null
				dragged = false
				item_body = null


func _on_bullet_body_entered(body: Node2D) -> void:
	if body.is_in_group("items"):
		item_body = body
		$Label2.show()
		can_drag = true
		


func _on_bullet_body_exited(body: Node2D) -> void:
	if body.is_in_group("items"):
		$Label2.hide()
		can_drag = false
		item_body = null
