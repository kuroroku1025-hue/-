extends Editor
class_name CharacterEditor

@onready var img_dialog := $"../../../../../../../../CharacterDialog"

var update_img: Texture2D = null
var img: Texture2D = null

# ✅ 新增：路径
var update_img_path: String = ""

func set_up(story: StoryResource) -> void:
	if not story:
		return
	
	# ✅ 从路径加载
	if story.character_image != "":
		var image := Image.new()
		var err = image.load(story.character_image)
		
		if err == OK:
			img = ImageTexture.create_from_image(image)
			$TextureRect.texture = img
		else:
			$TextureRect.texture = null
	else:
		$TextureRect.texture = null


func _on_button_pressed() -> void:
	if update_img_path != "" and current_story:
		# ✅ 保存路径而不是 Texture
		current_story.character_image = update_img_path
		
		set_up(current_story)


func _on_update_pressed() -> void:
	img_dialog.popup_centered()


func _on_character_dialog_file_selected(path: String) -> void:
	var image := Image.new()
	var err = image.load(path)
	
	if err != OK:
		print("加载失败")
		return
	
	# ✅ 保存到 user://
	var save_path := "user://images/char_%d.png" % Time.get_unix_time_from_system()
	
	var dir := DirAccess.open("user://")
	if not dir.dir_exists("images"):
		dir.make_dir("images")
	
	image.save_png(save_path)
	
	# ✅ 记录路径
	update_img_path = save_path
	
	# ✅ 仅用于预览
	update_img = ImageTexture.create_from_image(image)
	$Preview/TextureRect.texture = update_img


func _on_character_button_pressed() -> void:
	visible = not visible


func _on_delete_pressed() -> void:
	if current_story:
		current_story.character_image = ""
		Signalbus.reset_story.emit(current_story)
