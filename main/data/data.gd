extends Node
class_name DataManager

signal send_choice(choice: Dictionary[int, String])
signal send_story(story: StoryResource)

signal game_saved(id: int, success: bool)
signal game_loaded(id: int, success: bool)
signal game_end()

@export var max_selection: int = 3
@export var data : Array[StoryResource]

var base_path: String = "user://stories"
var current_path: String = "user://stories"

var lookup: Dictionary = {}
var current_story: StoryResource = null

var is_choicing: bool = false
var has_story: bool = false

# Called when the node enters the scene tree for the first time.
func _ready():
	init_story_path()
	load_or_create_story_folder(current_path)
	
	Signalbus.story_created.connect(apply_story)
	Signalbus.story_deleted.connect(delete_story)

func init_story_path() -> void:
	var config = ConfigFile.new()
	var err = config.load("user://data.cfg")
	
	# 默认路径
	current_path = base_path
	
	if err == OK:
		var saved_path = config.get_value("story", "path", "")
		
		# 有记录 && 路径有效
		if saved_path != "" and DirAccess.dir_exists_absolute(saved_path):
			current_path = saved_path
	
	# ❗如果路径无效 or 没记录 → 使用 base_path 并确保存在
	if not DirAccess.dir_exists_absolute(current_path):
		DirAccess.make_dir_recursive_absolute(current_path)
	
	# ✅ 写回（统一修正）
	config.set_value("story", "path", current_path)
	config.save("user://data.cfg")

func load_or_create_story_folder(path: String) -> void:
	var dir := DirAccess.open(path)
	
	# 如果文件夹不存在，就创建
	if dir == null:
		var err = DirAccess.make_dir_recursive_absolute(path)
		if err != OK:
			push_error("创建文件夹失败: %s" % path)
			return
		dir = DirAccess.open(path)
	
	# 保险检查
	if dir == null:
		push_error("无法打开文件夹: %s" % path)
		return
	
	# 清空现有数据（如果你不想清可以删掉）
	data.clear()
	
	# 开始遍历
	dir.list_dir_begin()
	var file_name = dir.get_next()
	
	while file_name != "":
		if not dir.current_is_dir():
			# 只处理资源文件
			if file_name.ends_with(".tres") or file_name.ends_with(".res"):
				var full_path = path.path_join(file_name)
				var res = ResourceLoader.load(full_path)
				
				if res is StoryResource:
					data.append(res)
		
		file_name = dir.get_next()
	
	dir.list_dir_end()
	
	rebuild_lookup()
	$"../CanvasLayer/EditorPanel/Path/Label".text = "保存位置：" + ProjectSettings.globalize_path(current_path)

func rebuild_lookup():
	lookup.clear()
	for s in data:
		if s is StoryResource:
			lookup[s.id] = s
	
	if lookup.size() > 0:
		has_story = true
	else:
		has_story = false

#============================================

func game_start() -> void:
	if lookup.size() > 0:
		has_story = true
	else:
		has_story = false
		return
		
	if lookup.has(0):
		change_story(0)
		process_choice(current_story)

func game_continue(id: int) -> void:
	if not has_story:
		return
		
	load_game(id)

#============================================

func get_next_story() -> void:
	if not has_story:
		return
	
	if not current_story:
		change_story(0)
		return
	
	var choices: Dictionary[int, String] = current_story.choices
	
	if choices.size() <= 0:
		push_error("Story index %s" %current_story.id + " has not next story id.")
		return
	
	if choices.size() > max_selection:
		push_error("Story index %s" %current_story.id + " choices is more then %s." %max_selection)
		return
	
	if not process_choice(current_story):
		var id = choices.keys()[0]
		change_story(id)

func process_choice(story: StoryResource) -> bool:
	if not has_story:
		return false
	
	if not story:
		return false
	
	var choices: Dictionary[int, String] = story.choices
	if not is_choicing:
		send_choice.emit(story.choices)
		is_choicing = true
	
	if choices.size() > 1 and choices.size() <= max_selection:
		return true
	else:
		return false

func change_story(id: int) -> void:
	if not has_story:
		return
	
	if id == -1:
		game_end.emit()
		return
	
	is_choicing = false
	current_story = get_story(id)
	
	if not current_story:
		push_error("Story id %s not found." % id)
		return
	
	send_story.emit(current_story)

func save_game(slot: int) -> void:
	if not has_story:
		return
	
	var success: bool = false
	
	if not current_story:
		game_saved.emit(-1, success)
		return
	
	# ✅ 确保目录存在
	var dir := DirAccess.open("user://saves")
	if dir == null:
		DirAccess.make_dir_recursive_absolute("user://saves")
	
	var _data = {
		"story_id": current_story.id
	}
	
	var file = FileAccess.open("user://saves/save_%d.json" % slot, FileAccess.WRITE)
	file.store_string(JSON.stringify(_data))
	file.close()
	
	success = true
	game_saved.emit(slot, success)


