extends RefCounted

const BUILD_CELL := 2.0
const STONE_BLOCK_W := 0.30
const STONE_BLOCK_H := 0.16
const STONE_GAP := 0.018
const STONE_THICKNESS := 0.015

static var _material_cache: Dictionary = {}
static var _mesh_cache: Dictionary = {}
static var _pick_aabb_cache: Dictionary = {}


func make_building(kind: String, def: Dictionary, building_level: int = 1, dims: Dictionary = {}) -> Node3D:
	building_level = 1
	var cat: String = def["cat"]
	var pick_key := "%s:%d:%s" % [kind, building_level, str(dims)]
	if kind == "petite_maison_classique":
		return _batch_static_model(make_petite_maison_classique(building_level), kind, pick_key)
	if cat == "habitation":
		return _batch_static_model(make_housing(def, building_level, dims), kind, pick_key)
	if cat == "commodites":
		return _batch_static_model(make_commodite(def), kind, pick_key)
	if kind == "route":
		return _batch_static_model(make_route(), kind, pick_key)
	if kind == "chemin":
		return _batch_static_model(make_route_shape("straight", "chemin"), kind, pick_key)
	if kind == "trottoir":
		return _batch_static_model(make_trottoir(), kind, pick_key)
	if kind == "trottoir_2":
		return _batch_static_model(make_trottoir_2(), kind, pick_key)
	if kind == "parc":
		return _batch_static_model(make_park_service(), kind, pick_key)
	if cat == "proximite":
		return _batch_static_model(make_shop(kind), kind, pick_key)
	if kind == "mairie":
		return _batch_static_model(make_mairie(building_level), kind, pick_key)
	return _batch_static_model(make_structure(kind, def), kind, pick_key)


func _add_window(root: Node3D, center: Vector3, outer_size: Vector2, axis: String, direction: float, frame_color: Color, glass_color: Color, frame_depth: float = 0.10, border: float = 0.05) -> void:
	var inner_size := outer_size - Vector2(border * 2.0, border * 2.0)
	var glass_depth := 0.04
	var recess := 0.025
	var glass_center := center
	if axis == "z":
		for side: float in [-1.0, 1.0]:
			root.add_child(_box(Vector3(border, outer_size.y, frame_depth), center + Vector3(side * (outer_size.x - border) / 2.0, 0, 0), frame_color))
			root.add_child(_box(Vector3(inner_size.x, border, frame_depth), center + Vector3(0, side * (outer_size.y - border) / 2.0, 0), frame_color))
		glass_center.z -= direction * recess
		root.add_child(_box(Vector3(inner_size.x, inner_size.y, glass_depth), glass_center, glass_color))
		root.add_child(_box(Vector3(0.025, inner_size.y, 0.045), center - Vector3(0, 0, direction * 0.01), frame_color))
		root.add_child(_box(Vector3(inner_size.x, 0.025, 0.045), center - Vector3(0, 0, direction * 0.01), frame_color))
	else:
		for side: float in [-1.0, 1.0]:
			root.add_child(_box(Vector3(frame_depth, outer_size.y, border), center + Vector3(0, 0, side * (outer_size.x - border) / 2.0), frame_color))
			root.add_child(_box(Vector3(frame_depth, border, inner_size.x), center + Vector3(0, side * (outer_size.y - border) / 2.0, 0), frame_color))
		glass_center.x -= direction * recess
		root.add_child(_box(Vector3(glass_depth, inner_size.y, inner_size.x), glass_center, glass_color))
		root.add_child(_box(Vector3(0.045, inner_size.y, 0.025), center - Vector3(direction * 0.01, 0, 0), frame_color))
		root.add_child(_box(Vector3(0.045, 0.025, inner_size.x), center - Vector3(direction * 0.01, 0, 0), frame_color))


func _add_house_window(root: Node3D, center: Vector3, axis: String, direction: float, frame_color: Color, glass_color: Color) -> void:
	_add_window(root, center, Vector2(0.42, 0.5), axis, direction, frame_color, glass_color, 0.14, 0.05)


