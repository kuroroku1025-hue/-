extends Resource
class_name StoryResource

@export var story_name: String = ""
@export var story_discription: String = ""

@export var id: int = -1
@export var choices: Dictionary[int, String] = {}

@export var character_image: String = ""
@export var background_image: String = ""
@export var speaker: String = ""
@export var text: String = ""
@export var character_behave: PackedScene = null
@export var background_music: String = ""
