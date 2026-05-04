extends Control

@export var dif_group : ButtonGroup


func _on_start_btn_pressed() -> void:
	var difficulty = dif_group.get_pressed_button()
	match difficulty.name:
		"noob_btn":
			get_tree().change_scene_to_file("res://Noob_Game.tscn")
		"pro_btn":
			pass
		"hacker_btn":
			pass


func _on_quit_btn_pressed() -> void:
	get_tree().quit()
