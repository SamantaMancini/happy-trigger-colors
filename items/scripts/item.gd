extends Node2D
class_name Item

@export var item_data : ItemData
@onready var item: Sprite2D = $Item

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide_img()
	item.texture = item_data.sprite
	item.region_rect = item_data.rect_region
	EventSystem.show_image.connect(show_img)
	EventSystem.end_game.connect(hide_img)
	

func show_img(item_1: ItemData):
	if self.item_data == item_1:
		show()

func hide_img():
	hide()
