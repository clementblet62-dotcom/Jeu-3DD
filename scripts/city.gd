extends Node3D

const GRID := 6
const TILE := 2.0

var occupied: Dictionary = {}
var cells_root: Node3D


func _ready() -> void:
	cells_root = Node3D.new()
	add_child(cells_root)
	_build_ground()


func _build_ground() -> void:
	for x in GRID:
		for z in GRID:
			var tile := MeshInstance3D.new()
			var mesh := BoxMesh.new()
			mesh.size = Vector3(TILE, 0.2, TILE)
			tile.mesh = mesh
			var color := Color(0.45, 0.7, 0.4) if (x + z) % 2 == 0 else Color(0.4, 0.65, 0.35)
			tile.material_override = _material(color)
			tile.position = cell_to_world(Vector2i(x, z)) + Vector3(0, -0.1, 0)
			cells_root.add_child(tile)


func cell_to_world(cell: Vector2i) -> Vector3:
	return Vector3(
		(cell.x - (GRID - 1) / 2.0) * TILE,
		0,
		(cell.y - (GRID - 1) / 2.0) * TILE
	)


func world_to_cell(point: Vector3) -> Vector2i:
	var half := GRID * TILE / 2.0
	return Vector2i(floori((point.x + half) / TILE), floori((point.z + half) / TILE))


func is_inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < GRID and cell.y >= 0 and cell.y < GRID


func is_free(cell: Vector2i) -> bool:
	return not occupied.has(cell)


func build(cell: Vector2i, kind: String) -> void:
	var node := _make_building(kind)
	node.position = cell_to_world(cell)
	cells_root.add_child(node)
	occupied[cell] = node


func _make_building(kind: String) -> Node3D:
	var root := Node3D.new()
	match kind:
		"route":
			root.add_child(_box(Vector3(TILE, 0.1, TILE), Vector3(0, 0.05, 0), Color(0.25, 0.25, 0.28)))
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
		"commerce":
			root.add_child(_box(Vector3(1.4, 1.4, 1.4), Vector3(0, 0.7, 0), Color(0.3, 0.5, 0.9)))
		"parc":
			root.add_child(_box(Vector3(TILE, 0.1, TILE), Vector3(0, 0.05, 0), Color(0.2, 0.6, 0.25)))
			var foliage := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			sphere.radius = 0.6
			sphere.height = 1.2
			foliage.mesh = sphere
			foliage.position = Vector3(0, 1.0, 0)
			root.add_child(_with_material(foliage, Color(0.15, 0.5, 0.2)))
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
