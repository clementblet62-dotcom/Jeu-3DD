extends Node3D

const GRID := 1000
const TERRAIN_CHUNK := 100
const CELL := 1.0
const SEA_LEVEL := 0.2
const TREE_TARGET := 12
const ROCK_TARGET := 40
const MOUNTAIN_ZONES := [
	{"x": -0.68, "z": -0.42, "radius": 0.20, "height": 12.0},
	{"x": 0.66, "z": 0.38, "radius": 0.24, "height": 18.0},
	{"x": -0.48, "z": 0.67, "radius": 0.16, "height": 9.0}
]

var heights: PackedFloat32Array = PackedFloat32Array()
var river_mask: PackedByteArray = PackedByteArray()
var manual_river_originals: Dictionary = {}
var terrain: MeshInstance3D
var terrain_chunks: Array = []
var trees: Array = []
var rocks: Array = []
var trunk_mm: MultiMesh
var foliage_mm: MultiMesh
var rock_mm: MultiMesh
var rng := RandomNumberGenerator.new()
var noise := FastNoiseLite.new()
var detail := FastNoiseLite.new()


func _ready() -> void:
	rng.seed = 12345
	noise.seed = 7
	noise.frequency = 0.035
	detail.seed = 21
	detail.frequency = 0.12
	_generate_heights()
	_build_terrain()
	_build_water()
	_place_nature()
	_build_nature_meshes()


func _idx(i: int, j: int) -> int:
	return j * (GRID + 1) + i


func _generate_heights() -> void:
	var count := (GRID + 1) * (GRID + 1)
	heights.resize(count)
	river_mask.resize(count)
	river_mask.fill(0)
	for j in GRID + 1:
		for i in GRID + 1:
			heights[_idx(i, j)] = _height_at(i, j)
	_carve_natural_rivers()


func _height_at(i: int, j: int) -> float:
	var x := i - GRID / 2.0
	var z := j - GRID / 2.0
	var dist := Vector2(x, z).length() / (GRID / 2.0)
	var coast := noise.get_noise_2d(x, z) * 0.08 + detail.get_noise_2d(x, z) * 0.02
	var d := dist + coast
	var land := clampf((1.0 - d) / 0.18, 0.0, 1.0)
	var raw_height := land * 1.8 - 0.3
	var height := 1.5 if raw_height >= 1.0 else raw_height
	var nx := x / (GRID / 2.0)
	var nz := z / (GRID / 2.0)
	for zone in MOUNTAIN_ZONES:
		var distance := Vector2(nx - float(zone["x"]), nz - float(zone["z"])).length() / float(zone["radius"])
		if distance < 1.0:
			var relief := pow(1.0 - distance, 1.35) * float(zone["height"])
			relief += detail.get_noise_2d(x, z) * 0.35 * clampf(relief / 5.0, 0.0, 1.0)
			height = maxf(height, relief)
	return height


func _carve_natural_rivers() -> void:
	for j in GRID + 1:
		for i in GRID + 1:
			var x := i - GRID / 2.0
			var z := j - GRID / 2.0
			var nx := x / (GRID / 2.0)
			var nz := z / (GRID / 2.0)
			var river_x := -0.28 + 0.08 * sin(nz * 7.0)
			var river_z := 0.30 + 0.06 * sin(nx * 8.0)
			var diagonal_z := -0.58 + 0.18 * nx
			var distance := minf(absf(nx - river_x), absf(nz - river_z)) * (GRID / 2.0)
			distance = minf(distance, absf(nz - diagonal_z) * (GRID / 2.0))
			var index := _idx(i, j)
			if distance < 4.0:
				heights[index] = SEA_LEVEL - 0.35
				river_mask[index] = 1
			elif distance < 7.0:
				heights[index] = minf(heights[index], 0.65)
				river_mask[index] = 2


func _normal_at(i: int, j: int) -> Vector3:
	var hl := heights[_idx(maxi(i - 1, 0), j)]
	var hr := heights[_idx(mini(i + 1, GRID), j)]
	var hu := heights[_idx(i, maxi(j - 1, 0))]
	var hd := heights[_idx(i, mini(j + 1, GRID))]
	return Vector3(hl - hr, 2.0 * CELL, hu - hd).normalized()


func _color_for(h: float, variation: float) -> Color:
	var c: Color
	if h < SEA_LEVEL:
		c = Color(0.82, 0.76, 0.58)
	elif h < 1.0:
		c = Color(0.9, 0.84, 0.62)
	elif h > 4.0:
		c = Color(0.42, 0.45, 0.48).lerp(Color(0.58, 0.54, 0.48), clampf((h - 4.0) / 14.0, 0.0, 1.0))
	else:
		var t := clampf((h - 1.0) / 6.0, 0.0, 1.0)
		c = Color(0.28, 0.62, 0.32).lerp(Color(0.42, 0.55, 0.35), t)
	var f := clampf(1.0 + variation * 0.08, 0.8, 1.2)
	return Color(c.r * f, c.g * f, c.b * f)


