extends Editor
class_name SpeakerEditor

var speaker: String = ""

func set_up(story: StoryResource) -> void:
	$Label.text = story.speaker
	speaker = story.speaker


func _on_button_pressed() -> void:
	if not current_story:
		return
	current_story.speaker = $LineEdit.text
	set_up(current_story)
	


func _on_speaker_button_pressed() -> void:
	if visible == false:
		show()
	else :
		hide()
