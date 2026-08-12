extends Control

@onready var score_label: Label = $CenterContainer/VBox/ScoreLabel
@onready var best_label: Label = $CenterContainer/VBox/BestLabel

func setup(score: int, best: int) -> void:
	score_label.text = "Высота: " + str(score) + " м"
	best_label.text = "Рекорд: " + str(best) + " м"

func _on_restart_pressed() -> void:
	queue_free()
	get_tree().change_scene_to_file("res://Scenes/Levels/JumpGame.tscn")

func _on_menu_pressed() -> void:
	queue_free()
	get_tree().change_scene_to_file("res://Scenes/Levels/MainMenu.tscn")
