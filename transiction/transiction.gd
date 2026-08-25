extends Control

@export var level: PackedScene
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	EventSystem.suprise_level.connect(play_transaction)

	
	
	
func play_transaction(anim: String):
	$CanvasLayer/AnimationPlayer.play(anim)
	
func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "fade_in":
		EventSystem.change_scene.emit(level)
		play_transaction("fade_out")
