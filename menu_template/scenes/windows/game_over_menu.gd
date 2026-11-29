@tool
extends PopupWindowPanel

## Path to a main menu scene.
## Will use ProjectSettings paths if left empty.
@export_file("*.tscn") var main_menu_scene_path: String

@onready var main_menu_confirmation = %MainMenuConfirmation
@onready var exit_confirmation = %ExitConfirmation
@onready var main_menu_button = %MainMenuButton
@onready var exit_button = %ExitButton
## If Maaack's Scene Loader is installed, then it will be used to change scenes.
@onready var scene_loader_node = get_tree().root.get_node_or_null(^"SceneLoader")

var open_window: Node
var restarting: bool = false


func get_main_menu_scene_path() -> String:
	return MaaacksMenusTemplate.get_main_menu_path(main_menu_scene_path)


func close_window() -> void:
	if open_window != null:
		if open_window.has_method(&"close"):
			open_window.close()
		else:
			open_window.hide()
		open_window = null


func _load_scene(scene_path: String) -> void:
	_scene_tree.paused = false
	if scene_loader_node:
		scene_loader_node.load_scene(scene_path)
	else:
		get_tree().change_scene_to_file(scene_path)


func _show_window(window: Control) -> void:
	window.show()
	open_window = window
	await window.hidden
	open_window = null


func _handle_cancel_input() -> void:
	if open_window != null:
		close_window()
	else:
		super._handle_cancel_input()


func _refresh_exit_button() -> void:
	exit_button.visible = !OS.has_feature("web")


func _refresh_main_menu_button() -> void:
	main_menu_button.visible = !get_main_menu_scene_path().is_empty()


func _ready() -> void:
	super._ready()
	_refresh_exit_button()
	_refresh_main_menu_button()
	main_menu_confirmation.confirmed.connect(_on_main_menu_confirmation_confirmed)
	exit_confirmation.confirmed.connect(_on_exit_confirmation_confirmed)
	closed.connect(_on_closed)


## Closing the window unpauses the game, so the reload waits until it has closed.
func _on_restart_button_pressed() -> void:
	restarting = true
	close()


func _on_closed() -> void:
	if not restarting:
		return
	restarting = false
	# Deferred: reloading removes this scene from the tree right away,
	# and close() still has work to do on this node after emitting `closed`.
	_reload_current_scene.call_deferred()


func _reload_current_scene() -> void:
	if scene_loader_node:
		scene_loader_node.reload_current_scene()
	else:
		get_tree().reload_current_scene()


func _on_main_menu_button_pressed() -> void:
	_show_window(main_menu_confirmation)


func _on_exit_button_pressed() -> void:
	_show_window(exit_confirmation)


func _on_main_menu_confirmation_confirmed():
	_load_scene(get_main_menu_scene_path())


func _on_exit_confirmation_confirmed():
	get_tree().quit()
