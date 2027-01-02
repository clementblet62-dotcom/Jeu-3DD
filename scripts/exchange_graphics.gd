extends RefCounted


static func make_model() -> Node3D:
	var root := Node3D.new()
	root.set_meta("exchange_model", true)
	_box(root, Vector3(10.0, 0.20, 8.0), Vector3(0, 0.10, 0), Color(0.62, 0.64, 0.62))
	_box(root, Vector3(7.2, 3.8, 5.0), Vector3(0, 2.10, -0.5), Color(0.82, 0.80, 0.72))
	_box(root, Vector3(8.0, 0.35, 5.8), Vector3(0, 4.15, -0.5), Color(0.35, 0.42, 0.48))
	for x in [-3.0, -1.5, 0.0, 1.5, 3.0]:
		_cylinder(root, Vector3(x, 1.65, 2.15), 0.16, 3.0, Color(0.92, 0.89, 0.78))
	_box(root, Vector3(7.8, 0.30, 1.0), Vector3(0, 3.35, 2.15), Color(0.92, 0.89, 0.78))
	_box(root, Vector3(1.4, 2.2, 0.18), Vector3(0, 1.25, 2.08), Color(0.20, 0.30, 0.38))
	for x in [-2.2, 2.2]:
		_box(root, Vector3(1.1, 1.0, 0.10), Vector3(x, 2.25, 2.08), Color(0.30, 0.55, 0.68))
	_cylinder(root, Vector3(0, 4.85, -0.5), 1.25, 1.1, Color(0.72, 0.76, 0.72), 0.35)
	_cylinder(root, Vector3(0, 5.55, -0.5), 0.10, 0.8, Color(0.85, 0.72, 0.30))
	_label(root, "ÉCHANGES", Vector3(0, 3.75, 2.23), 42, Color(0.12, 0.20, 0.28))
	for x in [-4.2, 4.2]:
		_cylinder(root, Vector3(x, 1.25, 2.8), 0.10, 2.5, Color(0.25, 0.30, 0.34))
		_box(root, Vector3(0.55, 0.15, 0.30), Vector3(x, 2.55, 2.8), Color(1.0, 0.86, 0.40))
	return root


static func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.72
	return material


static func _box(root: Node3D, size: Vector3, position: Vector3, color: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = position
	instance.material_override = _material(color)
	root.add_child(instance)


static func _cylinder(root: Node3D, position: Vector3, radius: float, height: float, color: Color, top_radius: float = -1.0) -> void:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius
	mesh.top_radius = radius if top_radius < 0.0 else top_radius
	mesh.height = height
	mesh.radial_segments = 16
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = position
	instance.material_override = _material(color)
	root.add_child(instance)


static func _label(root: Node3D, text: String, position: Vector3, size: int, color: Color) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = size
	label.pixel_size = 0.003
	label.modulate = color
	label.outline_size = 3
	label.position = position
	root.add_child(label)
