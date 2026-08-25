extends Node

@warning_ignore_start("unused_signal")

signal show_image(item: ItemData)
signal cube_die(item: ItemData, cube: Node2D)
signal change_color
signal end_game
signal suprise_level(anim: String)
signal spawn_confetti(cube: Node2D)
signal change_scene(scene: PackedScene)
signal error(on_confetti: bool, cube: Node2D)
signal right(on_confetti: bool, cube: Node2D)
signal reset_icon_player
signal start_game
signal pause_game
signal last_cube(timer:float)
signal show_victory(t: String, colors: Color)
signal resume_game
