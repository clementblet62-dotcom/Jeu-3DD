extends RefCounted


static func make_building_model(kind: String, _def: Dictionary) -> Node3D:
	match kind:
		"bus_stop_pole":
			return _make_stop_pole()
		"bus_stop_shelter":
			return _make_stop_shelter()
		"bus_depot":
			return _make_depot()
	return _make_stop_pole()


static func make_bus_model(model: String) -> Node3D:
	match model:
		"articulated":
			return _make_bus(model, 3.6, Color(0.16, 0.42, 0.72), true)
		"electric":
			return _make_bus(model, 2.8, Color(0.12, 0.62, 0.55), false)
		_:
			return _make_bus("urban", 2.5, Color(0.82, 0.24, 0.16), false)


static func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.72
	if color.a < 0.99:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat


static func _box(root: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = _material(color)
	root.add_child(instance)
	return instance


static func _cylinder(root: Node3D, pos: Vector3, radius: float, height: float, color: Color, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius
	mesh.top_radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = pos
	instance.rotation_degrees = rotation
	instance.material_override = _material(color)
	root.add_child(instance)
	return instance


static func _sphere(root: Node3D, pos: Vector3, radius: float, color: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = _material(color)
	root.add_child(instance)
	return instance


static func _label(root: Node3D, text: String, pos: Vector3, size: int = 48, color: Color = Color.WHITE) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font_size = size
	label.pixel_size = 0.003
	label.modulate = color
	label.outline_size = 4
	label.outline_modulate = Color(0.04, 0.08, 0.12)
	label.position = pos
	root.add_child(label)
	return label


static func _make_stop_pole() -> Node3D:
	var root := Node3D.new()
	root.set_meta("transport_model_kind", "bus_stop_pole")
	_box(root, Vector3(1.45, 0.12, 1.45), Vector3(0, 0.06, 0), Color(0.68, 0.70, 0.68))
	_cylinder(root, Vector3(0, 0.95, 0), 0.075, 1.75, Color(0.24, 0.30, 0.34))
	_box(root, Vector3(0.82, 0.58, 0.09), Vector3(0, 1.72, 0), Color(0.08, 0.32, 0.68))
	_label(root, "BUS", Vector3(0, 1.72, 0.055), 54)
	_box(root, Vector3(0.82, 0.12, 0.34), Vector3(0, 0.34, 0.48), Color(0.48, 0.30, 0.16))
	_box(root, Vector3(0.10, 0.30, 0.28), Vector3(-0.32, 0.18, 0.48), Color(0.25, 0.27, 0.28))
	_box(root, Vector3(0.10, 0.30, 0.28), Vector3(0.32, 0.18, 0.48), Color(0.25, 0.27, 0.28))
	_sphere(root, Vector3(0, 2.08, 0), 0.10, Color(1.0, 0.82, 0.30))
	return root


static func _make_stop_shelter() -> Node3D:
	var root := Node3D.new()
	root.set_meta("transport_model_kind", "bus_stop_shelter")
	_box(root, Vector3(3.65, 0.14, 3.25), Vector3(0, 0.07, 0), Color(0.70, 0.72, 0.70))
	for x in [-1.55, 1.55]:
		for z in [-1.30, 1.30]:
			_box(root, Vector3(0.12, 2.05, 0.12), Vector3(x, 1.08, z), Color(0.25, 0.31, 0.35))
	_box(root, Vector3(3.75, 0.18, 3.40), Vector3(0, 2.15, 0), Color(0.16, 0.40, 0.48))
	_box(root, Vector3(3.35, 1.45, 0.07), Vector3(0, 1.15, -1.30), Color(0.48, 0.72, 0.82, 0.42))
	_box(root, Vector3(0.07, 1.45, 2.45), Vector3(-1.55, 1.15, 0), Color(0.48, 0.72, 0.82, 0.42))
	_box(root, Vector3(2.25, 0.16, 0.58), Vector3(0, 0.52, -0.55), Color(0.48, 0.30, 0.16))
	_box(root, Vector3(0.14, 0.42, 0.48), Vector3(-0.88, 0.28, -0.55), Color(0.25, 0.27, 0.28))
	_box(root, Vector3(0.14, 0.42, 0.48), Vector3(0.88, 0.28, -0.55), Color(0.25, 0.27, 0.28))
	_box(root, Vector3(0.85, 0.95, 0.08), Vector3(1.05, 1.25, 1.32), Color(0.10, 0.32, 0.62))
	_label(root, "BUS\nINFO", Vector3(1.05, 1.28, 1.37), 34)
	_cylinder(root, Vector3(-1.15, 0.38, 1.05), 0.20, 0.62, Color(0.24, 0.30, 0.28))
	_box(root, Vector3(0.52, 0.08, 0.20), Vector3(0, 2.28, 0.85), Color(1.0, 0.88, 0.48))
	return root


static func _make_depot() -> Node3D:
	var root := Node3D.new()
	root.set_meta("transport_model_kind", "bus_depot")
	_box(root, Vector3(19.2, 0.16, 23.2), Vector3(0, 0.08, 0), Color(0.58, 0.60, 0.58))
	_box(root, Vector3(13.0, 5.0, 10.0), Vector3(0, 2.58, -5.0), Color(0.72, 0.75, 0.72))
	_box(root, Vector3(13.4, 0.30, 10.4), Vector3(0, 5.15, -5.0), Color(0.26, 0.34, 0.40))
	_box(root, Vector3(5.0, 3.2, 5.0), Vector3(-6.8, 1.68, 3.0), Color(0.82, 0.82, 0.76))
	_box(root, Vector3(5.2, 0.24, 5.2), Vector3(-6.8, 3.35, 3.0), Color(0.30, 0.42, 0.48))
	for x in [-4.2, 0.0, 4.2]:
		_box(root, Vector3(3.25, 3.25, 0.16), Vector3(x, 1.72, 0.08), Color(0.20, 0.27, 0.31))
		for y in [0.65, 1.35, 2.05, 2.75]:
			_box(root, Vector3(3.0, 0.06, 0.18), Vector3(x, y, 0.18), Color(0.48, 0.55, 0.58))
	_box(root, Vector3(4.0, 2.2, 0.12), Vector3(5.8, 1.25, 5.55), Color(0.22, 0.32, 0.38))
	_label(root, "ATELIER", Vector3(5.8, 1.55, 5.63), 34)
	_box(root, Vector3(10.5, 0.10, 5.0), Vector3(0, 0.20, 7.0), Color(0.30, 0.32, 0.32))
	for x in [-4.0, 0.0, 4.0]:
		_box(root, Vector3(0.10, 0.04, 4.2), Vector3(x, 0.28, 7.0), Color(0.92, 0.92, 0.82))
		for z in [5.4, 8.6]:
			_box(root, Vector3(3.2, 0.04, 0.10), Vector3(x, 0.28, z), Color(0.92, 0.92, 0.82))
	_box(root, Vector3(3.8, 0.12, 3.0), Vector3(-6.8, 0.24, 8.0), Color(0.24, 0.52, 0.68))
	_label(root, "LAVAGE", Vector3(-6.8, 0.36, 8.0), 30, Color(0.90, 0.96, 1.0))
	_box(root, Vector3(12.0, 0.85, 0.18), Vector3(0, 4.25, 0.22), Color(0.08, 0.30, 0.62))
	_label(root, "TRANSPORTS EN COMMUN", Vector3(0, 4.28, 0.34), 42)
	for x in [-8.5, 8.5]:
		_cylinder(root, Vector3(x, 2.0, 4.5), 0.10, 4.0, Color(0.25, 0.30, 0.32))
		_box(root, Vector3(0.65, 0.16, 0.35), Vector3(x, 4.05, 4.5), Color(1.0, 0.88, 0.48))
	return root


static func _make_bus(model: String, length: float, body_color: Color, articulated: bool) -> Node3D:
	var root := Node3D.new()
	root.set_meta("transport_model_kind", "bus")
	root.set_meta("bus_model", model)
	var width := 1.02 if not articulated else 1.08
	var body_height := 1.05
	_box(root, Vector3(width, 0.20, length), Vector3(0, 0.30, 0), Color(0.16, 0.18, 0.20))
	_box(root, Vector3(width, body_height, length), Vector3(0, 0.88, 0), body_color)
	_box(root, Vector3(width * 0.92, 0.18, length * 0.96), Vector3(0, 1.48, 0), body_color.lightened(0.12))
	var glass := Color(0.30, 0.58, 0.72, 0.82)
	for side in [-1.0, 1.0]:
		for z in [-length * 0.30, 0.0, length * 0.30]:
			_box(root, Vector3(0.035, 0.48, length * 0.20), Vector3(side * (width * 0.51), 1.02, z), glass)
	_box(root, Vector3(width * 0.82, 0.52, 0.04), Vector3(0, 1.02, length * 0.51), glass)
	_box(root, Vector3(width * 0.82, 0.42, 0.04), Vector3(0, 1.00, -length * 0.51), glass)
	for side in [-1.0, 1.0]:
		_box(root, Vector3(0.04, 0.72, 0.42), Vector3(side * (width * 0.52), 0.82, length * 0.18), body_color.darkened(0.28))
		_box(root, Vector3(0.18, 0.10, 0.08), Vector3(side * (width * 0.62), 1.12, length * 0.42), Color(0.12, 0.15, 0.17))
		for z in [-length * 0.30, length * 0.30]:
			_cylinder(root, Vector3(side * (width * 0.52), 0.28, z), 0.18, 0.12, Color(0.07, 0.08, 0.09), Vector3(0, 0, 90))
	for x in [-0.30, 0.30]:
		_box(root, Vector3(0.16, 0.12, 0.05), Vector3(x, 0.62, length * 0.53), Color(1.0, 0.90, 0.52))
		_box(root, Vector3(0.16, 0.12, 0.05), Vector3(x, 0.62, -length * 0.53), Color(0.85, 0.12, 0.10))
	_label(root, "BUS", Vector3(0, 1.28, length * 0.535), 30, Color.WHITE)
	if model == "electric":
		_box(root, Vector3(width * 0.72, 0.12, length * 0.55), Vector3(0, 1.62, -0.10), Color(0.20, 0.32, 0.38))
		_box(root, Vector3(width + 0.02, 0.10, length * 0.75), Vector3(0, 0.52, 0), Color(0.30, 0.85, 0.68))
	if articulated:
		_box(root, Vector3(width * 0.80, 0.62, 0.22), Vector3(0, 0.82, 0), Color(0.12, 0.15, 0.18))
		for z in [-length * 0.42, length * 0.42]:
			_box(root, Vector3(width + 0.03, 0.10, 0.12), Vector3(0, 1.50, z), body_color.darkened(0.20))
	var wheels: Array = []
	for child in root.get_children():
		if child is MeshInstance3D and child.mesh is CylinderMesh:
			wheels.append(child)
	root.set_meta("wheels", wheels)
	return root
