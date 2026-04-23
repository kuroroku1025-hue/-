extends Editor
class_name BehaveEditor

var behave: CharacterBehave = null
var behave_packscene: PackedScene = null

func set_up(story: StoryResource) -> void:
	behave_packscene = story.character_behave
	
	for child in get_children():
		if child is CharacterBehave:
			child.queue_free()
	
	if not story.character_behave:
		return

	var _behave = story.character_behave.instantiate()
		
	if _behave is not CharacterBehave:
		_behave.queue_free()
		return
	
	behave = _behave


func _on_behave_button_pressed() -> void:
	if visible == false:
		show()
	else :
		hide()