func _build_terrain() -> void:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1.0
	for chunk_j in range(0, GRID, TERRAIN_CHUNK):
		for chunk_i in range(0, GRID, TERRAIN_CHUNK):
			var chunk := MeshInstance3D.new()
			chunk.mesh = _build_terrain_chunk(chunk_i, chunk_j)
			chunk.material_override = mat
			chunk.set_meta("chunk_i", chunk_i)
			chunk.set_meta("chunk_j", chunk_j)
			add_child(chunk)
			terrain_chunks.append(chunk)
			if terrain == null:
				terrain = chunk


func _build_terrain_chunk(start_i: int, start_j: int) -> ArrayMesh:
	var end_i := mini(start_i + TERRAIN_CHUNK, GRID)
	var end_j := mini(start_j + TERRAIN_CHUNK, GRID)
	var row_width := end_i - start_i + 1
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var indices := PackedInt32Array()
	for j in range(start_j, end_j + 1):
		for i in range(start_i, end_i + 1):
			var h := heights[_idx(i, j)]
			verts.append(Vector3(i - GRID / 2.0, h, j - GRID / 2.0))
			norms.append(_normal_at(i, j))
			cols.append(_color_for(h, noise.get_noise_2d(i * CELL, j * CELL)))
	for j in range(start_j, end_j):
		for i in range(start_i, end_i):
			var v00 := (j - start_j) * row_width + (i - start_i)
			var v10 := v00 + 1
			var v01 := v00 + row_width
			var v11 := v01 + 1
			indices.append(v00)
			indices.append(v01)
			indices.append(v10)
			indices.append(v10)
			indices.append(v01)
			indices.append(v11)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _river_vertex(x: float, z: float) -> Vector2i:
	return Vector2i(
		clampi(roundi(x + GRID / 2.0), 0, GRID),
		clampi(roundi(z + GRID / 2.0), 0, GRID)
	)


func _rebuild_terrain_vertices(vertices: Array) -> void:
	var chunk_keys := {}
	for vertex in vertices:
		var starts_i: Array[int] = [floori(float(vertex.x) / TERRAIN_CHUNK) * TERRAIN_CHUNK]
		var starts_j: Array[int] = [floori(float(vertex.y) / TERRAIN_CHUNK) * TERRAIN_CHUNK]
		if vertex.x % TERRAIN_CHUNK == 0:
			starts_i.append(starts_i[0] - TERRAIN_CHUNK)
		if vertex.y % TERRAIN_CHUNK == 0:
			starts_j.append(starts_j[0] - TERRAIN_CHUNK)
		for chunk_i in starts_i:
			for chunk_j in starts_j:
				chunk_keys["%d:%d" % [chunk_i, chunk_j]] = true
	for chunk in terrain_chunks:
		var chunk_i := int(chunk.get_meta("chunk_i", -1))
		var chunk_j := int(chunk.get_meta("chunk_j", -1))
		if chunk_keys.has("%d:%d" % [chunk_i, chunk_j]):
			chunk.mesh = _build_terrain_chunk(chunk_i, chunk_j)


func _rebuild_terrain_around(vertex: Vector2i) -> void:
	_rebuild_terrain_vertices([vertex])


func rebuild_terrain_at_points(points: Array) -> void:
	var vertices: Array = []
	for point in points:
		vertices.append(_river_vertex(point.x, point.z))
	_rebuild_terrain_vertices(vertices)


func set_manual_river(x: float, z: float, active: bool, rebuild: bool = true) -> void:
	var vertex := _river_vertex(x, z)
	var index := _idx(vertex.x, vertex.y)
	if active:
		if not manual_river_originals.has(vertex):
			manual_river_originals[vertex] = {"height": heights[index], "mask": river_mask[index]}
		heights[index] = SEA_LEVEL - 0.35
		river_mask[index] = 1
	else:
		if not manual_river_originals.has(vertex):
			return
		var original: Dictionary = manual_river_originals[vertex]
		heights[index] = float(original["height"])
		river_mask[index] = int(original["mask"])
		manual_river_originals.erase(vertex)
	if rebuild:
		_rebuild_terrain_around(vertex)


func clear_manual_rivers() -> void:
	var vertices := manual_river_originals.keys()
	for vertex in vertices:
		set_manual_river(float(vertex.x) - GRID / 2.0, float(vertex.y) - GRID / 2.0, false, false)
	_rebuild_terrain_vertices(vertices)


func _build_water() -> void:
	var water := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(GRID * 2.0, GRID * 2.0)
	water.mesh = plane
	water.position = Vector3(0, SEA_LEVEL, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.1, 0.45, 0.75, 0.85)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 0.1
	mat.metallic = 0.3
	water.material_override = mat
	add_child(water)


