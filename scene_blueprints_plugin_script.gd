@tool
extends EditorPlugin

var dock

func _enter_tree():
	dock = preload("res://addons/scene_blueprints_plugin/plugin_control.tscn").instantiate()
	add_control_to_bottom_panel(dock, "Blueprints")  # Tab name
	dock.request_open_scene.connect(_open_scene_in_editor)

func _exit_tree():
	if dock:
		remove_control_from_bottom_panel(dock)
		dock.free()
		dock = null

func _open_scene_in_editor(path: String):
	var ei := get_editor_interface()
	ei.open_scene_from_path(path)
	# optional: highlight in FileSystem dock
	var fsd := ei.get_file_system_dock()
	if fsd:
		fsd.navigate_to_path(path)
