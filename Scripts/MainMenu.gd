extends Control

@onready var best_label: Label = $CenterContainer/VBox/BestLabel

const SAVE_PATH = "user://jump_record.dat"

func _ready() -> void:
	var best = 0
	if FileAccess.file_exists(SAVE_PATH):
		var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
		best = f.get_32()
	best_label.text = "Рекорд: " + str(best) + " м"

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/Levels/JumpGame.tscn")
