extends Node3D

const PAN_SPEED := 40.0
const TAP_MAX_MOVE := 12.0
const BUILD_CELL := 2.0
const MAX_LEVEL := 100
const HOUSE_CAPACITY := 4
const TAX_XP := 2
const NAMES := {"route": "Route", "maison": "Maison", "parc": "Parc", "commerce": "Commerce", "ecole": "École", "hopital": "Hôpital", "usine": "Usine"}
const COSTS := {"route": 10, "maison": 50, "parc": 30, "commerce": 80, "ecole": 120, "hopital": 200, "usine": 250}
const UNLOCKS := {"route": 1, "maison": 1, "parc": 2, "commerce": 3, "ecole": 5, "hopital": 10, "usine": 15}
const BUILD_XP := {"route": 5, "maison": 15, "parc": 10, "commerce": 20, "ecole": 25, "hopital": 30, "usine": 35}
const TOOLS := ["route", "maison", "parc", "commerce", "ecole", "hopital", "usine"]

var island
var pivot: Node3D
var camera: Camera3D
var stats_label: Label
var info_label: Label
var message_label: Label
var selected_label: Label
var buildings: Dictionary = {}
var build_buttons: Dictionary = {}

var mode := "explorer"
var argent := 500
var population := 0
var bonheur := 100
var level := 1
var xp := 0
var houses := 0
var shops := 0
var parks := 0
var roads := 0
var schools := 0
var hospitals := 0
var factories := 0
var income_timer := 0.0
var growth_timer := 0.0

var cam_dist := 184.0
var azimuth := 0.0
var elevation := deg_to_rad(45.0)
var mouse_down := false
var right_down := false
var tap_candidate := false
var moved := 0.0
var touches: Dictionary = {}
var pinch_dist := 0.0


func _ready() -> void:
	_setup_environment()
	_setup_light()
	_setup_camera()
	island = preload("res://scripts/island.gd").new()
	add_child(island)
	_setup_ui()
	_refresh_unlocks()
	_select_tool("explorer")
	_update_stats()
	_update_camera()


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
	pivot = Node3D.new()
	add_child(pivot)
	camera = Camera3D.new()
	camera.fov = 60.0
	camera.far = 2000.0
	pivot.add_child(camera)
	camera.current = true


func _update_camera() -> void:
	pivot.rotation.y = azimuth
	camera.position = Vector3(0, cam_dist * sin(elevation), cam_dist * cos(elevation))
	camera.rotation_degrees = Vector3(-rad_to_deg(elevation), 0, 0)


func _setup_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	stats_label = _make_label(26)
	stats_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	stats_label.offset_top = 8
	stats_label.offset_bottom = 72
	layer.add_child(stats_label)

	info_label = _make_label(22)
	info_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	info_label.offset_top = 76
	info_label.offset_bottom = 104
	layer.add_child(info_label)

	message_label = _make_label(22)
	message_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	message_label.offset_top = -248
	message_label.offset_bottom = -208
	layer.add_child(message_label)
	message_label.text = "Gagne de l'XP en construisant et en collectant des impots pour debloquer de nouveaux batiments !"

	selected_label = _make_label(24)
	selected_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	selected_label.offset_top = -204
	selected_label.offset_bottom = -166
	layer.add_child(selected_label)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	grid.offset_top = -160
	grid.offset_bottom = -20
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(grid)

	var group := ButtonGroup.new()
	var explorer_button := _make_tool_button("Explorer", group)
	explorer_button.button_pressed = true
	explorer_button.pressed.connect(_select_tool.bind("explorer"))
	grid.add_child(explorer_button)
	for kind in TOOLS:
		var button := _make_tool_button("", group)
		button.pressed.connect(_select_tool.bind(kind))
		build_buttons[kind] = button
		grid.add_child(button)


func _make_tool_button(text: String, group: ButtonGroup) -> Button:
	var button := Button.new()
	button.text = text
	button.toggle_mode = true
	button.button_group = group
	button.add_theme_font_size_override("font_size", 18)
	return button


