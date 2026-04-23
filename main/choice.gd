extends Editor
class_name ChoiceEditor

@onready var box: = $ScrollContainer/VBoxContainer
@onready var add_id_spin_box: = $ChoiceAddPanel/SpinBox
@onready var add_text: = $ChoiceAddPanel/LineEdit

@export var choice_edit_panel: PackedScene

var choices: Dictionary[int, String] = {}

func set_up(story: StoryResource) -> void:
	choices = story.choices
	
	for child in box.get_children():
		if child is ChoiceEditPanel:
			child.queue_free()
			
	if story.choices.size() < 1:
		return
		
	if not choice_edit_panel:
		push_error("Review/Choices: choice_edit_panel is not found.")
		return
	
	var text = choice_edit_panel.instantiate()
	if text is not ChoiceEditPanel:
		text.queue_free()
		return
	else:
		text.queue_free()
	
	var keys: Array = story.choices.keys()
	for i in range(keys.size()):
		var panel = choice_edit_panel.instantiate()
		box.add_child(panel)
		panel.set_up(story, keys[i])


func _on_choices_button_pressed() -> void:
	if visible == false:
		show()
	else :
		hide()


func _on_add_pressed() -> void:
	if not current_story:
		return
	
	if current_story.choices.has(add_id_spin_box.value):
		return
	
	current_story.choices[add_id_spin_box.value] = add_text.text
	Signalbus.reset_story.emit(current_story)
