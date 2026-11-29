extends Node

@export_dir var path_to_levels := "res://template_scenes/levels/"

var _levels_file_names: Array[StringName]

@export_file("*.tscn")
var next_level := ""


func load_next_level() -> void:
	var target: String = next_level if not next_level.is_empty() else MaaacksMenusTemplate.get_ending_scene_path()
	SceneLoader.load_scene(target, true)
	await SceneLoader.scene_loaded
	SceneLoader.change_scene_to_resource()


func _ready() -> void:
	# ResourceLoader.list_directory() also works in exported builds, where
	# DirAccess would list "main.tscn.remap" instead of "main.tscn".
	var file_names := ResourceLoader.list_directory(path_to_levels)
	if file_names.is_empty():
		push_error("No levels found at %s" % path_to_levels)
	for file_name in file_names:
		if file_name.ends_with(".tscn"):
			# path_join adds the "/" when path_to_levels has no trailing slash.
			var level_path := path_to_levels.path_join(file_name)
			_levels_file_names.push_back(level_path)
			print("Level found at path %s" % level_path)
