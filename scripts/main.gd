extends Node3D

var island
var camera: Camera3D
var info_label: Label
var message_label: Label


func _ready() -> void:
	_setup_environment()
	_setup_light()
	_setup_camera()
	island = preload("res://scripts/island.gd").new()
	add_child(island)
	_setup_ui()
	_update_info()


func _setup_environment() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.55, 0.75, 0.95)
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	add_child(world_environment)


func _setup_light() -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-50, -30, 0)
	add_child(light)


func _setup_camera() -> void:
	camera = Camera3D.new()
	camera.position = Vector3(0, 130, 130)
	camera.rotation_degrees = Vector3(-45, 0, 0)
	camera.fov = 60.0
	camera.far = 2000.0
	add_child(camera)
	camera.current = true


func _setup_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	info_label = _make_label(30)
	info_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	info_label.offset_top = 16
	info_label.offset_bottom = 56
	layer.add_child(info_label)

	message_label = _make_label(26)
	message_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	message_label.offset_top = -70
	message_label.offset_bottom = -24
	layer.add_child(message_label)
	message_label.text = "Touche un arbre ou une roche pour l'enlever !"


func _make_label(font_size: int) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		handle_tap(event.position)


func handle_tap(screen_pos: Vector2) -> void:
	var removed: String = island.try_remove_at_screen(screen_pos, camera)
	if removed == "":
		message_label.text = "Rien a enlever ici. Touche un arbre ou une roche !"
	else:
		message_label.text = "Un %s a ete enleve !" % removed
	_update_info()


func _update_info() -> void:
	info_label.text = "Arbres : %d    Roches : %d" % [island.alive_trees(), island.alive_rocks()]
