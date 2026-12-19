extends Node

class_name Main

@onready var level: Node = $Level


func _ready() -> void:
	Global.change_level_to.connect(_on_change_level)


func _on_change_level(new_level_path: String) -> void:
	for child: Node in level.get_children():
		child.queue_free()
	var new_level_res: Resource = load(new_level_path)
	if new_level_res:
		var new_level = new_level_res.instantiate()
		level.add_child(new_level)
