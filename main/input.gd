extends Node

# Called when the node enters the scene tree for the first time.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("input_text_and_creat"):
		$"../CanvasLayer/EditorPanel/TabContainer/故事编辑/Review/VBoxContainer/ScrollContainer/VBoxContainer/Story/Apply".emit_signal("pressed")
		$"../CanvasLayer/EditorPanel/TabContainer/故事编辑/Review/VBoxContainer/ID/HBoxContainer/Create".emit_signal("pressed")
	if event.is_action_pressed("next_story") \
	and $"../CanvasLayer".current_state == MainCanvasLayer.UIState.STORY \
	and not is_mouse_over_button():
	
		$"../CanvasLayer/StoryBoard/Board/Config/GridContainer/Next".emit_signal("pressed")

		
	if event.is_action_pressed("fullscreen_toggle"):
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func is_mouse_over_button() -> bool:
	var c = get_viewport().gui_get_hovered_control()
	return c is BaseButton
