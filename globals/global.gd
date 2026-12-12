extends Node

signal level_changed


func change_level(scene_path: String):
	level_changed.emit(scene_path)