func _place_nature() -> void:
	var attempts := 0
	while trees.size() < TREE_TARGET and attempts < 20000:
		attempts += 1
		var i := rng.randi_range(2, GRID - 2)
		var j := rng.randi_range(2, GRID - 2)
		var h := heights[_idx(i, j)]
		if h < 1.4 or h > 1.6:
			continue
		trees.append({
			"pos": Vector3(i - GRID / 2.0, h, j - GRID / 2.0),
			"alive": true,
			"scale": rng.randf_range(0.8, 1.4)
		})
	attempts = 0
	while rocks.size() < ROCK_TARGET and attempts < 20000:
		attempts += 1
		var i := rng.randi_range(2, GRID - 2)
		var j := rng.randi_range(2, GRID - 2)
		var h := heights[_idx(i, j)]
		if h < 0.8 or h > 8.0:
			continue
		rocks.append({
			"pos": Vector3(i - GRID / 2.0, h, j - GRID / 2.0),
			"alive": true,
			"scale": rng.randf_range(0.6, 1.3),
			"rot": rng.randf_range(0.0, TAU)
		})


func _make_multimesh(mesh: Mesh, count: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = count
	return mm


func _add_multimesh_node(mm: MultiMesh) -> void:
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	add_child(mmi)


func _hide_instance(mm: MultiMesh, k: int, pos: Vector3) -> void:
	mm.set_instance_transform(k, Transform3D(Basis(), pos + Vector3(0, -1000, 0)))


func _build_nature_meshes() -> void:
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.18
	trunk_mesh.bottom_radius = 0.25
	trunk_mesh.height = 2.0
	var trunk_mat := StandardMaterial3D.new()
	trunk_mat.albedo_color = Color(0.45, 0.3, 0.15)
	trunk_mesh.material = trunk_mat

	var foliage_mesh := CylinderMesh.new()
	foliage_mesh.top_radius = 0.0
	foliage_mesh.bottom_radius = 1.1
	foliage_mesh.height = 2.4
	foliage_mesh.radial_segments = 8
	var foliage_mat := StandardMaterial3D.new()
	foliage_mat.albedo_color = Color(0.2, 0.55, 0.2)
	foliage_mesh.material = foliage_mat

	trunk_mm = _make_multimesh(trunk_mesh, trees.size())
	foliage_mm = _make_multimesh(foliage_mesh, trees.size())
	for k in trees.size():
		var t: Dictionary = trees[k]
		var s: float = t["scale"]
		var pos: Vector3 = t["pos"]
		trunk_mm.set_instance_transform(k, Transform3D(Basis().scaled(Vector3(s, s, s)), pos + Vector3(0, 1.0 * s, 0)))
		foliage_mm.set_instance_transform(k, Transform3D(Basis().scaled(Vector3(s, s, s)), pos + Vector3(0, 2.6 * s, 0)))
	_add_multimesh_node(trunk_mm)
	_add_multimesh_node(foliage_mm)

	if not rocks.is_empty():
		var rock_mesh := CylinderMesh.new()
		rock_mesh.top_radius = 0.65
		rock_mesh.bottom_radius = 1.0
		rock_mesh.height = 1.4
		rock_mesh.radial_segments = 5
		var rock_mat := StandardMaterial3D.new()
		rock_mat.albedo_color = Color(0.5, 0.5, 0.52)
		rock_mesh.material = rock_mat
		rock_mm = _make_multimesh(rock_mesh, rocks.size())
		for k in rocks.size():
			var r: Dictionary = rocks[k]
			var s: float = r["scale"]
			var basis := Basis().rotated(Vector3.UP, r["rot"]).scaled(Vector3(s, s * 0.8, s))
			rock_mm.set_instance_transform(k, Transform3D(basis, r["pos"] + Vector3(0, 0.4 * s, 0)))
		_add_multimesh_node(rock_mm)


func alive_trees() -> int:
	var n := 0
	for t in trees:
		if t["alive"]:
			n += 1
	return n


func alive_rocks() -> int:
	var n := 0
	for r in rocks:
		if r["alive"]:
			n += 1
	return n


func _screen_distance(cam: Camera3D, world_pos: Vector3, screen_pos: Vector2) -> float:
	if cam.is_position_behind(world_pos):
		return -1.0
	return cam.unproject_position(world_pos).distance_to(screen_pos)


func try_remove_at_screen(screen_pos: Vector2, cam: Camera3D) -> String:
	var best_dist := 60.0
	var result := ""
	var best_list := -1
	var best_index := -1
	for k in trees.size():
		var t: Dictionary = trees[k]
		if not t["alive"]:
			continue
		var d := _screen_distance(cam, t["pos"] + Vector3(0, 2, 0), screen_pos)
		if d >= 0 and d < best_dist:
			best_dist = d
			result = "arbre"
			best_list = 0
			best_index = k
	for k in rocks.size():
		var r: Dictionary = rocks[k]
		if not r["alive"]:
			continue
		var d := _screen_distance(cam, r["pos"] + Vector3(0, 0.5, 0), screen_pos)
		if d >= 0 and d < best_dist:
			best_dist = d
			result = "roche"
			best_list = 1
			best_index = k
	if result == "":
		return ""
	if best_list == 0:
		trees[best_index]["alive"] = false
		_hide_instance(trunk_mm, best_index, trees[best_index]["pos"])
		_hide_instance(foliage_mm, best_index, trees[best_index]["pos"])
	else:
		rocks[best_index]["alive"] = false
		_hide_instance(rock_mm, best_index, rocks[best_index]["pos"])
	return result


func is_river_at(x: float, z: float) -> bool:
	if river_mask.is_empty():
		return false
	var i := clampi(roundi(x + GRID / 2.0), 0, GRID)
	var j := clampi(roundi(z + GRID / 2.0), 0, GRID)
	return river_mask[_idx(i, j)] == 1


func is_river_bank_at(x: float, z: float) -> bool:
	if river_mask.is_empty():
		return false
	var vertex := _river_vertex(x, z)
	return river_mask[_idx(vertex.x, vertex.y)] == 2


func is_sea_at(x: float, z: float) -> bool:
	return terrain_height_at(x, z) < 0.8 and not is_river_at(x, z) and not is_river_bank_at(x, z)


func is_mountain_at(x: float, z: float) -> bool:
	return terrain_height_at(x, z) > 1.6


func is_constructible_at(x: float, z: float) -> bool:
	var height := terrain_height_at(x, z)
	return absf(height - 1.5) <= 0.001 and not is_river_at(x, z) and not is_river_bank_at(x, z)


func terrain_height_at(x: float, z: float) -> float:
	var fi := clampf(x + GRID / 2.0, 0.0, GRID)
	var fj := clampf(z + GRID / 2.0, 0.0, GRID)
	var i0 := mini(floori(fi), GRID - 1)
	var j0 := mini(floori(fj), GRID - 1)
	var tx := fi - i0
	var tz := fj - j0
	var h00 := heights[_idx(i0, j0)]
	var h10 := heights[_idx(i0 + 1, j0)]
	var h01 := heights[_idx(i0, j0 + 1)]
	var h11 := heights[_idx(i0 + 1, j0 + 1)]
	var h0 := lerpf(h00, h10, tx)
	var h1 := lerpf(h01, h11, tx)
	return lerpf(h0, h1, tz)


func screen_to_terrain(screen_pos: Vector2, cam: Camera3D) -> Variant:
	var from := cam.project_ray_origin(screen_pos)
	var dir := cam.project_ray_normal(screen_pos)
	var prev := from
	var t := 1.0
	while t < maxf(600.0, GRID * 3.0):
		var p := from + dir * t
		if p.y < terrain_height_at(p.x, p.z):
			var lo := prev
			var hi := p
			for _refine in 12:
				var mid := (lo + hi) * 0.5
				if mid.y < terrain_height_at(mid.x, mid.z):
					hi = mid
				else:
					lo = mid
			var hit: Vector3 = (lo + hi) * 0.5
			if absf(hit.x) > GRID / 2.0 or absf(hit.z) > GRID / 2.0:
				return null
			hit.y = terrain_height_at(hit.x, hit.z)
			return hit
		prev = p
		t += 1.0
	return null


func nature_near(point: Vector3, radius: float) -> bool:
	for t in trees:
		if t["alive"] and t["pos"].distance_to(point) < radius:
			return true
	for r in rocks:
		if r["alive"] and r["pos"].distance_to(point) < radius:
			return true
	return false


func get_nature_state() -> Dictionary:
	var tree_states: Array = []
	for t in trees:
		tree_states.append(t["alive"])
	var rock_states: Array = []
	for r in rocks:
		rock_states.append(r["alive"])
	return {"trees": tree_states, "rocks": rock_states}


func apply_nature_state(state: Dictionary) -> void:
	var tree_states: Array = state.get("trees", [])
	for k in trees.size():
		if k < tree_states.size() and not bool(tree_states[k]):
			trees[k]["alive"] = false
			_hide_instance(trunk_mm, k, trees[k]["pos"])
			_hide_instance(foliage_mm, k, trees[k]["pos"])
	var rock_states: Array = state.get("rocks", [])
	for k in rocks.size():
		if k < rock_states.size() and not bool(rock_states[k]):
			rocks[k]["alive"] = false
			_hide_instance(rock_mm, k, rocks[k]["pos"])
