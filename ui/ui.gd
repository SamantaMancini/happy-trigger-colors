extends Control
class_name Ui

@onready var color_rect: ColorRect = $VBoxContainer/ColorRect
@onready var bullet: Sprite2D = $VBoxContainer/ColorRect/Bullet
@onready var grid_container: GridContainer = $GridContainer
@onready var number: Label = $GridContainer2/Number
@onready var number_2: Label = $GridContainer2/Number2
@onready var panel: Panel = $Panel
@onready var menu_pause: VBoxContainer = $Panel/menu_pause
@onready var title: Label = $Panel/Title
@onready var title_2: Label = $Panel/Title2
@onready var label: RichTextLabel = $Label
@onready var v_box_container: VBoxContainer = $VBoxContainer
@onready var grid_container_2: GridContainer = $GridContainer2



var font = preload("res://assets/nes.ttf")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	number.text = str(GameState_1.counter_cube)
	number_2.text = str(GameState_1.max_counter)
	EventSystem.end_game.connect(hide_ui)
	EventSystem.pause_game.connect(pause_menu)
	EventSystem.start_game.connect(hide_menu)
	EventSystem.show_victory.connect(show_perfect)
	GameState_1.selected_bullet(color_rect, bullet, true)
	update_ui_counters()
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	number.text = str(GameState_1.counter_cube)
	number_2.text = str(GameState_1.max_counter)
	GameState_1.selected_bullet(color_rect, bullet, true)
	update_ui_counters()
	if GameState_1.current_state == GameState_1.states.MENU:
		menu()
	if label.self_modulate.a == 0:
		label.self_modulate.a = 1
		
func hide_ui():
	grid_container.hide()
	grid_container_2.hide()
	v_box_container.hide()

func hide_menu():
	panel.hide()
	
func menu():
	menu_pause.hide()
	title.text = "HAPPY TRIGGER"
	panel.show()
	title_2.show()

func update_ui_counters():
	for child in grid_container.get_children():
		child.queue_free()
		
	for key in GameState_1.datas[2].keys():
		var value = GameState_1.datas[2][key]
		var color_name = ColorRect.new()
		color_name.custom_minimum_size = Vector2(32, 32)
		color_name.mouse_filter = color_name.MOUSE_FILTER_IGNORE
		color_name.color = key.to_upper()
		grid_container.add_child(color_name)
		
		var label_value = Label.new()
		label_value.text = str(value)
		label_value.add_theme_font_override("font", font)
		label_value.add_theme_font_size_override("font_size", 35)
		grid_container.add_child(label_value)
	
	
func pause_menu():
	panel.show()
	menu_pause.show()
	title_2.hide()
	title.text = "PAUSE"


func _on_resume_pressed() -> void:
	EventSystem.pause_game.emit()
	panel.hide()


func _on_quit_pressed() -> void:
	get_tree().quit()

func show_perfect(text: String, base_color: Color):
	label.show()
	
	if text == "Perfect":
		var rainbow_text = ""
		for i in range(text.length()):
			var hue = (i / float(text.length())) + Time.get_ticks_msec() / 1000.0 * 0.5
			hue = fmod(hue, 1.0)
			var color = Color.from_hsv(hue, 0.8, 0.8)
			rainbow_text += "[color=%s]%s[/color]" % [color.to_html(false), text[i]]
			label.text = rainbow_text
	else:
		var green_color = ""
		green_color += "[color=%s]%s[/color]" % [base_color.to_html(false), text]
		label.text = green_color
	
	var tween = create_tween()
	tween.tween_property($Label, "self_modulate:a", 0, 1)
	tween.tween_callback(label.hide)
