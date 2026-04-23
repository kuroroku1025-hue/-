extends Node
class_name Main

signal game_started()
signal game_loading(id: int)
signal quit()
signal next_story()

func game_start() -> void:
	game_started.emit()

func game_quit() -> void:
	get_tree().quit()
