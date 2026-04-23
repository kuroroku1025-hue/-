extends Editor
class_name StoryEditor

var story_text: String = ""

func set_up(story: StoryResource) -> void:
	$Label.text = story.text
	story_text = story.text


func _on_button_pressed() -> void:
	if not current_story:
		return
	current_story.text = $TextEdit.text
	set_up(current_story)
	


func _on_story_button_pressed() -> void:
	if visible == false:
		show()
	else :
		hide()