func _make_label(font_size: int) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _refresh_unlocks() -> void:
	for kind in TOOLS:
		var button: Button = build_buttons[kind]
		var unlocked: bool = level >= UNLOCKS[kind]
		button.disabled = not unlocked
		if unlocked:
			button.text = "%s (%d)" % [NAMES[kind], COSTS[kind]]
		else:
			button.text = "%s niv.%d" % [NAMES[kind], UNLOCKS[kind]]


func _select_tool(kind: String) -> void:
	if kind != "explorer" and level < UNLOCKS[kind]:
		return
	mode = kind
	if kind == "explorer":
		selected_label.text = "Mode : Explorer - touche un arbre ou une roche"
	else:
		selected_label.text = "Construction : %s (%d)" % [NAMES[kind], COSTS[kind]]


func xp_needed() -> int:
	return 20 + 2 * level


func add_xp(amount: int) -> void:
	if level >= MAX_LEVEL:
		return
	xp += amount
	while level < MAX_LEVEL and xp >= xp_needed():
		xp -= xp_needed()
		level += 1
		_on_level_up()
	_update_stats()


func _on_level_up() -> void:
	_refresh_unlocks()
	var unlocked_name := ""
	for kind in TOOLS:
		if UNLOCKS[kind] == level:
			unlocked_name = NAMES[kind]
	if level >= MAX_LEVEL:
		_message("Niveau maximum de 100 atteint ! Bravo !")
	elif unlocked_name != "":
		_message("Niveau %d ! Nouveau batiment debloque : %s !" % [level, unlocked_name])
	else:
		_message("Niveau %d atteint !" % level)


func _process(delta: float) -> void:
	income_timer += delta
	if income_timer >= 3.0:
		income_timer = 0.0
		_collect_taxes()
	growth_timer += delta
	if growth_timer >= 2.0:
		growth_timer = 0.0
		_update_population()

	var fwd := _ground_forward()
	var right := fwd.cross(Vector3.UP).normalized()
	var move := Vector3.ZERO
	if Input.is_key_pressed(KEY_UP):
		move += fwd
	if Input.is_key_pressed(KEY_DOWN):
		move -= fwd
	if Input.is_key_pressed(KEY_LEFT):
		move -= right
	if Input.is_key_pressed(KEY_RIGHT):
		move += right
	if move != Vector3.ZERO:
		pivot.position += move.normalized() * PAN_SPEED * delta
		_clamp_pivot()


func _ground_forward() -> Vector3:
	var fwd := -camera.global_transform.basis.z
	fwd.y = 0
	return fwd.normalized()


func _pan(delta_screen: Vector2) -> void:
	var fwd := _ground_forward()
	var right := fwd.cross(Vector3.UP).normalized()
	var k := 0.15 * cam_dist / 184.0
	pivot.position -= right * delta_screen.x * k
	pivot.position += fwd * delta_screen.y * k
	_clamp_pivot()


func _clamp_pivot() -> void:
	pivot.position.x = clampf(pivot.position.x, -60.0, 60.0)
	pivot.position.z = clampf(pivot.position.z, -60.0, 60.0)


func _rotate_view(delta: Vector2) -> void:
	azimuth -= delta.x * 0.005
	elevation = clampf(elevation + delta.y * 0.003, deg_to_rad(20.0), deg_to_rad(80.0))
	_update_camera()