func load_game(slot: int) -> void:
	if not has_story:
		return
		
	var path = "user://saves/save_%d.json" % slot
	var story_id: int = -1
	var success: bool = false
	
	if not FileAccess.file_exists(path):
		game_loaded.emit(slot, success)
		return
	
	var file = FileAccess.open(path, FileAccess.READ)
	var text = file.get_as_text()
	file.close()
	
	var _data = JSON.parse_string(text)
	
	if typeof(_data) != TYPE_DICTIONARY:
		push_error("Save data corrupted")
		game_loaded.emit(slot, success)
		return
	
	story_id = _data.get("story_id", -1)
	
	if story_id < 0:
		game_loaded.emit(story_id, success)
		return
	
	change_story(story_id)
	
	if current_story:
		success = true
		game_loaded.emit(current_story.id, success)
	else:
		success = false
		game_loaded.emit(slot, success)
		
	process_choice(current_story)


func quick_save() -> void:
	save_game(0)

func quick_load() -> void:
	load_game(0)

func get_all_save_data(max_slot: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	
	for slot in range(max_slot):
		var path = "user://saves/save_%d.json" % slot
		
		if not FileAccess.file_exists(path):
			result.append({})  # 空存档
			continue
		
		var file = FileAccess.open(path, FileAccess.READ)
		if not file:
			result.append({})
			continue
		
		var text = file.get_as_text()
		file.close()
		
		var _data = JSON.parse_string(text)
		
		if typeof(_data) != TYPE_DICTIONARY:
			push_error("Save data corrupted at slot %d" % slot)
			result.append({})
			continue
		
		result.append(_data)
	
	return result


#============================================

func get_story(id: int) -> StoryResource:
	return lookup.get(id, null)

func apply_story(story: StoryResource) -> void:
	if not story:
		return

	if story.id >= 0:
		lookup[story.id] = story

func delete_story(story: StoryResource) -> void:
	if not story:
		return
	
	lookup.erase(story.id)

func find_last_id(id: int) -> int:
	var keys = lookup.keys()
	keys.sort()
	
	var index := keys.bsearch(id)
	index -= 1
	
	if index >= 0:
		return keys[index]
	
	return -3
	
func find_next_id(id: int) -> int:
	var keys = lookup.keys()
	keys.sort()
	
	var index := keys.bsearch(id)
	
	# 如果刚好存在这个 id
	if index < keys.size() and keys[index] == id:
		index += 1
	
	if index < keys.size():
		return keys[index]
	
	return -3
#============================================

func get_story_resource_file(story: StoryResource) -> void:
	# 1️⃣ 确保目录存在
	if not DirAccess.dir_exists_absolute(current_path):
		DirAccess.make_dir_recursive_absolute(current_path)
	
	# 2️⃣ 生成文件名（建议用名字或ID）
	var safe_name = story.story_name.strip_edges()
	if safe_name == "":
		safe_name = "story"
	
	# 简单防冲突（可以以后升级）
	var file_path = current_path.path_join("%s.tres" % safe_name)
	
	# 3️⃣ 保存
	var err = ResourceSaver.save(story, file_path)
	
	if err != OK:
		push_error("保存失败: %s" % file_path)
	else:
		print("保存成功: ", file_path)
	
	# 4️⃣ 可选：立即加入数据
	data.append(story)
	rebuild_lookup()

func clean_story_resources() -> void:
	if not DirAccess.dir_exists_absolute(current_path):
		return
	
	var dir := DirAccess.open(current_path)
	if dir == null:
		push_error("无法打开目录: %s" % current_path)
		return
	
	dir.list_dir_begin()
	var file_name = dir.get_next()
	
	while file_name != "":
		if not dir.current_is_dir():
			if file_name.ends_with(".tres") or file_name.ends_with(".res"):
				var full_path = current_path.path_join(file_name)
				
				var res = ResourceLoader.load(full_path)
				
				# ⚠️ 混用检测
				if not (res is StoryResource):
					push_warning("检测到非 StoryResource 的 tres 文件: %s" % file_name)
				
				# 删除
				var err = DirAccess.remove_absolute(full_path)
				if err != OK:
					push_error("删除失败: %s" % full_path)
		
		file_name = dir.get_next()
	
	dir.list_dir_end()

func save_all_from_lookup() -> void:
	if not DirAccess.dir_exists_absolute(current_path):
		DirAccess.make_dir_recursive_absolute(current_path)
	
	for id in lookup.keys():
		var story: StoryResource = lookup[id]
		
		if not story:
			continue
		
		var file_path = current_path.path_join("story_%d.tres" % story.id)
		
		var err = ResourceSaver.save(story, file_path)
		
		if err != OK:
			push_error("保存失败: %s" % file_path)
		else:
			print("保存: ", file_path)

func rebuild_all_resources() -> void:
	clean_story_resources()
	save_all_from_lookup()


func _on_choices_choiced(id: int) -> void:
	change_story(id)


func _on_file_dialog_dir_selected(dir: String) -> void:
	# 1️⃣ 基本校验（可选但建议）
	if dir == "":
		return
	
	if not DirAccess.dir_exists_absolute(dir):
		push_error("选择的路径无效: %s" % dir)
		return
	
	# 2️⃣ 更新当前路径
	current_path = dir
	
	# 3️⃣ 写入 data.cfg
	var config = ConfigFile.new()
	config.load("user://data.cfg")  # 不关心是否存在
	
	config.set_value("story", "path", current_path)
	config.save("user://data.cfg")
	
	# 4️⃣ 重新加载故事数据
	load_or_create_story_folder(current_path)


func _on_review_story_created(story: StoryResource) -> void:
	get_story_resource_file(story)