func make_petite_maison_classique(building_level: int = 1) -> Node3D:
	building_level = 1
	var root := Node3D.new()
	# Palette cartoon moderne : couleurs douces et pastels
	var grass := Color(0.32, 0.58, 0.28)
	var hedge := Color(0.28, 0.55, 0.25)
	var wall := Color(0.93, 0.88, 0.78)
	var wall_shadow := Color(0.88, 0.85, 0.78)
	var roof := Color(0.72, 0.38, 0.32)
	var roof_dark := Color(0.62, 0.30, 0.25)
	var door := Color(0.55, 0.35, 0.22)
	var door_handle := Color(0.95, 0.78, 0.35)
	var window := Color(0.55, 0.75, 0.85)
	var window_frame := Color(0.1, 0.1, 0.1)
	var path := Color(0.82, 0.78, 0.70)
	var chimney := Color(0.55, 0.40, 0.35)
	var wood := Color(0.65, 0.45, 0.30)
	var ridge_beige := Color(0.92, 0.88, 0.80)

	var lvl := clampi(building_level, 1, 10)
	var growth := float(lvl - 1) / 9.0
	var body_w := 1.8 + growth * 0.6
	var body_d := 1.8 + growth * 0.7
	var body_h := 1.2 + growth * 1.0

	# Herbe verte douce au centre
	root.add_child(_box(Vector3(2.7, 0.12, 3.7), Vector3(0, 0.06, 0), grass))

	# Haies droites et continues sur 3 cotes (barres plutôt que spheres)
	var hedge_h := 0.45
	var hedge_w := 0.18
	var hedge_dark := Color(0.22, 0.45, 0.20)
	# Cote gauche (barre droite)
	root.add_child(_box(Vector3(hedge_w, hedge_h, 3.8), Vector3(-1.35, hedge_h / 2.0 + 0.08, 0), hedge))
	# Cote droit (barre droite)
	root.add_child(_box(Vector3(hedge_w, hedge_h, 3.8), Vector3(1.35, hedge_h / 2.0 + 0.08, 0), hedge))
	# Cote arriere (barre droite)
	root.add_child(_box(Vector3(2.7, hedge_h, hedge_w), Vector3(0, hedge_h / 2.0 + 0.08, -1.85), hedge))
	# Details de feuillage : petites boites plus claires sur les haies
	var z := -1.6
	while z <= 1.6:
		root.add_child(_box(Vector3(hedge_w * 0.6, 0.08, 0.12), Vector3(-1.35, hedge_h + 0.12, z), hedge_dark))
		root.add_child(_box(Vector3(hedge_w * 0.6, 0.08, 0.12), Vector3(1.35, hedge_h + 0.12, z), hedge_dark))
		z += 0.4
	var x := -1.0
	while x <= 1.0:
		root.add_child(_box(Vector3(0.12, 0.08, hedge_w * 0.6), Vector3(x, hedge_h + 0.12, -1.85), hedge_dark))
		x += 0.4

	# Facade : memes dimensions que le corps de la maison
	var facade_z := 1.4
	var facade_w := body_w + 0.15
	# Hauteur augmentee pour creer une bande blanche au-dessus de la porte
	var facade_h := body_h * 1.1
	# Mur de facade
	root.add_child(_box(Vector3(facade_w, facade_h, 0.12), Vector3(0, facade_h / 2.0 + 0.08, facade_z), wall))
	_add_stone_cladding(root, Vector3(0, facade_h / 2.0 + 0.08, facade_z), Vector3(facade_w, facade_h, 0.12), ["front", "left", "right"])
	# Porte en bois avec haut affiné et angle vers la facade
	var door_w := 0.45
	var door_h := 0.7
	# Corps de la porte
	root.add_child(_box(Vector3(door_w, door_h * 0.85, 0.14), Vector3(0, door_h * 0.425 + 0.08, facade_z + 0.02), door))
	# Haut de porte affiné (plus etroit) avec angle
	var door_top_w := door_w * 0.7
	root.add_child(_box(Vector3(door_top_w, door_h * 0.15, 0.14), Vector3(0, door_h * 0.85 + door_h * 0.075 + 0.08, facade_z + 0.02), door))
	# Petits angles de chaque cote du haut de porte
	root.add_child(_box(Vector3(0.08, 0.1, 0.14), Vector3(-door_top_w / 2.0 - 0.04, door_h * 0.85 + 0.05 + 0.08, facade_z + 0.02), door))
	root.add_child(_box(Vector3(0.08, 0.1, 0.14), Vector3(door_top_w / 2.0 + 0.04, door_h * 0.85 + 0.05 + 0.08, facade_z + 0.02), door))
	root.add_child(_sphere(Vector3(door_w * 0.3, door_h * 0.5 + 0.08, facade_z + 0.1), 0.04, Vector3.ONE, door_handle))
	# Fenêtres légèrement plus hautes avec cadres blancs
	var win_y := 0.6 + 0.08
	var win_x := facade_w * 0.32
	for side: float in [-1.0, 1.0]:
		var wx: float = side * win_x
		_add_house_window(root, Vector3(wx, win_y, facade_z + 0.01), "z", 1.0, window_frame, window)

	# Auvent au-dessus de la porte
	root.add_child(_box(Vector3(door_w + 0.3, 0.08, 0.3), Vector3(0, door_h + 0.2, facade_z + 0.1), roof_dark))

	# Chemin depuis la porte jusqu'au bord de la zone
	var path_len := 2.0 - facade_z
	root.add_child(_box(Vector3(0.5, 0.04, path_len), Vector3(0, 0.12, facade_z + path_len / 2.0), path))

	# Boite aux lettres : pied noir fin, boite blanche,.poignee rouge
	var mailbox_x := 0.45
	var mailbox_z := facade_z + path_len * 0.6
	var pole_black := Color(0.15, 0.15, 0.15)
	var handle_red := Color(0.85, 0.2, 0.2)
	# Pied noir fin
	root.add_child(_box(Vector3(0.04, 0.35, 0.04), Vector3(mailbox_x, 0.18, mailbox_z), pole_black))
	# Boite blanche
	root.add_child(_box(Vector3(0.15, 0.18, 0.22), Vector3(mailbox_x, 0.42, mailbox_z), window_frame))
	# Toit de la boite
	root.add_child(_box(Vector3(0.17, 0.03, 0.24), Vector3(mailbox_x, 0.52, mailbox_z), Color(0.9, 0.9, 0.9)))
	# Poignee rouge sur le cote
	root.add_child(_box(Vector3(0.03, 0.08, 0.03), Vector3(mailbox_x + 0.09, 0.42, mailbox_z), handle_red))

	# Corps de la maison avec coins adoucis (légèrement plus petit que la facade)
	var body_z := facade_z - 0.08 - body_d / 2.0
	root.add_child(_box(Vector3(body_w, body_h, body_d), Vector3(0, body_h / 2.0 + 0.08, body_z), wall))
	var back_z := body_z - body_d / 2.0 - 0.01
	var back_win_x := -body_w * 0.25
	var back_door_x := body_w * 0.25
	_add_house_window(root, Vector3(back_win_x, win_y, back_z), "z", -1.0, window_frame, window)
	root.add_child(_box(Vector3(door_w, door_h * 0.85, 0.14), Vector3(back_door_x, door_h * 0.425 + 0.08, back_z - 0.02), door))
	root.add_child(_box(Vector3(door_top_w, door_h * 0.15, 0.14), Vector3(back_door_x, door_h * 0.85 + door_h * 0.075 + 0.08, back_z - 0.02), door))
	root.add_child(_box(Vector3(0.08, 0.1, 0.14), Vector3(back_door_x - door_top_w / 2.0 - 0.04, door_h * 0.85 + 0.05 + 0.08, back_z - 0.02), door))
	root.add_child(_box(Vector3(0.08, 0.1, 0.14), Vector3(back_door_x + door_top_w / 2.0 + 0.04, door_h * 0.85 + 0.05 + 0.08, back_z - 0.02), door))
	root.add_child(_sphere(Vector3(back_door_x + door_w * 0.3, door_h * 0.5 + 0.08, back_z - 0.1), 0.04, Vector3.ONE, door_handle))
	# Ombre douce sur le cote du batiment
	root.add_child(_box(Vector3(0.05, body_h * 0.9, body_d * 0.9), Vector3(body_w / 2.0 + 0.01, body_h / 2.0 + 0.08, body_z), wall_shadow))
	_add_stone_cladding(root, Vector3(0, body_h / 2.0 + 0.08, body_z), Vector3(body_w, body_h, body_d), ["back", "left", "right"], 0.035)

	# Toit a deux pans : 5 bandes de tuiles par cote, inclinees depuis la faire
	var roof_y := body_h + 0.08
	var roof_overhang := 0.2
	var roof_w := body_w + roof_overhang * 2.0
	var roof_d := body_d + roof_overhang * 2.0
	var ridge_height := 0.55
	var slope_angle := atan2(ridge_height, roof_w / 2.0)
	var slope_len := sqrt(pow(roof_w / 2.0, 2.0) + pow(ridge_height, 2.0))

	var num_bands := 5
	var band_len := slope_len / float(num_bands)

	for side: float in [-1.0, 1.0]:
		for band in range(num_bands):
			var t_mid := (float(band) + 0.5) / float(num_bands)
			var band_x := side * (roof_w / 2.0) * t_mid
			var band_y := roof_y + ridge_height * (1.0 - t_mid)
			var band_color := roof if band % 2 == 0 else roof_dark
			# Derniere bande (5eme) : depasse legerement du mur
			var band_w := band_len * 0.95
			if band == num_bands - 1:
				band_w = band_len * 1.1
			var b := _box(Vector3(band_w, 0.04, roof_d), Vector3(band_x, band_y + 0.02, body_z), band_color)
			b.rotation.z = -side * slope_angle
			root.add_child(b)
			# Lignes de tuiles sur la bande
			for tl in range(3):
				var tl_t := (float(band) + (float(tl) + 0.5) / 3.0) / float(num_bands)
				var tl_x := side * (roof_w / 2.0) * tl_t
				var tl_y := roof_y + ridge_height * (1.0 - tl_t) + 0.045
				var lc := roof_dark if band % 2 == 0 else roof
				var line := _box(Vector3(band_len / 3.0 * 0.85, 0.02, roof_d * 0.98), Vector3(tl_x, tl_y, body_z), lc)
				line.rotation.z = -side * slope_angle
				root.add_child(line)

	# Faire (ligne de faîtage) : barre au sommet en blanc begé
	root.add_child(_box(Vector3(0.14, 0.1, roof_d + 0.1), Vector3(0, roof_y + ridge_height + 0.05, body_z), ridge_beige))

	# Planche de rive (fascia) sur les cotes pour la finition
	for side: float in [-1.0, 1.0]:
		root.add_child(_box(Vector3(0.06, 0.12, roof_d), Vector3(side * roof_w / 2.0, roof_y + 0.06, body_z), roof_dark))

	# Cheminee posee sur le pan droit du toit
	var chimney_x := body_w * 0.28
	var chimney_z := body_z - body_d * 0.25
	var roof_surface_y := roof_y + ridge_height * (1.0 - chimney_x / (roof_w / 2.0))
	root.add_child(_box(Vector3(0.18, 0.5, 0.18), Vector3(chimney_x, roof_surface_y + 0.2, chimney_z), chimney))
	root.add_child(_box(Vector3(0.22, 0.05, 0.22), Vector3(chimney_x, roof_surface_y + 0.47, chimney_z), Color(0.35, 0.35, 0.35)))

	# Arbustes arrondis pres de la porte avec details de feuillage
	var bush_positions := [
		Vector3(-facade_w * 0.4, 0.25, facade_z + 0.3),
		Vector3(facade_w * 0.4, 0.22, facade_z + 0.3)
	]
	for bp in bush_positions:
		root.add_child(_sphere(bp, 0.2, Vector3.ONE, hedge))
		# Details de feuillage : petites sphères plus claires
		root.add_child(_sphere(bp + Vector3(0.08, 0.12, 0.05), 0.08, Vector3.ONE, hedge_dark))
		root.add_child(_sphere(bp + Vector3(-0.06, 0.1, -0.08), 0.07, Vector3.ONE, hedge_dark))
		root.add_child(_sphere(bp + Vector3(0.02, 0.15, -0.05), 0.06, Vector3.ONE, hedge_dark))

	# Etage supplementaire a partir du niveau 3
	if lvl >= 3:
		var extra_h := 0.45
		var extra_w := body_w * 0.85
		var extra_d := body_d * 0.85
		var extra_y := body_h + 0.15 + extra_h / 2.0
		root.add_child(_box(Vector3(extra_w, extra_h, extra_d), Vector3(0, extra_y, body_z), wall))
		_add_stone_cladding(root, Vector3(0, extra_y, body_z), Vector3(extra_w, extra_h, extra_d), ["front", "back", "left", "right"])
		# Fenetres a l'etage avec cadres
		for side: float in [-1.0, 1.0]:
			var wx2: float = side * extra_w * 0.25
			_add_window(root, Vector3(wx2, extra_y, body_z + extra_d / 2.0 + 0.01), Vector2(0.35, 0.35), "z", 1.0, window_frame, window, 0.14, 0.045)
		# Toit de l'etage : tuiles directement sur les murs, sans bande
		var extra_roof_y := body_h + 0.15 + extra_h + 0.02
		for r in range(2):
			for c in range(4):
				var tx2 := -extra_w / 2.0 + (float(c) + 0.5) * extra_w / 4.0
				var tz2 := body_z - extra_d / 2.0 + (float(r) + 0.5) * extra_d / 2.0
				var tc := roof if (r + c) % 2 == 0 else roof_dark
				root.add_child(_box(Vector3(extra_w / 4.0 * 0.95, 0.04, extra_d / 2.0 * 0.95), Vector3(tx2, extra_roof_y + 0.04, tz2), tc))

	# Troisieme etage a partir du niveau 7
	if lvl >= 7:
		var extra_h2 := 0.35
		var extra_w2 := body_w * 0.6
		var extra_d2 := body_d * 0.6
		var base_y := body_h + 0.15 + 0.45
		root.add_child(_box(Vector3(extra_w2, extra_h2, extra_d2), Vector3(0, base_y + extra_h2 / 2.0, body_z), wall))
		_add_stone_cladding(root, Vector3(0, base_y + extra_h2 / 2.0, body_z), Vector3(extra_w2, extra_h2, extra_d2), ["front", "back", "left", "right"])
		var roof2_y := base_y + extra_h2 + 0.02
		root.add_child(_box(Vector3(extra_w2 + 0.15, 0.08, extra_d2 + 0.15), Vector3(0, roof2_y, body_z), roof))

	return root