func _zoom(factor: float) -> void:
	cam_dist = clampf(cam_dist * factor, 40.0, 320.0)
	_update_camera()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			mouse_down = true
			tap_candidate = true
			moved = 0.0
		else:
			mouse_down = false
			if tap_candidate and moved <= TAP_MAX_MOVE:
				handle_tap(event.position)
			tap_candidate = false
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		right_down = event.pressed
	elif event is InputEventMouseButton and event.pressed and (event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN):
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom(0.9)
		else:
			_zoom(1.1)
	elif event is InputEventMouseMotion:
		if right_down:
			_pan(event.relative)
		elif mouse_down:
			moved += event.relative.length()
			if moved > TAP_MAX_MOVE:
				tap_candidate = false
				_rotate_view(event.relative)
	elif event is InputEventScreenTouch:
		if event.pressed:
			touches[event.index] = event.position
			if touches.size() == 1:
				tap_candidate = true
				moved = 0.0
				pinch_dist = 0.0
			else:
				tap_candidate = false
				if touches.size() == 2:
					var ids := touches.keys()
					var p1: Vector2 = touches[ids[0]]
					var p2: Vector2 = touches[ids[1]]
					pinch_dist = p1.distance_to(p2)
		else:
			if touches.size() == 1 and tap_candidate and moved <= TAP_MAX_MOVE:
				handle_tap(event.position)
			touches.erase(event.index)
			tap_candidate = false
			if touches.size() < 2:
				pinch_dist = 0.0
	elif event is InputEventScreenDrag:
		var delta: Vector2 = event.position - touches.get(event.index, event.position)
		touches[event.index] = event.position
		if touches.size() >= 2:
			var ids := touches.keys()
			var p1: Vector2 = touches[ids[0]]
			var p2: Vector2 = touches[ids[1]]
			var d := p1.distance_to(p2)
			if pinch_dist <= 0.0:
				pinch_dist = d
			elif absf(d - pinch_dist) > 4.0:
				_zoom(clampf(pinch_dist / d, 0.9, 1.1))
				pinch_dist = d
			else:
				_pan(delta * 0.5)
		else:
			moved += delta.length()
			if moved > TAP_MAX_MOVE:
				tap_candidate = false
				_rotate_view(delta)


func handle_tap(screen_pos: Vector2) -> void:
	if mode == "explorer":
		var removed: String = island.try_remove_at_screen(screen_pos, camera)
		if removed == "":
			_message("Rien a enlever ici. Touche un arbre ou une roche !")
		else:
			_message("Un %s a ete enleve !" % removed)
	else:
		_place_building(screen_pos)
	_update_stats()


func build_cell_center(cell: Vector2i) -> Vector3:
	return Vector3(
		cell.x * BUILD_CELL + BUILD_CELL / 2.0 - 50.0,
		0,
		cell.y * BUILD_CELL + BUILD_CELL / 2.0 - 50.0
	)


func world_to_build_cell(p: Vector3) -> Vector2i:
	return Vector2i(floori((p.x + 50.0) / BUILD_CELL), floori((p.z + 50.0) / BUILD_CELL))


func _place_building(screen_pos: Vector2) -> void:
	var hit = island.screen_to_terrain(screen_pos, camera)
	if hit == null:
		_message("Touche le sol de l'ile !")
		return
	var cell := world_to_build_cell(hit)
	if cell.x < 0 or cell.x >= 50 or cell.y < 0 or cell.y >= 50:
		return
	if buildings.has(cell):
		_message("Case deja occupee !")
		return
	var center := build_cell_center(cell)
	var h: float = island.terrain_height_at(center.x, center.z)
	if h < 1.0:
		_message("Construis sur l'herbe, pas dans l'eau ou sur le sable !")
		return
	if island.nature_near(center, 2.0):
		_message("Il y a un arbre ou une roche ici !")
		return
	var cost: int = COSTS[mode]
	if argent < cost:
		_message("Pas assez d'argent !")
		return
	argent -= cost
	var node := make_building(mode)
	node.position = Vector3(center.x, h, center.z)
	add_child(node)
	buildings[cell] = node
	match mode:
		"maison":
			houses += 1
			bonheur -= 5
		"commerce":
			shops += 1
		"parc":
			parks += 1
			bonheur += 10
		"route":
			roads += 1
		"ecole":
			schools += 1
			bonheur += 5
		"hopital":
			hospitals += 1
			bonheur += 10
		"usine":
			factories += 1
			bonheur -= 3
	bonheur = clampi(bonheur, 0, 100)
	_message("%s construite !" % NAMES[mode])
	add_xp(BUILD_XP[mode])


func _capacity() -> int:
	return houses * HOUSE_CAPACITY + schools * 2


