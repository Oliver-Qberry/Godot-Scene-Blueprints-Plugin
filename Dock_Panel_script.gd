@tool
extends Control

signal request_open_scene(path: String)

const TEMPLATE_DIR := "res://addons/scene_blueprints_plugin/Templates/"
const OUTPUT_DIR := "res://Scenes/Levels/"

@onready var buttons_vbox := $MarginContainer/VBoxContainer/HBoxContainer/Buttons
@onready var name_field := $MarginContainer/VBoxContainer/HBoxContainer/NameField
@onready var refresh_btn := $MarginContainer/VBoxContainer/HBoxContainer/RefreshBtn

func _ready():
	# Clear old buttons
	for c in buttons_vbox.get_children():
		c.queue_free()
	
	var dir := DirAccess.open(TEMPLATE_DIR)
	if dir == null:
		push_error("Templates folder not found: %s" % TEMPLATE_DIR)
		return
	
	dir.list_dir_begin()
	while true:
		var f := dir.get_next()
		if f == "":
			break
		if dir.current_is_dir():
			continue
		if f.ends_with(".tscn"):
			var btn := Button.new()
			btn.text = f.get_basename()
			btn.tooltip_text = f
			btn.pressed.connect(_on_template_pressed.bind(f))
			buttons_vbox.add_child(btn)
	dir.list_dir_end()



func _on_template_pressed(template_file: String):
	var template_path := TEMPLATE_DIR + template_file
	var source_scene: PackedScene = load(template_path)
	if source_scene == null:
		push_error("Template not found: %s" % template_path)
		return

	# Decide output folder based on template name
	var output_dir := _get_output_dir_for_template(template_file)
	_ensure_dir(output_dir)

	# Build new file name
	var base : String = name_field.text.strip_edges()
	if base.is_empty():
		base = "%s_%d" % [template_file.get_basename(), Time.get_unix_time_from_system()]
	base = _sanitize_name(base)

	var output_path := "%s%s.tscn" % [output_dir, base]

	# Save the template scene directly under the new path
	var err := ResourceSaver.save(source_scene, output_path)
	if err != OK:
		push_error("Failed to save new scene at %s: %s" % [output_path, error_string(err)])
		return

	print("✅ Created new scene: ", output_path)
	name_field.text = ""
	request_open_scene.emit(output_path)




func _sanitize_name(name: String) -> String:
	# Basic cleanup: remove characters that are bad for filenames
	var bad := ['/','\\',':','*','?','"','<','>','|']
	for ch in bad:
		name = name.replace(ch, "_")
	return name


func _get_output_dir_for_template(template_file: String) -> String:
	var name := template_file.to_lower()
	if "level" in name:
		return "res://Scenes/Levels/"
	elif "character" in name:
		return "res://Scenes/Characters/"
	elif "enemy" in name:
		return "res://Scenes/Enemies/"
	else:
		return "res://Scenes/Misc/"


func _ensure_dir(path: String):
	var dir := DirAccess.open("res://")
	if dir == null:
		push_error("Could not open res://")
		return
	var err := dir.make_dir_recursive(path)
	if err != OK and err != ERR_ALREADY_EXISTS:
		push_error("Failed to create directory %s: %s" % [path, error_string(err)])