func _box(size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var key := "box:%s" % str(size)
	if not _mesh_cache.has(key):
		var mesh := BoxMesh.new()
		mesh.size = size
		_mesh_cache[key] = mesh
	mi.mesh = _mesh_cache[key]
	mi.position = pos
	mi.material_override = _material(color)
	return mi


func _cylinder(pos: Vector3, radius: float, height: float, color: Color, rot_deg: Vector3 = Vector3.ZERO, top_radius: float = -1.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var key := "cylinder:%f:%f:%f" % [radius, height, top_radius]
	if not _mesh_cache.has(key):
		var mesh := CylinderMesh.new()
		mesh.bottom_radius = radius
		if top_radius < 0.0:
			mesh.top_radius = radius
		else:
			mesh.top_radius = top_radius
		mesh.height = height
		mesh.radial_segments = 10
		_mesh_cache[key] = mesh
	mi.mesh = _mesh_cache[key]
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.material_override = _material(color)
	return mi


func _sphere(pos: Vector3, radius: float, scale: Vector3, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var key := "sphere:%f" % radius
	if not _mesh_cache.has(key):
		var mesh := SphereMesh.new()
		mesh.radius = radius
		mesh.height = radius * 2.0
		mesh.radial_segments = 10
		mesh.rings = 5
		_mesh_cache[key] = mesh
	mi.mesh = _mesh_cache[key]
	mi.position = pos
	mi.scale = scale
	mi.material_override = _material(color)
	return mi


func _add_stone_cladding(root: Node3D, center: Vector3, size: Vector3, faces: Array, right_offset: float = 0.0) -> void:
	var colors := [
		Color(0.78, 0.72, 0.60),
		Color(0.84, 0.78, 0.66),
		Color(0.72, 0.66, 0.54),
		Color(0.88, 0.82, 0.70)
	]
	for face_index in range(faces.size()):
		var face: String = faces[face_index]
		var horizontal_size := size.z
		if face == "front" or face == "back":
			horizontal_size = size.x
		var rows := maxi(1, floori(size.y / STONE_BLOCK_H))
		var cols := maxi(1, floori(horizontal_size / STONE_BLOCK_W))
		var grid_height := rows * STONE_BLOCK_H
		var grid_width := cols * STONE_BLOCK_W
		for row in range(rows):
			var offset := STONE_BLOCK_W * 0.5 if row % 2 == 1 else 0.0
			for col in range(cols + 1):
				var horizontal := -grid_width / 2.0 + STONE_BLOCK_W / 2.0 + col * STONE_BLOCK_W + offset
				if horizontal - STONE_BLOCK_W / 2.0 < -horizontal_size / 2.0 - 0.001:
					continue
				if horizontal + STONE_BLOCK_W / 2.0 > horizontal_size / 2.0 + 0.001:
					continue
				var y := center.y - grid_height / 2.0 + STONE_BLOCK_H / 2.0 + row * STONE_BLOCK_H
				var color: Color = colors[(row + col + face_index) % colors.size()]
				var block_size := Vector3(STONE_BLOCK_W - STONE_GAP, STONE_BLOCK_H - STONE_GAP, STONE_THICKNESS)
				var block_position := Vector3(center.x + horizontal, y, center.z + size.z / 2.0 + STONE_THICKNESS / 2.0)
				match face:
					"back":
						block_position = Vector3(center.x + horizontal, y, center.z - size.z / 2.0 - STONE_THICKNESS / 2.0)
					"left":
						block_size = Vector3(STONE_THICKNESS, STONE_BLOCK_H - STONE_GAP, STONE_BLOCK_W - STONE_GAP)
						block_position = Vector3(center.x - size.x / 2.0 - STONE_THICKNESS / 2.0, y, center.z + horizontal)
					"right":
						block_size = Vector3(STONE_THICKNESS, STONE_BLOCK_H - STONE_GAP, STONE_BLOCK_W - STONE_GAP)
						block_position = Vector3(center.x + size.x / 2.0 + STONE_THICKNESS / 2.0 + right_offset, y, center.z + horizontal)
				root.add_child(_box(block_size, block_position, color))


func _material(color: Color) -> StandardMaterial3D:
	var key := color.to_html()
	if _material_cache.has(key):
		return _material_cache[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.65
	mat.metallic = 0.05
	mat.metallic_specular = 0.4
	_material_cache[key] = mat
	return mat


func _multi_mesh(transforms: Array, color: Color) -> MultiMeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = transforms.size()
	for i in range(transforms.size()):
		multi.set_instance_transform(i, transforms[i])
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	node.material_override = _material(color)
	return node


func _batch_static_model(model: Node3D, kind: String, pick_key: String = "") -> Node3D:
	if not model.has_meta("pick_aabb"):
		if pick_key != "" and _pick_aabb_cache.has(pick_key):
			model.set_meta("pick_aabb", _pick_aabb_cache[pick_key])
		else:
			var box := _calculate_pick_aabb(model)
			model.set_meta("pick_aabb", box)
			if pick_key != "":
				_pick_aabb_cache[pick_key] = box
	if kind == "route" or kind == "chemin" or kind == "trottoir" or kind == "trottoir_2":
		return model
	_batch_static_meshes(model)
	return model


func _calculate_pick_aabb(model: Node3D) -> AABB:
	var bounds := {
		"min": Vector3(1e20, 1e20, 1e20),
		"max": Vector3(-1e20, -1e20, -1e20)
	}
	for child in model.get_children():
		_collect_pick_aabb(child, Transform3D.IDENTITY, bounds)
	var min_point: Vector3 = bounds["min"]
	var max_point: Vector3 = bounds["max"]
	if min_point.x > max_point.x:
		return AABB(Vector3(-1.0, 0.0, -1.0), Vector3(2.0, 2.0, 2.0))
	min_point -= Vector3(0.12, 0.05, 0.12)
	max_point += Vector3(0.12, 0.12, 0.12)
	return AABB(min_point, max_point - min_point)


func _with_pick_aabb(model: Node3D) -> Node3D:
	model.set_meta("pick_aabb", _calculate_pick_aabb(model))
	return model


func _collect_pick_aabb(node: Node, parent_transform: Transform3D, bounds: Dictionary) -> void:
	if node is Node3D and not node.visible:
		return
	var local_transform := Transform3D.IDENTITY
	if node is Node3D:
		local_transform = node.transform
	var transform := parent_transform * local_transform
	if node is MeshInstance3D and node.mesh != null:
		_include_pick_box(node.mesh.get_aabb(), transform, bounds)
	elif node is MultiMeshInstance3D and node.multimesh != null and node.multimesh.mesh != null:
		var mesh_box: AABB = node.multimesh.mesh.get_aabb()
		for i in range(node.multimesh.instance_count):
			_include_pick_box(mesh_box, transform * node.multimesh.get_instance_transform(i), bounds)
	for child in node.get_children():
		_collect_pick_aabb(child, transform, bounds)


func _include_pick_box(box: AABB, transform: Transform3D, bounds: Dictionary) -> void:
	var box_min: Vector3 = box.position
	var box_max: Vector3 = box.position + box.size
	for x in [box_min.x, box_max.x]:
		for y in [box_min.y, box_max.y]:
			for z in [box_min.z, box_max.z]:
				var point := transform * Vector3(x, y, z)
				var current_min: Vector3 = bounds["min"]
				var current_max: Vector3 = bounds["max"]
				bounds["min"] = Vector3(minf(current_min.x, point.x), minf(current_min.y, point.y), minf(current_min.z, point.z))
				bounds["max"] = Vector3(maxf(current_max.x, point.x), maxf(current_max.y, point.y), maxf(current_max.z, point.z))


func _batch_static_meshes(root: Node3D) -> void:
	var groups: Dictionary = {}
	for child in root.get_children():
		_collect_static_meshes(child, Transform3D.IDENTITY, groups)
	for key in groups:
		var group: Array = groups[key]
		if group.size() < 2:
			continue
		var first: Dictionary = group[0]
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = first["mesh"]
		multi.instance_count = group.size()
		for i in range(group.size()):
			multi.set_instance_transform(i, group[i]["transform"])
		var batch := MultiMeshInstance3D.new()
		batch.multimesh = multi
		batch.material_override = first["material"]
		batch.cast_shadow = first["cast_shadow"]
		batch.visible = first["visible"]
		root.add_child(batch)
		for item in group:
			var node: MeshInstance3D = item["node"]
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.queue_free()


func _collect_static_meshes(node: Node, parent_transform: Transform3D, groups: Dictionary) -> void:
	var local_transform := Transform3D.IDENTITY
	if node is Node3D:
		local_transform = node.transform
	var world_transform := parent_transform * local_transform
	if node is MeshInstance3D and node.get_child_count() == 0:
		var mesh: Mesh = node.mesh
		if mesh != null:
			var material: Material = node.material_override
			var material_id := 0
			if material != null:
				material_id = material.get_instance_id()
			var key := "%d:%d:%d:%d" % [mesh.get_instance_id(), material_id, int(node.cast_shadow), int(node.visible)]
			if not groups.has(key):
				groups[key] = []
			groups[key].append({
				"node": node,
				"transform": world_transform,
				"mesh": mesh,
				"material": material,
				"cast_shadow": node.cast_shadow,
				"visible": node.visible
			})
	for child in node.get_children():
		_collect_static_meshes(child, world_transform, groups)


func _door(pos: Vector3, color: Color) -> Node3D:
	var root := Node3D.new()
	root.add_child(_box(Vector3(0.42, 0.68, 0.07), pos, color))
	root.add_child(_sphere(pos + Vector3(0.13, 0, 0.06), 0.035, Vector3.ONE, Color(0.95, 0.8, 0.25)))
	return root


func _palette(style: String) -> Dictionary:
	match style:
		"moderne":
			return {
				"body": Color(0.34, 0.42, 0.5), "roof": Color(0.16, 0.22, 0.29),
				"glass": Color(0.2, 0.55, 0.75), "frame": Color(0.82, 0.87, 0.9),
				"trim": Color(0.55, 0.65, 0.72), "door": Color(0.12, 0.18, 0.25)
			}
		"luxe":
			return {
				"body": Color(0.82, 0.85, 0.88), "roof": Color(0.62, 0.48, 0.18),
				"glass": Color(0.3, 0.65, 0.82), "frame": Color(0.98, 0.98, 0.95),
				"trim": Color(0.8, 0.67, 0.3), "door": Color(0.25, 0.22, 0.18)
			}
		_:
			return {
				"body": Color(0.7, 0.66, 0.56), "roof": Color(0.5, 0.2, 0.16),
				"glass": Color(0.25, 0.45, 0.62), "frame": Color(0.94, 0.93, 0.88),
				"trim": Color(0.62, 0.58, 0.5), "door": Color(0.3, 0.2, 0.14)
			}


func _fallback_dimensions(hcat: String, building_level: int) -> Dictionary:
	var lvl := clampi(building_level, 1, 10)
	var floors := 1
	var height := 1.2
	var width := 1.2
	var depth := 1.2
	match hcat:
		"grande_maison":
			floors = 2
			height = 1.8
			width = 1.4
			depth = 1.3
		"appart_banlieue":
			floors = 4
			height = 2.6
			width = 1.5
			depth = 1.4
		"grand_appart":
			floors = 5
			height = 3.6
			width = 1.6
			depth = 1.5
		"gratte_ciel":
			floors = roundi(10.0 + float(lvl - 1) * 40.0 / 9.0)
			height = 8.0 + float(floors - 10) * 0.55
			width = 1.3
			depth = 1.3
	return {"floors": floors, "height": height, "floor_height": height / float(floors), "width": width, "depth": depth}


func make_housing(def: Dictionary, building_level: int, dims: Dictionary) -> Node3D:
	building_level = 1
	var root := Node3D.new()
	var hcat: String = def["hcat"]
	var style: String = def["style"]
	var d := dims
	if d.is_empty():
		d = _fallback_dimensions(hcat, building_level)
	root.set_meta("housing_dims", d)
	var palette := _palette(style)
	var width: float = d["width"]
	var depth: float = d["depth"]
	var height: float = d["height"]
	var floors: int = d["floors"]
	var sections: Array = []
	var roof_width := width
	var roof_depth := depth
	if floors >= 20:
		var base_height := height * 0.55
		var middle_height := height * 0.30
		var base_floors := maxi(1, roundi(float(floors) * 0.55))
		var middle_floors := maxi(1, roundi(float(floors) * 0.30))
		var top_floors := maxi(1, floors - base_floors - middle_floors)
		sections.append({"width": width, "depth": depth, "y": 0.0, "height": base_height, "floors": base_floors})
		sections.append({"width": width * 0.85, "depth": depth * 0.88, "y": base_height, "height": middle_height, "floors": middle_floors})
		sections.append({"width": width * 0.68, "depth": depth * 0.74, "y": base_height + middle_height, "height": height - base_height - middle_height, "floors": top_floors})
		roof_width = width * 0.68
		roof_depth = depth * 0.74
	elif floors >= 8:
		var lower_height := height * 0.72
		var lower_floors := maxi(1, roundi(float(floors) * 0.72))
		var upper_floors := maxi(1, floors - lower_floors)
		sections.append({"width": width, "depth": depth, "y": 0.0, "height": lower_height, "floors": lower_floors})
		sections.append({"width": width * 0.78, "depth": depth * 0.82, "y": lower_height, "height": height - lower_height, "floors": upper_floors})
		roof_width = width * 0.78
		roof_depth = depth * 0.82
	else:
		sections.append({"width": width, "depth": depth, "y": 0.0, "height": height, "floors": floors})
	for i in range(sections.size()):
		var section: Dictionary = sections[i]
		_add_section(root, section, palette, i == 0)
	root.add_child(_box(Vector3(roof_width + 0.14, 0.12, roof_depth + 0.14), Vector3(0, height + 0.06, 0), palette["roof"]))
	if floors >= 6:
		root.add_child(_box(Vector3(roof_width * 0.42, 0.28, roof_depth * 0.42), Vector3(0, height + 0.25, 0), palette["roof"]))
		root.add_child(_box(Vector3(roof_width * 0.2, 0.18, roof_depth * 0.2), Vector3(roof_width * 0.22, height + 0.43, -roof_depth * 0.22), palette["trim"]))
		var antenna_height := 1.4 if style == "luxe" else 1.0
		root.add_child(_cylinder(Vector3(0, height + 0.4 + antenna_height / 2.0, 0), 0.05, antenna_height, palette["trim"]))
		root.add_child(_sphere(Vector3(0, height + 0.4 + antenna_height, 0), 0.08, Vector3.ONE, Color(0.9, 0.15, 0.1)))
	elif hcat == "petite_maison" or hcat == "grande_maison":
		var chimney := Vector3(width * 0.25, height + 0.35, -depth * 0.25)
		root.add_child(_box(Vector3(0.14, 0.5, 0.14), chimney, Color(0.42, 0.28, 0.22)))
		root.add_child(_box(Vector3(0.2, 0.06, 0.2), chimney + Vector3(0, 0.28, 0), Color(0.2, 0.2, 0.22)))
	return root


func _append_window(frames: Array, glass: Array, center: Vector3, size: Vector2, axis: String, direction: float) -> void:
	var outer := size + Vector2(0.07, 0.05)
	var border_x := 0.035
	var border_y := 0.025
	var frame_depth := 0.08
	var glass_depth := 0.035
	var glass_center := center
	if axis == "z":
		for side: float in [-1.0, 1.0]:
			frames.append(Transform3D(Basis.from_scale(Vector3(border_x, outer.y, frame_depth)), center + Vector3(side * (outer.x - border_x) / 2.0, 0, 0)))
			frames.append(Transform3D(Basis.from_scale(Vector3(outer.x - border_x * 2.0, border_y, frame_depth)), center + Vector3(0, side * (outer.y - border_y) / 2.0, 0)))
		glass_center.z -= direction * 0.02
		glass.append(Transform3D(Basis.from_scale(Vector3(size.x, size.y, glass_depth)), glass_center))
	else:
		for side: float in [-1.0, 1.0]:
			frames.append(Transform3D(Basis.from_scale(Vector3(frame_depth, outer.y, border_x)), center + Vector3(0, 0, side * (outer.x - border_x) / 2.0)))
			frames.append(Transform3D(Basis.from_scale(Vector3(frame_depth, border_y, outer.x - border_x * 2.0)), center + Vector3(0, side * (outer.y - border_y) / 2.0, 0)))
		glass_center.x -= direction * 0.02
		glass.append(Transform3D(Basis.from_scale(Vector3(glass_depth, size.y, size.x)), glass_center))


func _add_section(root: Node3D, section: Dictionary, palette: Dictionary, add_door: bool) -> void:
	var width: float = section["width"]
	var depth: float = section["depth"]
	var y0: float = section["y"]
	var section_height: float = section["height"]
	var floors: int = section["floors"]
	root.add_child(_box(Vector3(width, section_height, depth), Vector3(0, y0 + section_height / 2.0, 0), palette["body"]))
	var floor_height := section_height / float(floors)
	var frames: Array = []
	var glass: Array = []
	var columns := 2
	if width >= 1.1:
		columns = 3
	if width >= 1.5:
		columns = 4
	var side_columns := 1
	if depth >= 1.2:
		side_columns = 2
	if depth >= 1.6:
		side_columns = 3
	var window_h := minf(0.42, floor_height * 0.55)
	var window_w := minf(0.30, width / float(columns + 1) * 0.72)
	for f in range(floors):
		var wy := y0 + (float(f) + 0.5) * floor_height
		for face in [-1, 1]:
			var face_f := float(face)
			for i in range(columns):
				var wx := (float(i) - float(columns - 1) * 0.5) * (width / float(columns + 1))
				if add_door and f == 0 and face == 1 and absf(wx) < 0.25:
					continue
				_append_window(frames, glass, Vector3(wx, wy, face_f * (depth / 2.0 + 0.03)), Vector2(window_w, window_h), "z", face_f)
		for side: int in [-1, 1]:
			var side_f := float(side)
			for i in range(side_columns):
				var wz := (float(i) - float(side_columns - 1) * 0.5) * (depth / float(side_columns + 1))
				_append_window(frames, glass, Vector3(side_f * (width / 2.0 + 0.03), wy, wz), Vector2(window_w, window_h), "x", side_f)
	root.add_child(_multi_mesh(frames, palette["frame"]))
	root.add_child(_multi_mesh(glass, palette["glass"]))
	if floors >= 4:
		for x in [-width / 2.0, width / 2.0]:
			for z in [-depth / 2.0, depth / 2.0]:
				root.add_child(_box(Vector3(0.06, section_height, 0.06), Vector3(x, y0 + section_height / 2.0, z), palette["trim"]))
		for f in range(4, floors, 4):
			var band_y := y0 + float(f) * floor_height
			root.add_child(_box(Vector3(width + 0.06, 0.035, depth + 0.06), Vector3(0, band_y, 0), palette["trim"]))
	if add_door:
		var door_h := minf(0.65, maxf(0.35, section_height * 0.25))
		root.add_child(_door(Vector3(0, door_h / 2.0, depth / 2.0 + 0.07), palette["door"]))


func make_structure(kind: String, _def: Dictionary) -> Node3D:
	var specs := {
		"ecole": [1.8, 1.5, 1.5, Color(0.85, 0.68, 0.3), Color(0.55, 0.35, 0.18)],
		"hopital": [1.7, 1.6, 1.8, Color(0.9, 0.92, 0.9), Color(0.75, 0.2, 0.2)],
		"college": [1.8, 1.5, 1.8, Color(0.35, 0.5, 0.72), Color(0.2, 0.3, 0.5)],
		"universite": [2.0, 1.7, 2.0, Color(0.85, 0.82, 0.72), Color(0.55, 0.5, 0.4)],
		"commissariat": [1.7, 1.6, 1.6, Color(0.25, 0.35, 0.58), Color(0.15, 0.22, 0.4)],
		"pompiers": [1.9, 1.7, 1.5, Color(0.75, 0.22, 0.22), Color(0.45, 0.12, 0.12)],
		"eau": [1.5, 1.5, 1.4, Color(0.55, 0.6, 0.65), Color(0.2, 0.45, 0.75)],
		"electricite": [1.7, 1.5, 1.4, Color(0.4, 0.42, 0.46), Color(0.85, 0.7, 0.2)],
		"assainissement": [1.7, 1.5, 1.1, Color(0.35, 0.48, 0.43), Color(0.2, 0.5, 0.5)],
		"centre_commercial": [3.6, 3.6, 3.4, Color(0.48, 0.38, 0.62), Color(0.28, 0.2, 0.42)],
		"bureau": [1.5, 1.5, 4.0, Color(0.35, 0.42, 0.5), Color(0.2, 0.27, 0.34)],
		"btp": [1.6, 1.5, 1.5, Color(0.85, 0.65, 0.18), Color(0.55, 0.4, 0.1)],
		"tech": [1.5, 1.5, 3.4, Color(0.2, 0.3, 0.55), Color(0.1, 0.18, 0.35)],
		"usine": [1.8, 1.6, 1.5, Color(0.42, 0.44, 0.46), Color(0.25, 0.27, 0.3)],
		"mairie": [1.9, 1.8, 1.8, Color(0.85, 0.8, 0.68), Color(0.55, 0.25, 0.25)]
	}
	var spec: Array = [1.5, 1.5, 1.8, Color(0.5, 0.55, 0.6), Color(0.3, 0.35, 0.4)]
	if specs.has(kind):
		spec = specs[kind]
	var width: float = spec[0]
	var depth: float = spec[1]
	var height: float = spec[2]
	var palette := _palette("moderne")
	palette["body"] = spec[3]
	palette["roof"] = spec[4]
	var root := Node3D.new()
	var floors := maxi(1, roundi(height / 0.65))
	_add_section(root, {"width": width, "depth": depth, "y": 0.0, "height": height, "floors": floors}, palette, true)
	root.add_child(_box(Vector3(width + 0.15, 0.12, depth + 0.15), Vector3(0, height + 0.06, 0), spec[4]))
	_add_function_details(root, kind, width, depth, height)
	return root


func _add_mairie_window(root: Node3D, center: Vector3, window_size: Vector2, axis: String, direction: float, black: Color, glass: Color) -> void:
	_add_window(root, center, window_size, axis, direction, black, glass, 0.10, 0.05)


func make_mairie(building_level: int = 1) -> Node3D:
	building_level = 1
	var root := Node3D.new()
	var lvl := clampi(building_level, 1, 10)
	var width := 2.4
	var body_d := 3.2
	var body_z := -0.4
	var facade_z := 1.2
	var front_z := 2.0
	var stair_height := 0.6
	var floor_height := 0.7 + float(lvl - 1) * 0.02
	var wall_h := stair_height + floor_height * 3.0
	var stone := Color(0.42, 0.44, 0.46)
	var stone_dark := Color(0.32, 0.34, 0.37)
	var black := Color(0.055, 0.06, 0.07)
	var frame := Color(0.12, 0.13, 0.15)
	var glass := Color(0.18, 0.48, 0.72)
	var roof := Color(0.25, 0.27, 0.30)
	var roof_dark := Color(0.16, 0.18, 0.21)
	var ridge := Color(0.35, 0.37, 0.40)

	root.add_child(_box(Vector3(width, wall_h, body_d), Vector3(0, wall_h / 2.0, body_z), stone_dark))
	_add_mairie_stone_cladding(root, Vector3(0, wall_h / 2.0, body_z), Vector3(width, wall_h, body_d), ["back", "left", "right"], 0.035)
	root.add_child(_box(Vector3(width, wall_h, 0.12), Vector3(0, wall_h / 2.0, facade_z), stone))
	_add_mairie_stone_cladding(root, Vector3(0, wall_h / 2.0, facade_z), Vector3(width, wall_h, 0.12), ["front", "left", "right"])

	var steps := 5
	var stair_width := 0.84
	var stair_depth := front_z - facade_z
	var step_depth := stair_depth / float(steps)
	for i in range(steps):
		var step_h := stair_height * float(i + 1) / float(steps)
		var step_z := front_z - (float(i) + 0.5) * step_depth
		root.add_child(_box(Vector3(stair_width, step_h, step_depth + 0.01), Vector3(0, step_h / 2.0, step_z), stone if i % 2 == 0 else stone_dark))
	root.add_child(_box(Vector3(stair_width, 0.08, 0.20), Vector3(0, stair_height - 0.04, facade_z + 0.10), stone))

	var door_h := 0.60
	var door_y := stair_height + door_h / 2.0
	var door_z := facade_z + 0.09
	root.add_child(_box(Vector3(0.40, door_h, 0.10), Vector3(-0.22, door_y, door_z), black))
	root.add_child(_box(Vector3(0.40, door_h, 0.10), Vector3(0.22, door_y, door_z), black))
	root.add_child(_box(Vector3(0.94, 0.08, 0.12), Vector3(0, stair_height + door_h + 0.04, door_z), frame))
	root.add_child(_box(Vector3(0.06, door_h + 0.08, 0.12), Vector3(-0.47, stair_height + (door_h + 0.08) / 2.0, door_z), frame))
	root.add_child(_box(Vector3(0.06, door_h + 0.08, 0.12), Vector3(0.47, stair_height + (door_h + 0.08) / 2.0, door_z), frame))
	root.add_child(_sphere(Vector3(-0.06, door_y, door_z + 0.07), 0.025, Vector3.ONE, Color(0.85, 0.72, 0.35)))
	root.add_child(_sphere(Vector3(0.06, door_y, door_z + 0.07), 0.025, Vector3.ONE, Color(0.85, 0.72, 0.35)))

	var window_z := facade_z + 0.09
	var window_w := 0.54
	var window_h := floor_height * 0.62
	var facade_window_x := 0.82
	for floor_index in range(3):
		var window_y := stair_height + (float(floor_index) + 0.5) * floor_height
		for wx in [-facade_window_x, facade_window_x]:
			_add_mairie_window(root, Vector3(wx, window_y, window_z), Vector2(window_w, window_h), "z", 1.0, black, glass)
		for side: float in [-1.0, 1.0]:
			for i in range(3):
				var wz := body_z + (float(i) - 1.0) * body_d / 4.0
				_add_mairie_window(root, Vector3(side * (width / 2.0 + 0.09), window_y, wz), Vector2(window_w, window_h), "x", side, black, glass)
	for floor_index in range(1, 3):
		var band_y := stair_height + float(floor_index) * floor_height
		root.add_child(_box(Vector3(width + 0.06, 0.04, body_d + 0.06), Vector3(0, band_y, body_z), frame))

	var facade_band_y := wall_h - 0.12
	var facade_band_z := facade_z + 0.10
	root.add_child(_box(Vector3(width + 0.12, 0.025, 0.06), Vector3(0, facade_band_y, facade_band_z), black))
	for side: float in [-1.0, 1.0]:
		root.add_child(_box(Vector3(0.025, facade_band_y, 0.06), Vector3(side * (width / 2.0 + 0.02), facade_band_y / 2.0, facade_band_z), black))

	var balcony_y := stair_height + door_h + 0.06
	var balcony_d := stair_depth * 0.75
	var balcony_z := facade_z + balcony_d / 2.0
	var balcony_w := width
	var balcony_front_z := facade_z + balcony_d
	root.add_child(_box(Vector3(balcony_w, 0.06, balcony_d), Vector3(0, balcony_y - 0.03, balcony_z), stone_dark))
	root.add_child(_box(Vector3(balcony_w, 0.03, 0.03), Vector3(0, balcony_y + 0.12, balcony_front_z), frame))
	for i in range(7):
		var x := -balcony_w / 2.0 + (float(i) + 0.5) * balcony_w / 7.0
		root.add_child(_box(Vector3(0.025, 0.12, 0.025), Vector3(x, balcony_y + 0.06, balcony_front_z), frame))
	for side: float in [-1.0, 1.0]:
		root.add_child(_box(Vector3(0.04, 0.03, balcony_d), Vector3(side * balcony_w / 2.0, balcony_y + 0.12, balcony_z), frame))
	for side: float in [-1.0, 1.0]:
		var column_x := side * facade_window_x
		var column_height := maxf(0.12, balcony_y - 0.06)
		root.add_child(_cylinder(Vector3(column_x, column_height / 2.0, balcony_z), 0.07, column_height, stone_dark))

	var roof_y := wall_h
	var roof_overhang := 0.2
	var roof_w := width + roof_overhang * 2.0
	var roof_d := body_d + roof_overhang * 2.0
	var ridge_height := 0.5
	var slope_angle := atan2(ridge_height, roof_w / 2.0)
	var slope_len := sqrt(pow(roof_w / 2.0, 2.0) + pow(ridge_height, 2.0))
	var num_bands := 5
	var band_len := slope_len / float(num_bands)
	for side: float in [-1.0, 1.0]:
		for band in range(num_bands):
			var t_mid := (float(band) + 0.5) / float(num_bands)
			var band_x := side * (roof_w / 2.0) * t_mid
			var band_y := roof_y + ridge_height * (1.0 - t_mid)
			var band_color := roof if band % 2 == 0 else roof_dark
			var band_w := band_len * 0.95
			if band == num_bands - 1:
				band_w = band_len * 1.1
			var b := _box(Vector3(band_w, 0.04, roof_d), Vector3(band_x, band_y + 0.02, body_z), band_color)
			b.rotation.z = -side * slope_angle
			root.add_child(b)
			for tl in range(3):
				var tl_t := (float(band) + (float(tl) + 0.5) / 3.0) / float(num_bands)
				var tl_x := side * (roof_w / 2.0) * tl_t
				var tl_y := roof_y + ridge_height * (1.0 - tl_t) + 0.045
				var lc := roof_dark if band % 2 == 0 else roof
				var line := _box(Vector3(band_len / 3.0 * 0.85, 0.02, roof_d * 0.98), Vector3(tl_x, tl_y, body_z), lc)
				line.rotation.z = -side * slope_angle
				root.add_child(line)
	root.add_child(_box(Vector3(0.14, 0.1, roof_d + 0.1), Vector3(0, roof_y + ridge_height + 0.05, body_z), ridge))
	for side: float in [-1.0, 1.0]:
		root.add_child(_box(Vector3(0.06, 0.12, roof_d), Vector3(side * roof_w / 2.0, roof_y + 0.06, body_z), roof_dark))
	return root


func _add_mairie_stone_cladding(root: Node3D, center: Vector3, size: Vector3, faces: Array, right_offset: float = 0.0) -> void:
	var first := root.get_child_count()
	_add_stone_cladding(root, center, size, faces, right_offset)
	var colors := [
		Color(0.42, 0.44, 0.46),
		Color(0.48, 0.50, 0.52),
		Color(0.36, 0.38, 0.41),
		Color(0.52, 0.54, 0.56)
	]
	for i in range(first, root.get_child_count()):
		var node := root.get_child(i) as MeshInstance3D
		if node != null:
			node.material_override = _material(colors[(i - first) % colors.size()])


func _add_function_details(root: Node3D, kind: String, width: float, depth: float, height: float) -> void:
	match kind:
		"hopital":
			root.add_child(_box(Vector3(0.18, 0.12, 0.55), Vector3(0, height + 0.25, 0), Color(0.85, 0.15, 0.15)))
			root.add_child(_box(Vector3(0.55, 0.12, 0.18), Vector3(0, height + 0.25, 0), Color(0.85, 0.15, 0.15)))
		"ecole", "college", "universite":
			root.add_child(_cylinder(Vector3(width * 0.3, height + 0.65, 0), 0.04, 1.3, Color(0.65, 0.65, 0.65)))
			root.add_child(_box(Vector3(0.45, 0.25, 0.05), Vector3(width * 0.3 + 0.22, height + 1.1, 0), Color(0.85, 0.2, 0.2)))
		"commissariat":
			root.add_child(_box(Vector3(0.55, 0.28, 0.08), Vector3(0, height * 0.65, depth / 2 + 0.1), Color(0.85, 0.9, 1.0)))
			root.add_child(_cylinder(Vector3(0, height * 0.65, depth / 2 + 0.15), 0.12, 0.05, Color(0.2, 0.35, 0.7), Vector3(90, 0, 0)))
		"pompiers":
			for x in [-width * 0.25, width * 0.25]:
				root.add_child(_box(Vector3(width * 0.35, height * 0.55, 0.08), Vector3(x, height * 0.3, depth / 2 + 0.08), Color(0.15, 0.17, 0.2)))
			root.add_child(_cylinder(Vector3(0, height + 0.25, 0), 0.12, 0.18, Color(0.95, 0.75, 0.2)))
		"eau":
			root.add_child(_cylinder(Vector3(0, height + 0.55, 0), 0.45, 0.8, Color(0.2, 0.5, 0.85)))
		"electricite":
			for x in [-width * 0.25, width * 0.25]:
				root.add_child(_cylinder(Vector3(x, height + 0.6, 0), 0.08, 1.2, Color(0.65, 0.65, 0.68)))
			root.add_child(_box(Vector3(0.35, 0.25, 0.08), Vector3(0, height * 0.65, depth / 2 + 0.1), Color(0.95, 0.8, 0.2)))
		"assainissement":
			for x in [-width * 0.25, width * 0.25]:
				root.add_child(_cylinder(Vector3(x, height + 0.35, 0), 0.3, 0.5, Color(0.2, 0.55, 0.55)))
		"centre_commercial":
			root.add_child(_box(Vector3(width * 0.7, 0.35, 0.08), Vector3(0, height * 0.75, depth / 2 + 0.12), Color(0.95, 0.75, 0.25)))
		"bureau", "tech":
			root.add_child(_cylinder(Vector3(0, height + 0.75, 0), 0.05, 1.5, Color(0.7, 0.75, 0.8)))
			if kind == "tech":
				root.add_child(_sphere(Vector3(0, height + 1.55, 0), 0.12, Vector3.ONE, Color(0.2, 0.75, 1.0)))
		"btp":
			root.add_child(_cylinder(Vector3(width * 0.35, height + 0.7, 0), 0.06, 1.4, Color(0.65, 0.65, 0.65)))
			root.add_child(_box(Vector3(1.0, 0.1, 0.1), Vector3(width * 0.35 - 0.35, height + 1.35, 0), Color(0.65, 0.65, 0.65)))
		"usine":
			for x in [-width * 0.25, width * 0.25]:
				root.add_child(_cylinder(Vector3(x, height + 0.7, 0), 0.16, 1.4, Color(0.25, 0.27, 0.3)))
				root.add_child(_sphere(Vector3(x, height + 1.5, 0), 0.22, Vector3.ONE, Color(0.75, 0.75, 0.75)))
		"mairie":
			root.add_child(_sphere(Vector3(0, height + 0.35, 0), 0.55, Vector3(1, 0.55, 1), Color(0.6, 0.25, 0.25)))
			root.add_child(_cylinder(Vector3(0, height + 1.0, 0), 0.04, 0.8, Color(0.65, 0.65, 0.65)))
			root.add_child(_box(Vector3(0.35, 0.2, 0.05), Vector3(0.18, height + 1.25, 0), Color(0.85, 0.2, 0.2)))


func _make_commerce_shop() -> Node3D:
	var root := Node3D.new()
	var body := Color(0.3, 0.5, 0.8)
	var roof := body.darkened(0.3)
	var frame := Color(0.1, 0.1, 0.1)
	var glass := Color(0.55, 0.75, 0.85)
	var width := 3.2
	var depth := 3.2
	var base_y := 0.12
	var floor_height := 1.2
	var height := floor_height * 2.0
	root.add_child(_box(Vector3(width + 0.16, 0.12, depth + 0.16), Vector3(0, 0.06, 0), roof))
	root.add_child(_box(Vector3(width, height, depth), Vector3(0, base_y + height / 2.0, 0), body))
	for floor_index in range(2):
		var window_y := base_y + (float(floor_index) + 0.5) * floor_height
		for face: float in [-1.0, 1.0]:
			for window_x in [-width * 0.28, width * 0.28]:
				_add_house_window(root, Vector3(window_x, window_y, face * (depth / 2.0 + 0.01)), "z", face, frame, glass)
		for side: float in [-1.0, 1.0]:
			for window_z in [-depth * 0.28, 0.0, depth * 0.28]:
				_add_house_window(root, Vector3(side * (width / 2.0 + 0.01), window_y, window_z), "x", side, frame, glass)
	root.add_child(_box(Vector3(width + 0.08, 0.06, depth + 0.08), Vector3(0, base_y + floor_height, 0), roof))
	root.add_child(_box(Vector3(0.45, 0.8, 0.14), Vector3(0, base_y + 0.4, depth / 2.0 + 0.02), Color(0.55, 0.35, 0.22)))
	root.add_child(_box(Vector3(width + 0.18, 0.12, depth + 0.18), Vector3(0, base_y + height + 0.06, 0), roof))
	var first_object := root.get_child_count()
	_add_shop_object(root, "commerce")
	for index in range(first_object, root.get_child_count()):
		var object_node := root.get_child(index) as Node3D
		if object_node != null:
			object_node.position.y += base_y + height + 0.30 - 1.55
	return root


func _make_modern_shop(kind: String) -> Node3D:
	var root := Node3D.new()
	root.name = "Shop_" + kind
	var colors := {
		"epicerie": Color(0.30, 0.62, 0.34), "boucherie": Color(0.72, 0.30, 0.32),
		"poissonnerie": Color(0.25, 0.58, 0.78), "fleuriste": Color(0.72, 0.42, 0.68),
		"primeur": Color(0.82, 0.58, 0.22), "cafe": Color(0.48, 0.32, 0.24),
		"restaurant": Color(0.78, 0.38, 0.22)
	}
	var names := {
		"epicerie": "EPICERIE", "boucherie": "BOUCHERIE", "poissonnerie": "POISSONNERIE",
		"fleuriste": "FLEURISTE", "primeur": "PRIMEUR", "cafe": "CAFE", "restaurant": "RESTAURANT"
	}
	var sign_colors := {
		"epicerie": Color(0.95, 0.78, 0.25), "boucherie": Color(0.95, 0.85, 0.80),
		"poissonnerie": Color(0.80, 0.95, 1.0), "fleuriste": Color(1.0, 0.85, 0.95),
		"primeur": Color(0.95, 0.90, 0.35), "cafe": Color(0.95, 0.75, 0.45),
		"restaurant": Color(1.0, 0.85, 0.55)
	}
	var body: Color = colors.get(kind, Color(0.4, 0.55, 0.7))
	var roof := body.darkened(0.35)
	var frame := Color(0.12, 0.16, 0.20)
	var glass := Color(0.48, 0.72, 0.82)
	var reserved := 4.0
	var building_depth := 8.0 / 3.0
	var front_depth := 4.0 / 3.0
	var building_z := -2.0 + building_depth / 2.0
	var front_z := 2.0 - front_depth / 2.0
	var facade_z := building_z + building_depth / 2.0
	var base_y := 0.08
	var floor_height := 1.15
	var building_height := floor_height * 2.0
	root.add_child(_box(Vector3(reserved, 0.08, reserved), Vector3(0, 0.04, 0), Color(0.62, 0.64, 0.62)))
	root.add_child(_box(Vector3(reserved, 0.07, front_depth), Vector3(0, 0.115, front_z), Color(0.76, 0.72, 0.64)))
	for i in range(1, 4):
		var px := -reserved / 2.0 + reserved * float(i) / 4.0
		root.add_child(_box(Vector3(0.025, 0.012, front_depth), Vector3(px, 0.156, front_z), Color(0.55, 0.53, 0.48)))
	root.add_child(_box(Vector3(reserved, 0.012, 0.025), Vector3(0, 0.156, front_z), Color(0.55, 0.53, 0.48)))
	root.add_child(_box(Vector3(reserved, building_height, building_depth), Vector3(0, base_y + building_height / 2.0, building_z), body))
	root.add_child(_box(Vector3(reserved, 0.12, building_depth), Vector3(0, base_y + building_height + 0.06, building_z), roof))
	for floor_index in range(2):
		var wy := base_y + (float(floor_index) + 0.5) * floor_height
		if floor_index == 0:
			for wx in [-1.15, 1.15]:
				_add_window(root, Vector3(wx, wy, facade_z + 0.01), Vector2(0.85, 0.72), "z", 1.0, frame, glass, 0.10, 0.05)
		else:
			for wx in [-1.25, 0.0, 1.25]:
				_add_window(root, Vector3(wx, wy, facade_z + 0.01), Vector2(0.55, 0.58), "z", 1.0, frame, glass, 0.10, 0.05)
		for wx in [-1.25, 0.0, 1.25]:
			_add_window(root, Vector3(wx, wy, building_z - building_depth / 2.0 - 0.01), Vector2(0.55, 0.58), "z", -1.0, frame, glass, 0.10, 0.05)
		for side: float in [-1.0, 1.0]:
			for wz in [building_z - 0.65, building_z + 0.65]:
				_add_window(root, Vector3(side * (reserved / 2.0 + 0.01), wy, wz), Vector2(0.48, 0.58), "x", side, frame, glass, 0.10, 0.05)
	root.add_child(_box(Vector3(0.58, 1.0, 0.10), Vector3(0, base_y + 0.5, facade_z + 0.07), Color(0.30, 0.20, 0.16)))
	root.add_child(_box(Vector3(0.68, 0.08, 0.14), Vector3(0, base_y + 1.04, facade_z + 0.08), frame))
	var sign_y := base_y + floor_height + 0.18
	root.add_child(_box(Vector3(2.65, 0.30, 0.10), Vector3(0, sign_y, facade_z + 0.09), sign_colors.get(kind, Color.WHITE)))
	root.add_child(_box(Vector3(2.85, 0.07, 0.38), Vector3(0, sign_y - 0.22, facade_z + 0.18), roof))
	var label := Label3D.new()
	label.text = names.get(kind, kind.to_upper())
	label.font_size = 48
	label.pixel_size = 0.004
	label.position = Vector3(0, sign_y, facade_z + 0.15)
	label.modulate = Color(0.08, 0.10, 0.12)
	var shop_font := load("res://assets/fonts/Rubik-Bold.ttf") as Font
	if shop_font != null:
		label.font = shop_font
	root.add_child(label)
	_add_modern_shop_decorations(root, kind, front_z)
	root.set_meta("shop_kind", kind)
	root.set_meta("reserved_footprint", Vector2(reserved, reserved))
	root.set_meta("building_footprint", Vector2(reserved, building_depth))
	root.set_meta("front_row", Vector2(reserved, front_depth))
	root.set_meta("front_direction", Vector3(0, 0, 1))
	return root


func _add_modern_shop_decorations(root: Node3D, kind: String, front_z: float) -> void:
	var wood := Color(0.48, 0.30, 0.16)
	var crate := Color(0.72, 0.50, 0.26)
	var leaf := Color(0.20, 0.58, 0.25)
	var positions := [-1.25, 0.0, 1.25]
	if kind == "cafe" or kind == "restaurant":
		for x in [-1.15, 1.15]:
			var z := front_z + 0.05
			root.add_child(_cylinder(Vector3(x, 0.42, z), 0.28, 0.08, Color(0.82, 0.72, 0.55)))
			root.add_child(_cylinder(Vector3(x, 0.25, z), 0.05, 0.34, Color(0.30, 0.30, 0.30)))
			for side: float in [-1.0, 1.0]:
				root.add_child(_box(Vector3(0.20, 0.28, 0.20), Vector3(x + side * 0.38, 0.28, z), wood))
			root.add_child(_cylinder(Vector3(x, 0.52, z), 0.07, 0.10, Color(0.95, 0.95, 0.88)))
		if kind == "restaurant":
			root.add_child(_box(Vector3(0.42, 0.55, 0.08), Vector3(0, 0.42, front_z + 0.48), Color(0.15, 0.18, 0.20)))
		return
	for i in range(positions.size()):
		var x: float = positions[i]
		var z := front_z + (0.10 if i % 2 == 0 else 0.42)
		root.add_child(_box(Vector3(0.62, 0.26, 0.42), Vector3(x, 0.25, z), crate))
		root.add_child(_box(Vector3(0.66, 0.05, 0.46), Vector3(x, 0.40, z), wood))
		match kind:
			"epicerie":
				for j in range(3):
					root.add_child(_sphere(Vector3(x - 0.18 + float(j) * 0.18, 0.48, z), 0.10, Vector3.ONE, Color(0.85, 0.25 + float(j) * 0.15, 0.18)))
			"boucherie":
				root.add_child(_sphere(Vector3(x, 0.48, z), 0.16, Vector3(1.2, 0.65, 0.8), Color(0.82, 0.25, 0.30)))
			"poissonnerie":
				root.add_child(_sphere(Vector3(x, 0.48, z), 0.15, Vector3(1.5, 0.55, 0.65), Color(0.55, 0.78, 0.88)))
			"fleuriste":
				root.add_child(_cylinder(Vector3(x, 0.48, z), 0.16, 0.22, Color(0.65, 0.32, 0.20)))
				for j in range(3):
					root.add_child(_sphere(Vector3(x - 0.12 + float(j) * 0.12, 0.68, z), 0.10, Vector3.ONE, Color(0.95, 0.35 + float(j) * 0.20, 0.65)))
				root.add_child(_sphere(Vector3(x, 0.58, z), 0.18, Vector3(1.0, 0.65, 1.0), leaf))
			"primeur":
				for j in range(3):
					root.add_child(_sphere(Vector3(x - 0.18 + float(j) * 0.18, 0.48, z), 0.11, Vector3.ONE, [Color(0.95, 0.55, 0.15), Color(0.45, 0.75, 0.20), Color(0.85, 0.20, 0.18)][j]))


func make_shop(kind: String) -> Node3D:
	if ["epicerie", "boucherie", "poissonnerie", "fleuriste", "primeur", "cafe", "restaurant"].has(kind):
		return _make_modern_shop(kind)
	if kind == "commerce":
		return _make_commerce_shop()
	var colors := {
		"epicerie": Color(0.25, 0.6, 0.3), "boulangerie": Color(0.85, 0.65, 0.35),
		"poissonnerie": Color(0.3, 0.65, 0.8), "boucherie": Color(0.75, 0.3, 0.3),
		"bar": Color(0.3, 0.22, 0.38), "restaurant": Color(0.85, 0.4, 0.22),
		"pharmacie": Color(0.85, 0.9, 0.85), "commerce": Color(0.3, 0.5, 0.8)
	}
	var body: Color = colors.get(kind, Color(0.4, 0.55, 0.7))
	var palette := _palette("moderne")
	palette["body"] = body
	palette["roof"] = body.darkened(0.3)
	var root := Node3D.new()
	_add_section(root, {"width": 1.3, "depth": 1.2, "y": 0.0, "height": 1.25, "floors": 2}, palette, true)
	root.add_child(_box(Vector3(1.45, 0.12, 1.35), Vector3(0, 1.31, 0), palette["roof"]))
	for i in range(3):
		root.add_child(_box(Vector3(0.35, 0.08, 0.35), Vector3(-0.4 + float(i) * 0.4, 0.95, 0.75), Color(0.95, 0.95, 0.9)))
	_add_shop_object(root, kind)
	return root


func _add_shop_object(root: Node3D, kind: String) -> void:
	match kind:
		"epicerie":
			for i in range(3):
				root.add_child(_sphere(Vector3(-0.25 + float(i) * 0.25, 1.55, 0), 0.13, Vector3.ONE, Color(0.85, 0.25, 0.2)))
		"boulangerie":
			root.add_child(_cylinder(Vector3(-0.15, 1.6, 0), 0.07, 0.7, Color(0.85, 0.6, 0.25), Vector3(0, 0, 35)))
			root.add_child(_cylinder(Vector3(0.15, 1.6, 0), 0.07, 0.7, Color(0.85, 0.6, 0.25), Vector3(0, 0, -35)))
		"poissonnerie":
			root.add_child(_sphere(Vector3(0, 1.6, 0), 0.25, Vector3(1.4, 0.6, 0.5), Color(0.55, 0.75, 0.85)))
			root.add_child(_cylinder(Vector3(-0.4, 1.6, 0), 0.15, 0.25, Color(0.55, 0.75, 0.85), Vector3(0, 0, 90), 0.0))
		"boucherie":
			root.add_child(_sphere(Vector3(0, 1.6, 0), 0.3, Vector3(1.0, 0.8, 0.8), Color(0.85, 0.25, 0.3)))
		"bar":
			root.add_child(_cylinder(Vector3(0, 1.55, 0), 0.2, 0.45, Color(0.85, 0.6, 0.2)))
			root.add_child(_sphere(Vector3(0, 1.82, 0), 0.22, Vector3(1, 0.4, 1), Color(0.95, 0.95, 0.95)))
		"restaurant":
			root.add_child(_cylinder(Vector3(0.45, 1.55, 0), 0.05, 0.8, Color(0.6, 0.6, 0.6)))
			root.add_child(_cylinder(Vector3(0.45, 1.95, 0), 0.55, 0.3, Color(0.85, 0.25, 0.2), Vector3.ZERO, 0.0))
		"pharmacie":
			root.add_child(_box(Vector3(0.16, 0.12, 0.5), Vector3(0, 1.6, 0), Color(0.1, 0.7, 0.3)))
			root.add_child(_box(Vector3(0.5, 0.12, 0.16), Vector3(0, 1.6, 0), Color(0.1, 0.7, 0.3)))
		_:
			root.add_child(_box(Vector3(0.45, 0.35, 0.25), Vector3(0, 1.55, 0), Color(0.9, 0.75, 0.3)))


func make_commodite(def: Dictionary) -> Node3D:
	var group: String = def["kind"]
	var variant: int = int(def["variant"])
	match group:
		"arbre":
			return _make_tree(variant)
		"rocher":
			return _make_rock(variant)
		"fontaine":
			return _make_fountain(variant)
		"parc":
			return _make_park(variant)
	return Node3D.new()


func _make_tree(variant: int) -> Node3D:
	var root := Node3D.new()
	var colors := [Color(0.2, 0.55, 0.2), Color(0.15, 0.45, 0.25), Color(0.35, 0.65, 0.25), Color(0.75, 0.75, 0.65), Color(0.15, 0.4, 0.2), Color(0.8, 0.45, 0.55), Color(0.45, 0.55, 0.35), Color(0.35, 0.65, 0.3), Color(0.65, 0.45, 0.7), Color(0.2, 0.35, 0.25)]
	var color: Color = colors[variant % colors.size()]
	root.add_child(_cylinder(Vector3(0, 0.45, 0), 0.12, 0.9, Color(0.42, 0.28, 0.15)))
	if variant % 3 == 0:
		root.add_child(_cylinder(Vector3(0, 1.3, 0), 0.65, 1.3, color, Vector3.ZERO, 0.0))
	else:
		root.add_child(_sphere(Vector3(0, 1.35, 0), 0.65, Vector3(1, 1.2, 1), color))
		root.add_child(_sphere(Vector3(0.25, 1.65, 0), 0.4, Vector3.ONE, color.lightened(0.12)))
	return root


func _make_rock(variant: int) -> Node3D:
	var root := Node3D.new()
	var colors := [Color(0.5, 0.5, 0.52), Color(0.25, 0.27, 0.3), Color(0.7, 0.68, 0.6), Color(0.35, 0.38, 0.4), Color(0.55, 0.4, 0.35)]
	var color: Color = colors[variant % colors.size()]
	var rock := _sphere(Vector3(0, 0.35, 0), 0.55, Vector3(1.2, 0.75, 1.0), color)
	rock.rotation_degrees = Vector3(0, float(variant) * 37.0, 0)
	root.add_child(rock)
	root.add_child(_sphere(Vector3(0.35, 0.2, 0.2), 0.3, Vector3(1, 0.6, 1), color.darkened(0.12)))
	return root


func _make_fountain(variant: int) -> Node3D:
	var root := Node3D.new()
	var stone := Color(0.72, 0.72, 0.68)
	var water := Color(0.2, 0.55, 0.85)
	if variant == 1 or variant == 4:
		root.add_child(_box(Vector3(1.2, 0.18, 1.2), Vector3(0, 0.09, 0), stone))
		root.add_child(_box(Vector3(0.95, 0.08, 0.95), Vector3(0, 0.2, 0), water))
	else:
		root.add_child(_cylinder(Vector3(0, 0.1, 0), 0.65, 0.2, stone))
		root.add_child(_cylinder(Vector3(0, 0.22, 0), 0.5, 0.08, water))
	root.add_child(_cylinder(Vector3(0, 0.55, 0), 0.12, 0.7, stone))
	if variant == 2:
		root.add_child(_cylinder(Vector3(0.35, 0.4, 0), 0.25, 0.5, stone))
		root.add_child(_cylinder(Vector3(0.35, 0.68, 0), 0.2, 0.06, water))
	if variant == 3:
		root.add_child(_cylinder(Vector3(0, 0.95, 0), 0.35, 0.12, Color(0.85, 0.7, 0.25)))
	return root


func _make_park(variant: int) -> Node3D:
	var root := Node3D.new()
	var grass := Color(0.25, 0.6, 0.28)
	if variant % 2 == 1:
		grass = Color(0.35, 0.65, 0.3)
	root.add_child(_box(Vector3(1.8, 0.08, 1.8), Vector3(0, 0.04, 0), grass))
	root.add_child(_box(Vector3(1.8, 0.04, 0.22), Vector3(0, 0.1, 0), Color(0.75, 0.7, 0.55)))
	root.add_child(_box(Vector3(0.22, 0.04, 1.8), Vector3(0, 0.1, 0), Color(0.75, 0.7, 0.55)))
	var tree := _make_tree(variant % 10)
	tree.position = Vector3(-0.5, 0.08, -0.5)
	tree.scale = Vector3(0.65, 0.65, 0.65)
	root.add_child(tree)
	root.add_child(_box(Vector3(0.55, 0.12, 0.18), Vector3(0.45, 0.25, 0.45), Color(0.45, 0.3, 0.18)))
	root.add_child(_box(Vector3(0.55, 0.25, 0.08), Vector3(0.45, 0.38, 0.52), Color(0.45, 0.3, 0.18)))
	for i in range(3):
		root.add_child(_sphere(Vector3(-0.55 + float(i) * 0.35, 0.22, 0.55), 0.1, Vector3.ONE, Color(0.9, 0.35 + float(i) * 0.15, 0.25)))
	return root


func make_route() -> Node3D:
	return make_route_shape("straight")


func make_route_shape(shape: String, kind: String = "route") -> Node3D:
	if kind == "chemin":
		match shape:
			"curve":
				return _with_pick_aabb(_make_chemin_curve())
			"intersection":
				return _with_pick_aabb(_make_chemin_intersection())
			_:
				return _with_pick_aabb(_make_chemin_straight())
	if kind == "trottoir":
		var trottoir_model := make_trottoir()
		_with_pick_aabb(trottoir_model)
		_batch_static_meshes(trottoir_model)
		return trottoir_model
	if kind == "trottoir_2":
		var paved_model := make_trottoir_2()
		_with_pick_aabb(paved_model)
		_batch_static_meshes(paved_model)
		return paved_model
	match shape:
		"curve":
			return _with_pick_aabb(_make_route_curve())
		"intersection":
			return _with_pick_aabb(_make_route_intersection())
		_:
			return _with_pick_aabb(_make_route_straight())


func _make_chemin_straight() -> Node3D:
	var root := Node3D.new()
	root.add_child(_box(Vector3(BUILD_CELL, 0.06, BUILD_CELL), Vector3(0, 0.03, 0), Color(0.55, 0.42, 0.28)))
	root.add_child(_box(Vector3(BUILD_CELL * 0.7, 0.02, BUILD_CELL * 0.7), Vector3(0, 0.07, 0), Color(0.62, 0.48, 0.32)))
	return root


func _make_chemin_curve() -> Node3D:
	var root := Node3D.new()
	for i in range(12):
		var a0 := deg_to_rad(-90.0 - float(i) * 7.5)
		var a1 := deg_to_rad(-90.0 - float(i + 1) * 7.5)
		var p0 := Vector3(1.0 + cos(a0), 0, 1.0 + sin(a0))
		var p1 := Vector3(1.0 + cos(a1), 0, 1.0 + sin(a1))
		_route_segment(root, p0, p1, 1.6, 0.06, 0.03, Color(0.55, 0.42, 0.28))
		_route_segment(root, p0, p1, 1.2, 0.02, 0.07, Color(0.62, 0.48, 0.32))
	root.add_child(_box(Vector3(1.6, 0.06, 1.6), Vector3(0.8, 0.03, 0.8), Color(0.55, 0.42, 0.28)))
	return root


func _make_chemin_intersection() -> Node3D:
	var root := Node3D.new()
	root.add_child(_box(Vector3(BUILD_CELL, 0.06, BUILD_CELL), Vector3(0, 0.03, 0), Color(0.55, 0.42, 0.28)))
	root.add_child(_box(Vector3(BUILD_CELL * 0.7, 0.02, BUILD_CELL * 0.7), Vector3(0, 0.07, 0), Color(0.62, 0.48, 0.32)))
	return root


func make_trottoir() -> Node3D:
	var root := Node3D.new()
	var gray := Color(0.55, 0.55, 0.55)
	var gray_light := Color(0.65, 0.65, 0.65)
	var gray_dark := Color(0.45, 0.45, 0.45)
	# Dalle surelevee (marche) : 0.2 de hauteur
	root.add_child(_box(Vector3(BUILD_CELL, 0.2, BUILD_CELL), Vector3(0, 0.1, 0), gray))
	# Motif de pave sur le dessus : grille de dalles
	var tile_size := BUILD_CELL / 3.0
	for i in range(3):
		for j in range(3):
			var tx := -BUILD_CELL / 2.0 + (float(i) + 0.5) * tile_size
			var tz := -BUILD_CELL / 2.0 + (float(j) + 0.5) * tile_size
			var tile_color := gray_light if (i + j) % 2 == 0 else gray_dark
			root.add_child(_box(Vector3(tile_size * 0.9, 0.03, tile_size * 0.9), Vector3(tx, 0.21, tz), tile_color))
	return root


func make_trottoir_2() -> Node3D:
	var root := Node3D.new()
	var gray := Color(0.55, 0.55, 0.55)
	var gray_light := Color(0.65, 0.65, 0.65)
	var gray_dark := Color(0.45, 0.45, 0.45)
	# Dalle surelevee (marche) : 0.2 de hauteur
	root.add_child(_box(Vector3(BUILD_CELL, 0.2, BUILD_CELL), Vector3(0, 0.1, 0), gray))
	# Motif de pave fin : grille 6x6
	var tiles := 6
	var tile_size := BUILD_CELL / float(tiles)
	for i in range(tiles):
		for j in range(tiles):
			var tx := -BUILD_CELL / 2.0 + (float(i) + 0.5) * tile_size
			var tz := -BUILD_CELL / 2.0 + (float(j) + 0.5) * tile_size
			var tile_color := gray_light if (i + j) % 2 == 0 else gray_dark
			root.add_child(_box(Vector3(tile_size * 0.92, 0.03, tile_size * 0.92), Vector3(tx, 0.21, tz), tile_color))
	return root


func _make_route_straight() -> Node3D:
	var root := Node3D.new()
	var full := BUILD_CELL * 2.0
	# Chaussee : pleine case 2x2
	root.add_child(_box(Vector3(full, 0.1, full), Vector3(0, 0.05, 0), Color(0.2, 0.22, 0.25)))
	# Pointilles centraux : atteignent les bords
	for dz in [-1.8, -0.9, 0.0, 0.9, 1.8]:
		root.add_child(_box(Vector3(0.1, 0.025, 0.4), Vector3(0, 0.125, dz), Color(0.95, 0.95, 0.95)))
	return root


func _make_route_curve() -> Node3D:
	var root := Node3D.new()
	var full := BUILD_CELL * 2.0
	var radius := full / 2.0
	var road_w := full
	var center := Vector3(-radius, 0, -radius)
	# --- COUCHE 1 : motif trottoir type 1 repete sur chaque case 1x1 (4 copies) ---
	var gray := Color(0.55, 0.55, 0.55)
	var gray_light := Color(0.65, 0.65, 0.65)
	var gray_dark := Color(0.45, 0.45, 0.45)
	for cell_x in range(2):
		for cell_z in range(2):
			var ox := -full / 2.0 + (float(cell_x) + 0.5) * BUILD_CELL
			var oz := -full / 2.0 + (float(cell_z) + 0.5) * BUILD_CELL
			var tile_size := BUILD_CELL / 3.0
			for i in range(3):
				for j in range(3):
					var tx := ox - BUILD_CELL / 2.0 + (float(i) + 0.5) * tile_size
					var tz := oz - BUILD_CELL / 2.0 + (float(j) + 0.5) * tile_size
					var tile_color := gray_light if (i + j) % 2 == 0 else gray_dark
					root.add_child(_box(Vector3(tile_size * 0.9, 0.05, tile_size * 0.9), Vector3(tx, 0.08, tz), tile_color))
	# --- COUCHE 2 : bitume continu via ArrayMesh (surface uniforme) ---
	var road_mesh := _make_curve_road_mesh(center, radius, road_w)
	var road_mi := MeshInstance3D.new()
	road_mi.mesh = road_mesh
	var road_mat := StandardMaterial3D.new()
	road_mat.albedo_color = Color(0.2, 0.22, 0.25)
	road_mi.material_override = road_mat
	road_mi.position = Vector3(0, 0.12, 0)
	root.add_child(road_mi)
	# --- COUCHE 3 : ligne blanche centrale ---
	var segments := 32
	for i in range(0, segments, 4):
		var t := (float(i) + 0.5) / float(segments)
		var ang := deg_to_rad(t * 90.0)
		var p := center + Vector3(cos(ang) * radius, 0, sin(ang) * radius)
		var tangent := Vector3(-sin(ang), 0, cos(ang))
		var dash_angle := atan2(tangent.x, tangent.z)
		var dash := _box(Vector3(0.1, 0.025, 0.4), Vector3(p.x, 0.19, p.z), Color(0.95, 0.95, 0.95))
		dash.rotation.y = dash_angle
		root.add_child(dash)
	return root


func _make_curve_road_mesh(center: Vector3, radius: float, road_w: float) -> ArrayMesh:
	# Surface : quart de disque de rayon (radius + road_w/2) centre en `center`
	# On genere un triangle fan depuis le centre
	var outer_r := radius + road_w / 2.0
	var segments := 48
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var center_v := Vector3(0, 0, 0)
	# Centre du fan (a la position relative au centre de l'arc)
	# On place le mesh en coordonnees locales, centre sur (0,0,0)
	# Le centre de l'arc est a (-radius, 0, -radius) dans le repere local
	var arc_center_local := Vector3(-radius, 0, -radius)
	for i in range(segments):
		var a0 := deg_to_rad(float(i) / float(segments) * 90.0)
		var a1 := deg_to_rad(float(i + 1) / float(segments) * 90.0)
		var p0 := arc_center_local + Vector3(cos(a0) * outer_r, 0, sin(a0) * outer_r)
		var p1 := arc_center_local + Vector3(cos(a1) * outer_r, 0, sin(a1) * outer_r)
		# Triangle : centre, p0, p1
		st.add_vertex(arc_center_local)
		st.add_vertex(p0)
		st.add_vertex(p1)
	st.generate_normals()
	return st.commit()


func _make_route_intersection() -> Node3D:
	var root := Node3D.new()
	var full := BUILD_CELL * 2.0
	# Chaussee croisee : pleine case 2x2
	root.add_child(_box(Vector3(full, 0.1, full), Vector3(0, 0.05, 0), Color(0.2, 0.22, 0.25)))
	# Pointilles centraux dans les deux directions
	for d in [-1.8, -0.9, 0.0, 0.9, 1.8]:
		root.add_child(_box(Vector3(0.1, 0.025, 0.4), Vector3(0, 0.125, d), Color(0.95, 0.95, 0.95)))
		root.add_child(_box(Vector3(0.4, 0.025, 0.1), Vector3(d, 0.125, 0), Color(0.95, 0.95, 0.95)))
	return root


func _route_segment(root: Node3D, p0: Vector3, p1: Vector3, width: float, height: float, y: float, color: Color) -> void:
	var mid := (p0 + p1) * 0.5
	var length := p0.distance_to(p1) * 1.15
	var segment := _box(Vector3(length, height, width), Vector3(mid.x, y, mid.z), color)
	segment.rotation_degrees.y = rad_to_deg(atan2(-(p1.z - p0.z), p1.x - p0.x))
	root.add_child(segment)


func make_park_service() -> Node3D:
	var root := Node3D.new()
	root.add_child(_box(Vector3(BUILD_CELL, 0.1, BUILD_CELL), Vector3(0, 0.05, 0), Color(0.25, 0.6, 0.28)))
	root.add_child(_box(Vector3(BUILD_CELL, 0.04, 0.25), Vector3(0, 0.12, 0), Color(0.75, 0.7, 0.55)))
	var tree := _make_tree(2)
	tree.position = Vector3(-0.5, 0.1, -0.45)
	tree.scale = Vector3(0.65, 0.65, 0.65)
	root.add_child(tree)
	root.add_child(_box(Vector3(0.55, 0.12, 0.18), Vector3(0.45, 0.25, 0.45), Color(0.45, 0.3, 0.18)))
	return root