func _collect_taxes() -> void:
	var income := houses * 2 + shops * 5 + factories * 10
	if income > 0:
		argent += income
		_message("Impots recus : +%d" % income)
		add_xp(TAX_XP)


func _update_population() -> void:
	var capacity := _capacity()
	if population < capacity and bonheur >= 50:
		population += 1
	elif bonheur < 40 and population > 0:
		population -= 1
		_message("Des habitants sont partes...")


func _update_stats() -> void:
	var xp_text := "MAX"
	if level < MAX_LEVEL:
		xp_text = "%d/%d" % [xp, xp_needed()]
	stats_label.text = "Niveau %d/%d   XP : %s   Argent : %d\nPopulation : %d (max %d)   Bonheur : %d %%" % [
		level, MAX_LEVEL, xp_text, argent, population, _capacity(), bonheur
	]
	info_label.text = "Arbres : %d   Roches : %d" % [island.alive_trees(), island.alive_rocks()]


func _message(text: String) -> void:
	message_label.text = text


func make_building(kind: String) -> Node3D:
	var root := Node3D.new()
	match kind:
		"route":
			root.add_child(_box(Vector3(BUILD_CELL, 0.1, BUILD_CELL), Vector3(0, 0.05, 0), Color(0.25, 0.25, 0.28)))
		"maison":
			root.add_child(_box(Vector3(1.2, 1.0, 1.2), Vector3(0, 0.5, 0), Color(0.85, 0.75, 0.6)))
			var roof := MeshInstance3D.new()
			var roof_mesh := CylinderMesh.new()
			roof_mesh.top_radius = 0.0
			roof_mesh.bottom_radius = 1.0
			roof_mesh.height = 0.8
			roof_mesh.radial_segments = 4
			roof.mesh = roof_mesh
			roof.position = Vector3(0, 1.4, 0)
			roof.rotation_degrees = Vector3(0, 45, 0)
			root.add_child(_with_material(roof, Color(0.8, 0.3, 0.25)))
		"parc":
			root.add_child(_box(Vector3(BUILD_CELL, 0.1, BUILD_CELL), Vector3(0, 0.05, 0), Color(0.2, 0.6, 0.25)))
			var foliage := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			sphere.radius = 0.6
			sphere.height = 1.2
			foliage.mesh = sphere
			foliage.position = Vector3(0, 1.0, 0)
			root.add_child(_with_material(foliage, Color(0.15, 0.5, 0.2)))
		"commerce":
			root.add_child(_box(Vector3(1.4, 1.4, 1.4), Vector3(0, 0.7, 0), Color(0.3, 0.5, 0.9)))
		"ecole":
			root.add_child(_box(Vector3(1.6, 1.2, 1.6), Vector3(0, 0.6, 0), Color(0.95, 0.75, 0.3)))
			root.add_child(_box(Vector3(1.8, 0.2, 1.8), Vector3(0, 1.3, 0), Color(0.7, 0.45, 0.2)))
		"hopital":
			root.add_child(_box(Vector3(1.6, 1.4, 1.6), Vector3(0, 0.7, 0), Color(0.95, 0.95, 0.95)))
			root.add_child(_box(Vector3(1.8, 0.2, 1.8), Vector3(0, 1.5, 0), Color(0.85, 0.2, 0.2)))
		"usine":
			root.add_child(_box(Vector3(1.6, 1.2, 1.6), Vector3(0, 0.6, 0), Color(0.5, 0.5, 0.55)))
			var chimney := MeshInstance3D.new()
			var chimney_mesh := CylinderMesh.new()
			chimney_mesh.top_radius = 0.22
			chimney_mesh.bottom_radius = 0.25
			chimney_mesh.height = 1.6
			chimney.mesh = chimney_mesh
			chimney.position = Vector3(0.5, 1.8, 0.5)
			root.add_child(_with_material(chimney, Color(0.3, 0.3, 0.32)))
	return root


func _box(size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.position = pos
	return _with_material(mi, color)


func _with_material(mi: MeshInstance3D, color: Color) -> MeshInstance3D:
	mi.material_override = _material(color)
	return mi


func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	return mat
