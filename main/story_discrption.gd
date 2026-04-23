extends Editor
class_name StoryDiscriptionEditor

var story_discription: String = ""

func set_up(story: StoryResource) -> void:
	$Label.text = story.story_discription
	story_discription = story.story_discription


func _on_button_pressed() -> void:
	if not current_story:
		return
	current_story.story_discription = $TextEdit.text
	set_up(current_story)


func _on_story_discription_button_pressed() -> void:
	if visible == false:
		show()
	else :
		hide()
