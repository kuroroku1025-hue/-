extends Editor
class_name BackgroundEditor

@onready var img_dialog := $"../../../../../../../../BackgroundDialog"

var update_img: Texture2D = null
var img: Texture2D = null

# 当前选择的图片路径（关键）
var update_img_path: String = ""

func set_up(story: StoryResource) -> void:
	if not story:
		return
	
	# ✅ 从路径加载图片
	if story.background_image != "":
		var image := Image.new()
		var err = image.load(story.background_image)
		
		if err == OK:
			img = ImageTexture.create_from_image(image)
			$TextureRect.texture = img
		else:
			$TextureRect.texture = null
	else:
		$TextureRect.texture = null


func _on_button_pressed() -> void:
	if update_img_path != "" and current_story:
		# ✅ 只保存路径，不保存 Texture
		current_story.background_image = update_img_path
		
		set_up(current_story)


func _on_update_pressed() -> void:
	img_dialog.popup_centered()


func _on_background_dialog_file_selected(path: String) -> void:
	var image := Image.new()
	var err = image.load(path)
	
	if err != OK:
		print("加载失败")
		return
	
	# ✅ 1. 复制到 user://（非常关键，否则原路径可能失效）
	var save_path := "user://images/bg_%d.png" % Time.get_unix_time_from_system()
	
	var dir := DirAccess.open("user://")
	if not dir.dir_exists("images"):
		dir.make_dir("images")
	
	image.save_png(save_path)
	
	# ✅ 2. 记录路径
	update_img_path = save_path
	
	# ✅ 3. 仅用于预览
	update_img = ImageTexture.create_from_image(image)
	$Preview/TextureRect.texture = update_img


func _on_background_button_pressed() -> void:
	visible = not visible


func _on_delete_pressed() -> void:
	if current_story:
		current_story.background_image = ""
		Signalbus.reset_story.emit(current_story)
