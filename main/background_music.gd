extends Editor
class_name BackgroundMusicEditor

func _on_background_music_button_pressed() -> void:
	if visible == false:
		show()
	else :
		hide()
