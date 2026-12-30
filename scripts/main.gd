extends Node3D

const COSTS := {"route": 10, "maison": 50, "commerce": 80, "parc": 30}
const NAMES := {"route": "Route", "maison": "Maison", "commerce": "Commerce", "parc": "Parc"}
const TOOLS := ["route", "maison", "commerce", "parc"]
const HOUSE_CAPACITY := 4

var city
var camera: Camera3D
var stats_label: Label
var message_label: Label
var selected_label: Label

var selected := "maison"
var argent := 500
var population := 0
var bonheur := 100
var houses := 0
var shops := 0
var parks := 0
var roads := 0
var income_timer := 0.0
var growth_timer := 0.0


func _ready() -> void:
	_setup_environment()
	_setup_light()
	_setup_camera()
	city = preload("res://scripts/city.gd").new()
	add_child(city)
	_setup_ui()
	_update_stats()


func _setup_environment() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.53, 0.75, 0.95)
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	add_child(world_environment)


func _setup_light() -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-50, -30, 0)
	light.shadow_enabled = true
	add_child(light)


func _setup_camera() -> void:
	camera = Camera3D.new()
	camera.position = Vector3(0, 18, 18)
	camera.rotation_degrees = Vector3(-45, 0, 0)
	camera.fov = 60.0
	add_child(camera)
	camera.current = true


func _setup_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	stats_label = _make_label(32)
	stats_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	stats_label.offset_top = 16
	stats_label.offset_bottom = 60
	layer.add_child(stats_label)

	message_label = _make_label(26)
	message_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	message_label.offset_top = 66
	message_label.offset_bottom = 104
	layer.add_child(message_label)
	_message("Choisis un élément, puis touche une case de la ville !")

	selected_label = _make_label(28)
	selected_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	selected_label.offset_top = -164
	selected_label.offset_bottom = -116
	layer.add_child(selected_label)
	_select_tool(selected)

	var bar := HBoxContainer.new()
	bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_top = -104
	bar.offset_bottom = -24
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 10)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(bar)

	var group := ButtonGroup.new()
	for kind in TOOLS:
		var button := Button.new()
		button.text = "%s (%d)" % [NAMES[kind], COSTS[kind]]
		button.toggle_mode = true
		button.button_group = group
		button.button_pressed = kind == selected
		button.pressed.connect(_select_tool.bind(kind))
		bar.add_child(button)


func _make_label(font_size: int) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _select_tool(kind: String) -> void:
	selected = kind
	selected_label.text = "Construction : %s" % NAMES[kind]


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_try_place(event.position)


func _try_place(screen_pos: Vector2) -> void:
	var from := camera.project_ray_origin(screen_pos)
	var dir := camera.project_ray_normal(screen_pos)
	if absf(dir.y) < 0.0001:
		return
	var t := -from.y / dir.y
	if t <= 0:
		return
	place_at_cell(city.world_to_cell(from + dir * t))


func place_at_cell(cell: Vector2i) -> void:
	if not city.is_inside(cell):
		return
	if not city.is_free(cell):
		_message("Case déjà occupée !")
		return
	var cost: int = COSTS[selected]
	if argent < cost:
		_message("Pas assez d'argent !")
		return
	argent -= cost
	city.build(cell, selected)
	match selected:
		"maison":
			houses += 1
			bonheur = maxi(0, bonheur - 5)
		"commerce":
			shops += 1
		"parc":
			parks += 1
			bonheur = mini(100, bonheur + 10)
		"route":
			roads += 1
	_message("%s construite !" % NAMES[selected])
	_update_stats()


func _process(delta: float) -> void:
	income_timer += delta
	if income_timer >= 3.0:
		income_timer = 0.0
		_collect_taxes()
	growth_timer += delta
	if growth_timer >= 2.0:
		growth_timer = 0.0
		_update_population()


func _collect_taxes() -> void:
	var income := houses * 2 + shops * 5
	if income > 0:
		argent += income
		_message("Impôts recueillis : +%d" % income)
		_update_stats()


func _update_population() -> void:
	var capacity := houses * HOUSE_CAPACITY
	if population < capacity and bonheur >= 50:
		population += 1
	elif bonheur < 40 and population > 0:
		population -= 1
		_message("Des habitants sont partis...")
	_update_stats()


func _update_stats() -> void:
	stats_label.text = "Argent : %d    Population : %d (max %d)    Bonheur : %d %%" % [
		argent, population, houses * HOUSE_CAPACITY, bonheur
	]


func _message(text: String) -> void:
	message_label.text = text
