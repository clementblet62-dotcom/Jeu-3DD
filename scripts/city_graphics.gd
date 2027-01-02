extends RefCounted

const UrbanContent = preload("res://scripts/urban_content.gd")
const CoastalContent = preload("res://scripts/coastal_content.gd")
const TransportGraphics = preload("res://scripts/transport_graphics.gd")
const ExchangeGraphics = preload("res://scripts/exchange_graphics.gd")
const BUILD_CELL := 2.0
const STONE_BLOCK_W := 0.30
const STONE_BLOCK_H := 0.16
const STONE_GAP := 0.018
const STONE_THICKNESS := 0.015
const PAVING_BASE_COLOR := Color(0.76, 0.72, 0.64)
const PAVING_JOINT_COLOR := Color(0.55, 0.53, 0.48)

static var _material_cache: Dictionary = {}
static var _mesh_cache: Dictionary = {}
static var _pick_aabb_cache: Dictionary = {}


func make_building(kind: String, def: Dictionary, building_level: int = 1, dims: Dictionary = {}) -> Node3D:
	var model := _make_building_model(kind, def, building_level, dims)
	model.set_meta("building_level", clampi(building_level, 1, 10))
	return model


func _make_building_model(kind: String, def: Dictionary, building_level: int = 1, dims: Dictionary = {}) -> Node3D:
	building_level = clampi(building_level, 1, 10)
	var cat: String = def["cat"]
	var pick_key := "%s:%d:%s" % [kind, building_level, str(dims)]
	if kind == "petite_maison_classique":
		return _batch_static_model(make_petite_maison_classique(building_level), kind, pick_key)
	if def.get("coastal", false):
		return _batch_static_model(CoastalContent.make_model(kind, def), kind, pick_key)
	if def.get("transport_model", false):
		return _batch_static_model(TransportGraphics.make_building_model(kind, def), kind, pick_key)
	if kind == "centre_echanges":
		return _batch_static_model(ExchangeGraphics.make_model(), kind, pick_key)
	if def.get("content_model", false):
		return _batch_static_model(UrbanContent.make_model(kind, def), kind, pick_key)
	if def.get("utility", false):
		return _batch_static_model(make_utility(kind, def), kind, pick_key)
	if def.get("public_service", false):
		return _batch_static_model(make_public_service(kind, def), kind, pick_key)
	if def.has("architecture"):
		return _batch_static_model(make_custom_house(def["architecture"]), kind, pick_key)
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
	if kind == "pave":
		return _batch_static_model(make_route_shape("straight", kind), kind, pick_key)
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
	building_level = clampi(building_level, 1, 10)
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
	if model.get_meta("animated", false):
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
	building_level = clampi(building_level, 1, 10)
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
	building_level = clampi(building_level, 1, 10)
	var root := Node3D.new()
	root.name = "Mairie_8x7"
	var reserved_w := 4.0
	var reserved_d := 3.5
	var width := 3.4
	var body_d := 2.2
	var body_z := -0.35
	var facade_z := 0.78
	var front_z := 1.65
	var base_y := 0.12
	var stair_height := 0.6
	var floor_height := 0.78
	var wall_h := stair_height + floor_height * 3.0
	var stone := Color(0.62, 0.60, 0.54)
	var stone_dark := Color(0.38, 0.40, 0.42)
	var black := Color(0.055, 0.06, 0.07)
	var frame := Color(0.12, 0.13, 0.15)
	var glass := Color(0.18, 0.48, 0.72)
	var roof := Color(0.25, 0.27, 0.30)
	var roof_dark := Color(0.16, 0.18, 0.21)
	var ridge := Color(0.35, 0.37, 0.40)
	root.add_child(_box(Vector3(reserved_w, 0.12, reserved_d), Vector3(0, 0.06, 0), stone_dark))
	root.set_meta("reserved_footprint", Vector2(reserved_w, reserved_d))
	root.set_meta("mairie_footprint_cells", Vector2i(8, 7))
	root.add_child(_box(Vector3(width, wall_h, body_d), Vector3(0, base_y + wall_h / 2.0, body_z), stone_dark))
	_add_mairie_stone_cladding(root, Vector3(0, base_y + wall_h / 2.0, body_z), Vector3(width, wall_h, body_d), ["back", "left", "right"], 0.025)
	root.add_child(_box(Vector3(width, wall_h, 0.12), Vector3(0, base_y + wall_h / 2.0, facade_z), stone))
	_add_mairie_stone_cladding(root, Vector3(0, base_y + wall_h / 2.0, facade_z), Vector3(width, wall_h, 0.12), ["front", "left", "right"])
	var steps := 5
	var stair_width := 1.0
	var stair_depth := front_z - facade_z
	var step_depth := stair_depth / float(steps)
	for i in range(steps):
		var step_h := stair_height * float(i + 1) / float(steps)
		var step_z := front_z - (float(i) + 0.5) * step_depth
		root.add_child(_box(Vector3(stair_width, step_h, step_depth + 0.01), Vector3(0, base_y + step_h / 2.0, step_z), stone if i % 2 == 0 else stone_dark))
	var door_h := 0.58
	var door_y := base_y + stair_height + door_h / 2.0
	var door_z := facade_z + 0.09
	root.add_child(_box(Vector3(0.42, door_h, 0.10), Vector3(-0.23, door_y, door_z), black))
	root.add_child(_box(Vector3(0.42, door_h, 0.10), Vector3(0.23, door_y, door_z), black))
	root.add_child(_box(Vector3(1.0, 0.08, 0.12), Vector3(0, base_y + stair_height + door_h + 0.04, door_z), frame))
	for side: float in [-1.0, 1.0]:
		root.add_child(_box(Vector3(0.06, door_h + 0.08, 0.12), Vector3(side * 0.50, base_y + stair_height + (door_h + 0.08) / 2.0, door_z), frame))
		root.add_child(_sphere(Vector3(side * 0.07, door_y, door_z + 0.07), 0.025, Vector3.ONE, Color(0.85, 0.72, 0.35)))
	var window_z := facade_z + 0.09
	var window_w := 0.48
	var window_h := floor_height * 0.58
	var facade_window_x := 0.85
	for floor_index in range(3):
		var window_y := base_y + stair_height + (float(floor_index) + 0.5) * floor_height
		if floor_index != 1:
			for wx in [-facade_window_x, facade_window_x]:
				_add_mairie_window(root, Vector3(wx, window_y, window_z), Vector2(window_w, window_h), "z", 1.0, black, glass)
		for side: float in [-1.0, 1.0]:
			for i in range(3):
				var wz := body_z + (float(i) - 1.0) * body_d / 4.0
				_add_mairie_window(root, Vector3(side * (width / 2.0 + 0.06), window_y, wz), Vector2(window_w, window_h), "x", side, black, glass)
		for wx in [-0.95, 0.0, 0.95]:
			_add_mairie_window(root, Vector3(wx, window_y, body_z - body_d / 2.0 - 0.06), Vector2(window_w, window_h), "z", -1.0, black, glass)
	for floor_index in range(1, 3):
		var band_y := base_y + stair_height + float(floor_index) * floor_height
		root.add_child(_box(Vector3(width + 0.04, 0.04, body_d + 0.04), Vector3(0, band_y, body_z), frame))
	var facade_band_y := base_y + wall_h - 0.12
	root.add_child(_box(Vector3(width + 0.08, 0.025, 0.06), Vector3(0, facade_band_y, facade_z + 0.10), black))
	for side: float in [-1.0, 1.0]:
		root.add_child(_box(Vector3(0.025, facade_band_y, 0.06), Vector3(side * (width / 2.0 + 0.02), base_y + facade_band_y / 2.0, facade_z + 0.10), black))
	var balcony_y := base_y + stair_height + floor_height * 0.85
	var balcony_d := stair_depth * 0.75
	var balcony_z := facade_z + balcony_d / 2.0
	var balcony_w := width
	var balcony_front_z := facade_z + balcony_d
	root.add_child(_box(Vector3(balcony_w, 0.06, balcony_d), Vector3(0, balcony_y - 0.03, balcony_z), stone_dark))
	root.add_child(_box(Vector3(balcony_w, 0.03, 0.03), Vector3(0, balcony_y + 0.12, balcony_front_z), frame))
	for i in range(9):
		var x := -balcony_w / 2.0 + (float(i) + 0.5) * balcony_w / 9.0
		root.add_child(_box(Vector3(0.025, 0.12, 0.025), Vector3(x, balcony_y + 0.06, balcony_front_z), frame))
	for side: float in [-1.0, 1.0]:
		root.add_child(_box(Vector3(0.04, 0.03, balcony_d), Vector3(side * balcony_w / 2.0, balcony_y + 0.12, balcony_z), frame))
		var column_height := maxf(0.12, balcony_y - 0.06)
		root.add_child(_cylinder(Vector3(side * facade_window_x, column_height / 2.0, balcony_z), 0.07, column_height, stone_dark))
	root.set_meta("balcony_height", balcony_y)
	var roof_y := base_y + wall_h
	var roof_w := width + 0.20
	var roof_d := body_d + 0.20
	var ridge_height := 0.45
	var slope_angle := atan2(ridge_height, roof_w / 2.0)
	var slope_len := sqrt(pow(roof_w / 2.0, 2.0) + pow(ridge_height, 2.0))
	for side: float in [-1.0, 1.0]:
		var panel := _box(Vector3(slope_len, 0.08, roof_d), Vector3(side * roof_w / 4.0, roof_y + ridge_height / 2.0, body_z), roof if side < 0.0 else roof_dark)
		panel.rotation.z = -side * slope_angle
		root.add_child(panel)
	root.add_child(_box(Vector3(0.14, 0.10, roof_d + 0.08), Vector3(0, roof_y + ridge_height + 0.04, body_z), ridge))
	var tower_x := 1.15
	var tower_z := -1.0
	var tower_w := 0.62
	var tower_h := 4.3
	root.add_child(_box(Vector3(tower_w, tower_h, tower_w), Vector3(tower_x, base_y + tower_h / 2.0, tower_z), stone))
	root.add_child(_box(Vector3(tower_w + 0.14, 0.16, tower_w + 0.14), Vector3(tower_x, base_y + tower_h, tower_z), frame))
	root.add_child(_box(Vector3(tower_w + 0.10, 0.12, tower_w + 0.10), Vector3(tower_x, base_y + 2.75, tower_z), frame))
	for side: float in [-1.0, 1.0]:
		root.add_child(_box(Vector3(0.28, 0.55, 0.04), Vector3(tower_x, base_y + 3.45, tower_z + side * (tower_w / 2.0 + 0.01)), black))
		root.add_child(_box(Vector3(0.04, 0.55, 0.28), Vector3(tower_x + side * (tower_w / 2.0 + 0.01), base_y + 3.45, tower_z), black))
	root.add_child(_cylinder(Vector3(tower_x, base_y + tower_h + 0.52, tower_z), 0.48, 0.72, roof, Vector3.ZERO, 0.0))
	root.add_child(_cylinder(Vector3(tower_x, base_y + tower_h + 1.02, tower_z), 0.04, 0.45, ridge))
	root.add_child(_sphere(Vector3(tower_x, base_y + 3.45, tower_z + tower_w / 2.0 + 0.05), 0.12, Vector3.ONE, Color(0.85, 0.72, 0.35)))
	root.set_meta("bell_tower_position", Vector3(tower_x, base_y + tower_h, tower_z))
	root.set_meta("front_first_floor_windows_removed", true)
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


func _add_paved_surface(root: Node3D, size: Vector2, center: Vector3, base_height: float = 0.07, spacing: float = 1.0, include_edges: bool = false) -> void:
	root.add_child(_box(Vector3(size.x, base_height, size.y), center, PAVING_BASE_COLOR))
	var joint_y := center.y + base_height / 2.0 + 0.006
	var columns := maxi(1, ceili(size.x / spacing))
	var rows := maxi(1, ceili(size.y / spacing))
	var first_column := 0 if include_edges else 1
	var last_column := columns if include_edges else columns - 1
	for i in range(first_column, last_column + 1):
		var x := center.x - size.x / 2.0 + size.x * float(i) / float(columns)
		root.add_child(_box(Vector3(0.025, 0.012, size.y), Vector3(x, joint_y, center.z), PAVING_JOINT_COLOR))
	var first_row := 0 if include_edges else 1
	var last_row := rows if include_edges else rows - 1
	for j in range(first_row, last_row + 1):
		var z := center.z - size.y / 2.0 + size.y * float(j) / float(rows)
		root.add_child(_box(Vector3(size.x, 0.012, 0.025), Vector3(center.x, joint_y, z), PAVING_JOINT_COLOR))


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
	_add_paved_surface(root, Vector2(reserved, front_depth), Vector3(0, 0.115, front_z), 0.07, 1.0, false)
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


func _new_custom_house(ground: Color) -> Node3D:
	var root := Node3D.new()
	root.add_child(_box(Vector3(4.0, 0.08, 4.0), Vector3(0, 0.04, 0), ground))
	return root


func _add_gable_roof(root: Node3D, width: float, depth: float, y: float, z: float, color: Color, ridge_color: Color) -> void:
	var ridge_height := 0.45
	var slope := atan2(ridge_height, width / 2.0)
	var slope_length := sqrt(pow(width / 2.0, 2.0) + pow(ridge_height, 2.0))
	for side: float in [-1.0, 1.0]:
		var panel := _box(Vector3(slope_length, 0.07, depth), Vector3(side * width / 4.0, y + ridge_height / 2.0, z), color)
		panel.rotation.z = -side * slope
		root.add_child(panel)
	root.add_child(_box(Vector3(0.10, 0.08, depth + 0.04), Vector3(0, y + ridge_height + 0.03, z), ridge_color))


func _add_shutters(root: Node3D, center: Vector3, axis: String, direction: float, color: Color) -> void:
	if axis == "z":
		for side: float in [-1.0, 1.0]:
			root.add_child(_box(Vector3(0.10, 0.45, 0.06), center + Vector3(side * 0.27, 0, direction * 0.02), color))
	else:
		for side: float in [-1.0, 1.0]:
			root.add_child(_box(Vector3(0.06, 0.45, 0.10), center + Vector3(direction * 0.02, 0, side * 0.27), color))


func _add_flower_pot(root: Node3D, pos: Vector3, pot_color: Color, leaf_color: Color) -> void:
	root.add_child(_cylinder(pos + Vector3(0, 0.14, 0), 0.14, 0.24, pot_color))
	root.add_child(_sphere(pos + Vector3(0, 0.38, 0), 0.18, Vector3(1.0, 0.85, 1.0), leaf_color))
	root.add_child(_sphere(pos + Vector3(0.08, 0.48, 0.03), 0.08, Vector3.ONE, Color(0.95, 0.45, 0.65)))


func _add_custom_tree(root: Node3D, pos: Vector3, variant: int) -> void:
	var tree := _make_tree(variant)
	tree.scale = Vector3.ONE * 0.32
	tree.position = pos
	root.add_child(tree)


func _add_fence(root: Node3D, z: float, color: Color) -> void:
	for x in [-1.6, -0.8, 0.0, 0.8, 1.6]:
		root.add_child(_box(Vector3(0.08, 0.58, 0.08), Vector3(x, 0.37, z), color))
	for y in [0.28, 0.50]:
		root.add_child(_box(Vector3(3.35, 0.06, 0.06), Vector3(0, y, z), color))


func _add_garden_path(root: Node3D, color: Color) -> void:
	for i in range(4):
		root.add_child(_box(Vector3(0.55, 0.05, 0.18), Vector3(0, 0.11, 1.05 + float(i) * 0.22), color))


func _add_custom_lamp(root: Node3D, pos: Vector3) -> void:
	root.add_child(_cylinder(pos + Vector3(0, 0.38, 0), 0.035, 0.66, Color(0.20, 0.22, 0.24)))
	root.add_child(_sphere(pos + Vector3(0, 0.76, 0), 0.09, Vector3.ONE, Color(1.0, 0.85, 0.40)))


func make_custom_house(architecture: String) -> Node3D:
	var root: Node3D
	match architecture:
		"familiale":
			root = _make_family_house()
		"contemporaine":
			root = _make_contemporary_house()
		"campagne":
			root = _make_country_house()
		"bourgeoise":
			root = _make_bourgeois_house()
		"mediterraneenne":
			root = _make_mediterranean_house()
		_:
			root = _make_family_house()
	root.set_meta("reserved_footprint", Vector2(4, 4))
	root.set_meta("custom_architecture", architecture)
	return root


func _new_public_building(group: String, cells: int) -> Node3D:
	var root := Node3D.new()
	var grounds := {
		"pompiers": Color(0.55, 0.58, 0.55),
		"police": Color(0.52, 0.57, 0.62),
		"sante": Color(0.62, 0.68, 0.65),
		"education": Color(0.38, 0.58, 0.32)
	}
	root.add_child(_box(Vector3(4.0, 0.08, 4.0), Vector3(0, 0.04, 0), grounds.get(group, Color(0.55, 0.58, 0.55))))
	root.set_meta("reserved_footprint", Vector2(4, 4))
	root.set_meta("public_group", group)
	root.set_meta("public_footprint_cells", Vector2i(cells, cells))
	root.set_meta("front_direction", Vector3(0, 0, 1))
	return root


func _public_sign(root: Node3D, text: String, pos: Vector3, board_color: Color, text_color: Color = Color(0.08, 0.10, 0.12)) -> void:
	var width := minf(2.8, 0.22 * float(text.length()) + 0.25)
	root.add_child(_box(Vector3(width, 0.30, 0.08), pos, board_color))
	var label := Label3D.new()
	label.text = text
	label.font_size = 36
	label.pixel_size = 0.0035
	label.position = pos + Vector3(0, 0, 0.055)
	label.modulate = text_color
	var font := load("res://assets/fonts/Rubik-Bold.ttf") as Font
	if font != null:
		label.font = font
	root.add_child(label)


func _public_garage_door(root: Node3D, center: Vector3, width: float, height: float, frame: Color, door_color: Color) -> void:
	root.add_child(_box(Vector3(width + 0.12, height + 0.12, 0.10), center, frame))
	root.add_child(_box(Vector3(width, height, 0.06), center + Vector3(0, 0, 0.07), door_color))
	for index in range(1, 4):
		var y := center.y - height / 2.0 + height * float(index) / 4.0
		root.add_child(_box(Vector3(width, 0.025, 0.025), Vector3(center.x, y, center.z + 0.11), frame))


func _public_vehicle(root: Node3D, pos: Vector3, color: Color, kind: String = "car") -> void:
	root.add_child(_box(Vector3(0.58, 0.22, 0.30), pos + Vector3(0, 0.20, 0), color))
	root.add_child(_box(Vector3(0.30, 0.18, 0.26), pos + Vector3(-0.06, 0.36, 0), color.lightened(0.12)))
	root.add_child(_box(Vector3(0.20, 0.10, 0.025), pos + Vector3(-0.06, 0.37, 0.14), Color(0.30, 0.55, 0.68)))
	for x in [-0.18, 0.18]:
		for z in [-0.15, 0.15]:
			root.add_child(_cylinder(pos + Vector3(x, 0.12, z), 0.07, 0.05, Color(0.10, 0.11, 0.13), Vector3(90, 0, 0)))
	if kind == "police":
		root.add_child(_box(Vector3(0.24, 0.06, 0.08), pos + Vector3(-0.06, 0.49, 0), Color(0.20, 0.40, 0.90)))
		root.add_child(_box(Vector3(0.12, 0.06, 0.08), pos + Vector3(0.08, 0.49, 0), Color(0.90, 0.20, 0.20)))
	elif kind == "fire":
		root.add_child(_box(Vector3(0.30, 0.06, 0.08), pos + Vector3(-0.06, 0.49, 0), Color(0.98, 0.75, 0.15)))
	elif kind == "ambulance":
		root.add_child(_box(Vector3(0.60, 0.07, 0.31), pos + Vector3(0, 0.25, 0), Color(0.95, 0.95, 0.92)))
		root.add_child(_box(Vector3(0.16, 0.06, 0.32), pos + Vector3(0, 0.25, 0), Color(0.85, 0.20, 0.22)))


func _public_parking(root: Node3D, z: float, xs: Array, color: Color, kind: String = "car") -> void:
	if xs.is_empty():
		return
	var first := float(xs[0]) - 0.36
	var last := float(xs[xs.size() - 1]) + 0.36
	var center_x := (first + last) / 2.0
	_add_paved_surface(root, Vector2(last - first + 0.72, 0.82), Vector3(center_x, 0.11, z), 0.06, 0.75, false)
	for x in xs:
		_public_vehicle(root, Vector3(float(x), 0.12, z), color, kind)
	for index in range(xs.size() + 1):
		var x := first + (last - first) * float(index) / float(xs.size())
		root.add_child(_box(Vector3(0.025, 0.015, 0.72), Vector3(x, 0.16, z), Color(0.95, 0.95, 0.88)))


func _public_barrier(root: Node3D, pos: Vector3, color: Color = Color(0.85, 0.25, 0.20)) -> void:
	for x in [-0.28, 0.28]:
		root.add_child(_box(Vector3(0.06, 0.52, 0.06), pos + Vector3(x, 0.26, 0), Color(0.30, 0.32, 0.34)))
	root.add_child(_box(Vector3(0.68, 0.13, 0.08), pos + Vector3(0, 0.43, 0), color))
	for x in [-0.20, 0.0, 0.20]:
		root.add_child(_box(Vector3(0.08, 0.14, 0.09), pos + Vector3(x, 0.43, 0.005), Color(0.95, 0.95, 0.90)))


func _public_bench(root: Node3D, pos: Vector3, color: Color = Color(0.48, 0.32, 0.20)) -> void:
	root.add_child(_box(Vector3(0.62, 0.08, 0.24), pos + Vector3(0, 0.25, 0), color))
	root.add_child(_box(Vector3(0.62, 0.28, 0.06), pos + Vector3(0, 0.43, -0.10), color))
	for x in [-0.23, 0.23]:
		root.add_child(_box(Vector3(0.06, 0.25, 0.20), pos + Vector3(x, 0.12, 0), Color(0.25, 0.27, 0.28)))


func _public_cross(root: Node3D, pos: Vector3, color: Color = Color(0.85, 0.20, 0.22)) -> void:
	root.add_child(_box(Vector3(0.16, 0.58, 0.08), pos, color))
	root.add_child(_box(Vector3(0.52, 0.16, 0.08), pos, color))


func _public_flag(root: Node3D, pos: Vector3, color: Color) -> void:
	root.add_child(_cylinder(pos + Vector3(0, 0.45, 0), 0.025, 0.90, Color(0.55, 0.57, 0.60)))
	root.add_child(_box(Vector3(0.38, 0.22, 0.035), pos + Vector3(0.19, 0.78, 0), color))


func make_public_service(kind: String, def: Dictionary) -> Node3D:
	var cells := int(def.get("size", 5))
	var root: Node3D
	match kind:
		"caserne_pompiers":
			root = _make_caserne_pompiers(cells)
		"centre_secours_principal":
			root = _make_centre_secours(cells)
		"commissariat_police":
			root = _make_commissariat_police(cells)
		"hotel_de_police":
			root = _make_hotel_de_police(cells)
		"clinique":
			root = _make_clinique(cells)
		"hopital_central":
			root = _make_hopital_central(cells)
		"ecole_primaire":
			root = _make_ecole_primaire(cells)
		"college_public":
			root = _make_college_public(cells)
		"lycee_moderne":
			root = _make_lycee_moderne(cells)
		_:
			root = _make_caserne_pompiers(cells)
	root.name = "Public_" + kind
	root.set_meta("public_service_kind", kind)
	return root


func _make_caserne_pompiers(cells: int) -> Node3D:
	var root := _new_public_building("pompiers", cells)
	var wall := Color(0.82, 0.30, 0.25)
	var dark := Color(0.25, 0.28, 0.32)
	var roof := Color(0.48, 0.16, 0.15)
	var frame := Color(0.16, 0.18, 0.21)
	root.add_child(_box(Vector3(3.0, 1.75, 1.75), Vector3(0, 1.0, -0.55), wall))
	root.add_child(_box(Vector3(3.15, 0.12, 1.90), Vector3(0, 1.93, -0.55), roof))
	for x in [-0.72, 0.72]:
		_public_garage_door(root, Vector3(x, 0.68, 0.36), 0.82, 1.05, frame, dark)
		_public_vehicle(root, Vector3(x, 0.12, 0.50), Color(0.85, 0.25, 0.20), "fire")
		_add_window(root, Vector3(x, 1.52, 0.34), Vector2(0.58, 0.42), "z", 1.0, frame, Color(0.45, 0.70, 0.82), 0.08, 0.04)
	_public_sign(root, "POMPIERS", Vector3(0, 1.82, 0.40), Color(0.96, 0.91, 0.80), roof)
	root.add_child(_box(Vector3(0.55, 2.60, 0.55), Vector3(1.15, 1.45, -1.15), wall))
	root.add_child(_cylinder(Vector3(1.15, 2.88, -1.15), 0.42, 0.35, roof, Vector3.ZERO, 0.0))
	_public_parking(root, 1.35, [-0.75, 0.75], Color(0.85, 0.25, 0.20), "fire")
	_public_barrier(root, Vector3(-1.45, 0.08, 1.58))
	_public_barrier(root, Vector3(1.45, 0.08, 1.58))
	_add_custom_lamp(root, Vector3(-1.65, 0.08, 1.25))
	_add_flower_pot(root, Vector3(1.58, 0.08, 1.35), Color(0.55, 0.30, 0.20), Color(0.25, 0.55, 0.25))
	return root


func _make_centre_secours(cells: int) -> Node3D:
	var root := _new_public_building("pompiers", cells)
	var wall := Color(0.72, 0.25, 0.22)
	var roof := Color(0.40, 0.14, 0.14)
	var frame := Color(0.16, 0.18, 0.22)
	root.add_child(_box(Vector3(3.20, 2.35, 1.90), Vector3(0, 1.30, -0.50), wall))
	root.add_child(_box(Vector3(3.35, 0.14, 2.05), Vector3(0, 2.52, -0.50), roof))
	for x in [-1.0, 0.0, 1.0]:
		_public_garage_door(root, Vector3(x, 0.68, 0.46), 0.68, 1.05, frame, Color(0.20, 0.23, 0.28))
		for y in [1.55, 2.10]:
			_add_window(root, Vector3(x, y, 0.46), Vector2(0.48, 0.38), "z", 1.0, frame, Color(0.45, 0.70, 0.82), 0.08, 0.04)
	root.add_child(_box(Vector3(0.75, 3.60, 0.70), Vector3(0, 1.90, -1.20), wall))
	root.add_child(_cylinder(Vector3(0, 3.82, -1.20), 0.52, 0.40, roof, Vector3.ZERO, 0.0))
	_public_sign(root, "SECOURS", Vector3(0, 2.30, 0.52), Color(0.96, 0.91, 0.80), roof)
	_public_cross(root, Vector3(0, 3.20, -0.84), Color(0.98, 0.85, 0.25))
	_public_parking(root, 1.40, [-1.20, -0.40, 0.40, 1.20], Color(0.85, 0.25, 0.20), "fire")
	_public_barrier(root, Vector3(-1.55, 0.08, 1.68))
	_public_barrier(root, Vector3(1.55, 0.08, 1.68))
	_add_custom_lamp(root, Vector3(-1.70, 0.08, 1.15))
	_add_custom_lamp(root, Vector3(1.70, 0.08, 1.15))
	return root


func _make_commissariat_police(cells: int) -> Node3D:
	var root := _new_public_building("police", cells)
	var wall := Color(0.32, 0.45, 0.68)
	var frame := Color(0.14, 0.18, 0.26)
	var roof := Color(0.20, 0.28, 0.45)
	root.add_child(_box(Vector3(2.90, 1.75, 1.80), Vector3(0, 1.0, -0.50), wall))
	root.add_child(_box(Vector3(3.05, 0.12, 1.95), Vector3(0, 1.93, -0.50), roof))
	root.add_child(_box(Vector3(0.55, 0.95, 0.09), Vector3(0, 0.58, 0.43), frame))
	root.add_child(_box(Vector3(0.40, 0.78, 0.05), Vector3(0, 0.58, 0.49), Color(0.18, 0.25, 0.36)))
	for x in [-0.90, 0.90]:
		_add_window(root, Vector3(x, 0.72, 0.41), Vector2(0.62, 0.62), "z", 1.0, frame, Color(0.48, 0.72, 0.84), 0.08, 0.04)
	for x in [-0.90, 0.0, 0.90]:
		_add_window(root, Vector3(x, 1.48, 0.41), Vector2(0.52, 0.42), "z", 1.0, frame, Color(0.48, 0.72, 0.84), 0.08, 0.04)
	for side: float in [-1.0, 1.0]:
		for z in [-0.85, 0.0]:
			_add_window(root, Vector3(side * 1.46, 1.10, z), Vector2(0.50, 0.55), "x", side, frame, Color(0.48, 0.72, 0.84), 0.08, 0.04)
	root.add_child(_box(Vector3(0.95, 0.08, 0.45), Vector3(0, 1.12, 0.65), roof))
	_public_sign(root, "POLICE", Vector3(0, 1.78, 0.46), Color(0.90, 0.94, 0.98), roof)
	_public_parking(root, 1.35, [0.85], Color(0.25, 0.40, 0.72), "police")
	_public_bench(root, Vector3(-1.05, 0.08, 1.35))
	_public_barrier(root, Vector3(-1.48, 0.08, 1.65), Color(0.25, 0.40, 0.72))
	_add_custom_lamp(root, Vector3(1.60, 0.08, 1.55))
	_add_flower_pot(root, Vector3(-1.55, 0.08, 1.20), Color(0.35, 0.35, 0.38), Color(0.25, 0.55, 0.30))
	return root


func _make_hotel_de_police(cells: int) -> Node3D:
	var root := _new_public_building("police", cells)
	var wall := Color(0.38, 0.50, 0.74)
	var wing := Color(0.30, 0.42, 0.66)
	var frame := Color(0.13, 0.17, 0.25)
	var roof := Color(0.20, 0.28, 0.44)
	root.add_child(_box(Vector3(1.75, 2.45, 1.95), Vector3(0, 1.35, -0.50), wall))
	for side: float in [-1.0, 1.0]:
		root.add_child(_box(Vector3(0.75, 1.75, 1.75), Vector3(side * 1.15, 1.0, -0.55), wing))
		root.add_child(_box(Vector3(0.88, 0.12, 1.88), Vector3(side * 1.15, 1.93, -0.55), roof))
		for y in [0.72, 1.40]:
			_add_window(root, Vector3(side * 1.15, y, 0.34), Vector2(0.46, 0.48), "z", 1.0, frame, Color(0.48, 0.72, 0.84), 0.08, 0.04)
		_add_window(root, Vector3(side * 1.54, 1.10, -0.55), Vector2(0.60, 0.62), "x", side, frame, Color(0.48, 0.72, 0.84), 0.08, 0.04)
	root.add_child(_box(Vector3(1.90, 0.14, 2.10), Vector3(0, 2.62, -0.50), roof))
	root.add_child(_box(Vector3(1.00, 3.40, 0.70), Vector3(0, 1.80, -1.15), wall))
	root.add_child(_box(Vector3(1.15, 0.14, 0.85), Vector3(0, 3.55, -1.15), roof))
	_public_flag(root, Vector3(0, 3.62, -1.15), Color(0.20, 0.35, 0.75))
	root.add_child(_box(Vector3(0.70, 1.15, 0.09), Vector3(0, 0.68, 0.51), frame))
	root.add_child(_box(Vector3(0.52, 0.95, 0.05), Vector3(0, 0.68, 0.57), Color(0.16, 0.23, 0.36)))
	for x in [-0.45, 0.45]:
		for y in [1.55, 2.15]:
			_add_window(root, Vector3(x, y, 0.49), Vector2(0.42, 0.42), "z", 1.0, frame, Color(0.48, 0.72, 0.84), 0.08, 0.04)
	root.add_child(_box(Vector3(1.10, 0.09, 0.55), Vector3(0, 1.32, 0.76), roof))
	_public_sign(root, "POLICE", Vector3(0, 2.28, 0.54), Color(0.92, 0.95, 0.98), roof)
	_public_parking(root, 1.40, [-1.10, 0.0, 1.10], Color(0.25, 0.40, 0.72), "police")
	_public_barrier(root, Vector3(-1.55, 0.08, 1.70), Color(0.25, 0.40, 0.72))
	_public_barrier(root, Vector3(1.55, 0.08, 1.70), Color(0.25, 0.40, 0.72))
	_add_custom_lamp(root, Vector3(-1.70, 0.08, 1.10))
	_add_custom_lamp(root, Vector3(1.70, 0.08, 1.10))
	return root


func _make_clinique(cells: int) -> Node3D:
	var root := _new_public_building("sante", cells)
	var wall := Color(0.92, 0.95, 0.96)
	var upper := Color(0.82, 0.90, 0.93)
	var frame := Color(0.20, 0.28, 0.34)
	var glass := Color(0.42, 0.72, 0.84)
	var roof := Color(0.45, 0.62, 0.70)
	root.add_child(_box(Vector3(2.90, 1.65, 1.80), Vector3(0, 0.95, -0.50), wall))
	root.add_child(_box(Vector3(2.10, 0.65, 1.50), Vector3(0.35, 2.05, -0.55), upper))
	root.add_child(_box(Vector3(3.05, 0.12, 1.95), Vector3(0, 1.83, -0.50), roof))
	root.add_child(_box(Vector3(2.25, 0.10, 1.65), Vector3(0.35, 2.42, -0.55), roof))
	for x in [-0.90, 0.90]:
		_add_window(root, Vector3(x, 0.78, 0.41), Vector2(0.75, 0.72), "z", 1.0, frame, glass, 0.08, 0.04)
	for x in [-0.35, 0.75]:
		_add_window(root, Vector3(x, 2.05, 0.21), Vector2(0.62, 0.45), "z", 1.0, frame, glass, 0.08, 0.04)
	root.add_child(_box(Vector3(0.55, 1.00, 0.09), Vector3(0, 0.58, 0.43), frame))
	root.add_child(_box(Vector3(0.40, 0.82, 0.05), Vector3(0, 0.58, 0.49), Color(0.25, 0.42, 0.52)))
	root.add_child(_box(Vector3(1.05, 0.09, 0.52), Vector3(0, 1.16, 0.68), roof))
	_public_sign(root, "CLINIQUE", Vector3(0, 1.55, 0.46), Color(0.96, 0.98, 0.98), Color(0.75, 0.20, 0.22))
	_public_cross(root, Vector3(1.15, 2.05, 0.23), Color(0.85, 0.20, 0.22))
	for side: float in [-1.0, 1.0]:
		_add_window(root, Vector3(side * 1.46, 1.0, -0.55), Vector2(0.58, 0.62), "x", side, frame, glass, 0.08, 0.04)
	_public_parking(root, 1.40, [0.75], Color(0.92, 0.94, 0.94), "ambulance")
	_public_bench(root, Vector3(-1.05, 0.08, 1.35), Color(0.35, 0.55, 0.65))
	_add_custom_lamp(root, Vector3(-1.60, 0.08, 1.60))
	_add_flower_pot(root, Vector3(1.58, 0.08, 1.30), Color(0.50, 0.55, 0.58), Color(0.25, 0.58, 0.32))
	return root


func _make_hopital_central(cells: int) -> Node3D:
	var root := _new_public_building("sante", cells)
	var wall := Color(0.94, 0.96, 0.97)
	var wing := Color(0.84, 0.91, 0.94)
	var frame := Color(0.20, 0.28, 0.34)
	var glass := Color(0.40, 0.70, 0.84)
	var roof := Color(0.40, 0.58, 0.68)
	root.add_child(_box(Vector3(1.80, 2.75, 1.95), Vector3(0, 1.50, -0.50), wall))
	for side: float in [-1.0, 1.0]:
		root.add_child(_box(Vector3(0.75, 2.10, 1.80), Vector3(side * 1.15, 1.18, -0.55), wing))
		root.add_child(_box(Vector3(0.88, 0.12, 1.95), Vector3(side * 1.15, 2.27, -0.55), roof))
		for y in [0.80, 1.55]:
			_add_window(root, Vector3(side * 1.15, y, 0.36), Vector2(0.46, 0.48), "z", 1.0, frame, glass, 0.08, 0.04)
		_add_window(root, Vector3(side * 1.54, 1.35, -0.55), Vector2(0.64, 0.68), "x", side, frame, glass, 0.08, 0.04)
	root.add_child(_box(Vector3(1.95, 0.14, 2.10), Vector3(0, 2.92, -0.50), roof))
	root.add_child(_box(Vector3(1.20, 3.40, 0.70), Vector3(0, 1.80, -1.20), wall))
	root.add_child(_box(Vector3(1.35, 0.14, 0.85), Vector3(0, 3.55, -1.20), roof))
	root.add_child(_box(Vector3(0.65, 1.10, 0.09), Vector3(0, 0.65, 0.51), frame))
	root.add_child(_box(Vector3(0.48, 0.90, 0.05), Vector3(0, 0.65, 0.57), Color(0.24, 0.40, 0.50)))
	for x in [-0.45, 0.45]:
		for y in [1.55, 2.25]:
			_add_window(root, Vector3(x, y, 0.49), Vector2(0.42, 0.44), "z", 1.0, frame, glass, 0.08, 0.04)
	root.add_child(_box(Vector3(1.15, 0.10, 0.58), Vector3(0, 1.28, 0.78), roof))
	root.add_child(_box(Vector3(0.08, 0.85, 0.55), Vector3(1.55, 0.58, 0.65), frame))
	root.add_child(_box(Vector3(0.05, 0.70, 0.42), Vector3(1.60, 0.58, 0.65), Color(0.24, 0.40, 0.50)))
	root.add_child(_box(Vector3(0.45, 0.07, 0.65), Vector3(1.40, 1.05, 0.65), roof))
	root.add_child(_box(Vector3(0.03, 0.18, 0.18), Vector3(1.63, 0.75, 0.65), Color(0.85, 0.20, 0.22)))
	root.set_meta("ambulance_entrance", true)
	_public_sign(root, "HOPITAL", Vector3(0, 1.92, 0.54), Color(0.96, 0.98, 0.98), Color(0.75, 0.20, 0.22))
	_public_cross(root, Vector3(0, 2.55, 0.54), Color(0.85, 0.20, 0.22))
	_public_cross(root, Vector3(0, 3.05, -0.84), Color(0.85, 0.20, 0.22))
	_public_parking(root, 1.40, [-1.10, 0.0], Color(0.92, 0.94, 0.94), "car")
	_public_vehicle(root, Vector3(1.15, 0.12, 1.40), Color(0.92, 0.94, 0.94), "ambulance")
	root.add_child(_box(Vector3(0.75, 0.03, 0.90), Vector3(1.15, 0.17, 1.40), Color(0.85, 0.25, 0.25)))
	_public_barrier(root, Vector3(-1.55, 0.08, 1.70), Color(0.85, 0.25, 0.25))
	_add_custom_lamp(root, Vector3(-1.70, 0.08, 1.10))
	_add_custom_lamp(root, Vector3(1.70, 0.08, 1.10))
	_add_flower_pot(root, Vector3(-1.55, 0.08, 1.25), Color(0.50, 0.55, 0.58), Color(0.25, 0.58, 0.32))
	return root


func _make_ecole_primaire(cells: int) -> Node3D:
	var root := _new_public_building("education", cells)
	var wall := Color(0.96, 0.76, 0.32)
	var accent := Color(0.85, 0.38, 0.28)
	var roof := Color(0.62, 0.34, 0.22)
	var frame := Color(0.25, 0.25, 0.28)
	root.add_child(_box(Vector3(2.90, 1.55, 1.75), Vector3(0, 0.925, -0.55), wall))
	_add_gable_roof(root, 3.05, 1.90, 1.72, -0.55, roof, Color(0.85, 0.65, 0.35))
	root.add_child(_box(Vector3(0.55, 0.95, 0.09), Vector3(0, 0.58, 0.36), frame))
	root.add_child(_box(Vector3(0.40, 0.78, 0.05), Vector3(0, 0.58, 0.42), Color(0.35, 0.48, 0.58)))
	for x in [-0.90, 0.90]:
		_add_window(root, Vector3(x, 0.68, 0.34), Vector2(0.62, 0.58), "z", 1.0, frame, Color(0.45, 0.72, 0.84), 0.08, 0.04)
		_add_window(root, Vector3(x, 1.30, 0.34), Vector2(0.52, 0.42), "z", 1.0, frame, Color(0.45, 0.72, 0.84), 0.08, 0.04)
	for x in [-1.15, 1.15]:
		root.add_child(_box(Vector3(0.18, 0.55, 0.06), Vector3(x, 0.85, 0.37), accent if x < 0 else Color(0.30, 0.60, 0.75)))
	root.add_child(_box(Vector3(0.95, 0.08, 0.42), Vector3(0, 1.12, 0.55), accent))
	_public_sign(root, "ECOLE", Vector3(0, 1.58, 0.39), Color(0.98, 0.94, 0.80), accent)
	_add_paved_surface(root, Vector2(3.40, 0.85), Vector3(0, 0.11, 1.35), 0.06, 0.85, false)
	root.add_child(_box(Vector3(1.20, 0.05, 0.65), Vector3(-0.70, 0.17, 1.35), Color(0.35, 0.65, 0.38)))
	root.add_child(_cylinder(Vector3(-1.05, 0.55, 1.35), 0.035, 0.75, Color(0.35, 0.38, 0.40)))
	var slide := _box(Vector3(0.32, 0.06, 0.70), Vector3(-0.82, 0.42, 1.48), Color(0.85, 0.35, 0.25))
	slide.rotation.x = deg_to_rad(25)
	root.add_child(slide)
	for x in [0.35, 0.95]:
		root.add_child(_box(Vector3(0.05, 0.65, 0.05), Vector3(x, 0.43, 1.35), Color(0.30, 0.40, 0.50)))
	root.add_child(_box(Vector3(0.65, 0.05, 0.05), Vector3(0.65, 0.75, 1.35), Color(0.30, 0.40, 0.50)))
	for x in [0.48, 0.82]:
		root.add_child(_box(Vector3(0.20, 0.04, 0.18), Vector3(x, 0.42, 1.35), Color(0.85, 0.35, 0.25)))
	_add_fence(root, 1.82, Color(0.75, 0.68, 0.55))
	_add_custom_tree(root, Vector3(-1.45, 0.08, 0.85), 1)
	_add_custom_tree(root, Vector3(1.45, 0.08, 0.85), 3)
	_public_bench(root, Vector3(1.20, 0.08, 1.35), Color(0.55, 0.38, 0.22))
	_add_custom_lamp(root, Vector3(-1.65, 0.08, 1.55))
	_add_flower_pot(root, Vector3(1.58, 0.08, 1.60), Color(0.60, 0.32, 0.20), Color(0.25, 0.60, 0.25))
	return root


func _make_college_public(cells: int) -> Node3D:
	var root := _new_public_building("education", cells)
	var wall := Color(0.45, 0.62, 0.80)
	var wing := Color(0.35, 0.52, 0.72)
	var frame := Color(0.16, 0.22, 0.30)
	var glass := Color(0.45, 0.75, 0.86)
	var roof := Color(0.25, 0.38, 0.55)
	root.add_child(_box(Vector3(1.60, 2.25, 1.65), Vector3(0, 1.25, -0.75), wall))
	for side: float in [-1.0, 1.0]:
		root.add_child(_box(Vector3(0.65, 1.75, 1.65), Vector3(side * 1.20, 1.0, -0.55), wing))
		root.add_child(_box(Vector3(0.78, 0.12, 1.80), Vector3(side * 1.20, 1.93, -0.55), roof))
		for y in [0.75, 1.40]:
			_add_window(root, Vector3(side * 1.20, y, 0.29), Vector2(0.42, 0.46), "z", 1.0, frame, glass, 0.08, 0.04)
		_add_window(root, Vector3(side * 1.54, 1.10, -0.55), Vector2(0.58, 0.62), "x", side, frame, glass, 0.08, 0.04)
	root.add_child(_box(Vector3(1.75, 0.14, 1.80), Vector3(0, 2.42, -0.75), roof))
	root.add_child(_box(Vector3(0.55, 1.00, 0.09), Vector3(0, 0.58, 0.10), frame))
	root.add_child(_box(Vector3(0.40, 0.82, 0.05), Vector3(0, 0.58, 0.16), Color(0.20, 0.35, 0.48)))
	for x in [-0.40, 0.40]:
		_add_window(root, Vector3(x, 1.55, 0.09), Vector2(0.42, 0.44), "z", 1.0, frame, glass, 0.08, 0.04)
	root.add_child(_box(Vector3(1.00, 0.09, 0.48), Vector3(0, 1.15, 0.34), roof))
	_public_sign(root, "COLLEGE", Vector3(0, 1.92, 0.13), Color(0.94, 0.96, 0.98), roof)
	root.add_child(_box(Vector3(1.25, 0.05, 0.75), Vector3(0, 0.17, 1.25), Color(0.35, 0.65, 0.40)))
	for x in [-0.58, 0.58]:
		root.add_child(_box(Vector3(0.025, 0.02, 0.70), Vector3(x, 0.21, 1.25), Color(0.95, 0.95, 0.88)))
	for z in [0.92, 1.58]:
		root.add_child(_box(Vector3(1.20, 0.02, 0.025), Vector3(0, 0.21, z), Color(0.95, 0.95, 0.88)))
	_public_bench(root, Vector3(-1.20, 0.08, 1.25), Color(0.45, 0.35, 0.25))
	_public_bench(root, Vector3(1.20, 0.08, 1.25), Color(0.45, 0.35, 0.25))
	_add_custom_tree(root, Vector3(-1.45, 0.08, 0.75), 2)
	_add_custom_tree(root, Vector3(1.45, 0.08, 0.75), 4)
	_add_custom_lamp(root, Vector3(-1.65, 0.08, 1.60))
	_add_custom_lamp(root, Vector3(1.65, 0.08, 1.60))
	return root


func _make_lycee_moderne(cells: int) -> Node3D:
	var root := _new_public_building("education", cells)
	var left := Color(0.55, 0.62, 0.70)
	var right := Color(0.45, 0.55, 0.65)
	var atrium := Color(0.65, 0.82, 0.90)
	var frame := Color(0.18, 0.24, 0.30)
	var roof := Color(0.30, 0.38, 0.46)
	root.add_child(_box(Vector3(0.75, 2.50, 2.10), Vector3(-1.15, 1.375, -0.45), left))
	root.add_child(_box(Vector3(0.75, 1.95, 2.10), Vector3(1.15, 1.15, -0.45), right))
	root.add_child(_box(Vector3(1.45, 2.20, 1.35), Vector3(0, 1.25, -0.25), atrium))
	root.add_child(_box(Vector3(0.88, 0.14, 2.25), Vector3(-1.15, 2.67, -0.45), roof))
	root.add_child(_box(Vector3(0.88, 0.14, 2.25), Vector3(1.15, 2.12, -0.45), roof))
	root.add_child(_box(Vector3(1.60, 0.14, 1.50), Vector3(0, 2.42, -0.25), roof))
	for side: float in [-1.0, 1.0]:
		var heights := [0.75, 1.45, 2.10] if side < 0 else [0.75, 1.45]
		for y in heights:
			_add_window(root, Vector3(side * 1.15, y, 0.61), Vector2(0.46, 0.46), "z", 1.0, frame, Color(0.45, 0.75, 0.86), 0.08, 0.04)
		_add_window(root, Vector3(side * 1.54, 1.35, -0.45), Vector2(0.70, 0.70), "x", side, frame, Color(0.45, 0.75, 0.86), 0.08, 0.04)
	for x in [-0.50, 0.0, 0.50]:
		root.add_child(_box(Vector3(0.055, 1.55, 0.08), Vector3(x, 1.35, 0.44), frame))
	root.add_child(_box(Vector3(0.70, 1.10, 0.09), Vector3(0, 0.65, 0.45), frame))
	root.add_child(_box(Vector3(0.52, 0.90, 0.05), Vector3(0, 0.65, 0.51), Color(0.20, 0.38, 0.50)))
	root.add_child(_box(Vector3(1.10, 0.10, 0.55), Vector3(0, 1.28, 0.72), roof))
	_public_sign(root, "LYCEE", Vector3(0, 1.88, 0.48), Color(0.94, 0.97, 0.98), roof)
	_add_paved_surface(root, Vector2(3.40, 0.75), Vector3(0, 0.11, 1.40), 0.06, 0.85, false)
	_public_bench(root, Vector3(-0.90, 0.08, 1.35), Color(0.40, 0.45, 0.50))
	_public_bench(root, Vector3(0.90, 0.08, 1.35), Color(0.40, 0.45, 0.50))
	_add_flower_pot(root, Vector3(-1.55, 0.08, 1.35), Color(0.40, 0.42, 0.45), Color(0.25, 0.58, 0.32))
	_add_flower_pot(root, Vector3(1.55, 0.08, 1.35), Color(0.40, 0.42, 0.45), Color(0.25, 0.58, 0.32))
	_add_custom_lamp(root, Vector3(-1.65, 0.08, 1.65))
	_add_custom_lamp(root, Vector3(1.65, 0.08, 1.65))
	return root


func _make_family_house() -> Node3D:
	var root := _new_custom_house(Color(0.32, 0.55, 0.28))
	var wall := Color(0.93, 0.88, 0.76)
	var roof := Color(0.65, 0.30, 0.24)
	var front := 0.65
	root.add_child(_box(Vector3(2.8, 2.2, 2.0), Vector3(0, 1.18, -0.35), wall))
	_add_gable_roof(root, 3.0, 2.3, 2.28, -0.35, roof, Color(0.85, 0.75, 0.62))
	root.add_child(_box(Vector3(0.50, 0.90, 0.09), Vector3(0, 0.53, front + 0.06), Color(0.42, 0.25, 0.15)))
	for y in [0.65, 1.60]:
		for x in [-0.88, 0.88]:
			_add_house_window(root, Vector3(x, y, front + 0.02), "z", 1.0, Color(0.15, 0.15, 0.15), Color(0.55, 0.75, 0.85))
	root.add_child(_box(Vector3(1.0, 0.10, 0.60), Vector3(0, 0.13, 0.95), Color(0.72, 0.68, 0.58)))
	for side: float in [-1.0, 1.0]:
		root.add_child(_box(Vector3(0.08, 1.0, 0.08), Vector3(side * 0.42, 0.58, 1.18), Color(0.55, 0.40, 0.25)))
	root.add_child(_box(Vector3(1.1, 0.10, 0.65), Vector3(0, 1.12, 0.95), roof))
	for side: float in [-1.0, 1.0]:
		root.add_child(_box(Vector3(0.25, 0.35, 0.85), Vector3(side * 1.52, 0.26, 1.25), Color(0.24, 0.48, 0.22)))
		for z in [1.05, 1.40]:
			_add_flower_pot(root, Vector3(side * 1.50, 0.08, z), Color(0.60, 0.32, 0.20), Color(0.25, 0.60, 0.25))
	_add_garden_path(root, Color(0.78, 0.74, 0.64))
	_add_fence(root, 1.82, Color(0.75, 0.68, 0.55))
	return root


func _make_contemporary_house() -> Node3D:
	var root := _new_custom_house(Color(0.56, 0.58, 0.56))
	var concrete := Color(0.72, 0.74, 0.72)
	var wood := Color(0.48, 0.32, 0.20)
	var glass := Color(0.35, 0.62, 0.72)
	root.add_child(_box(Vector3(2.9, 1.25, 2.0), Vector3(0, 0.705, -0.45), concrete))
	root.add_child(_box(Vector3(2.2, 1.20, 1.7), Vector3(0.35, 1.93, -0.55), wood))
	root.add_child(_box(Vector3(3.1, 0.12, 2.2), Vector3(0, 1.38, -0.45), concrete))
	root.add_child(_box(Vector3(2.4, 0.12, 1.9), Vector3(0.35, 2.58, -0.55), concrete))
	for x in [-0.72, 0.72]:
		_add_window(root, Vector3(x, 0.78, 0.57), Vector2(0.85, 0.70), "z", 1.0, Color(0.15, 0.17, 0.18), glass, 0.08, 0.04)
	_add_window(root, Vector3(0.35, 1.95, 0.32), Vector2(1.15, 0.72), "z", 1.0, Color(0.15, 0.17, 0.18), glass, 0.08, 0.04)
	root.add_child(_box(Vector3(2.2, 0.10, 0.55), Vector3(0.35, 1.38, 0.72), concrete))
	for x in [-0.65, 0.35, 1.35]:
		root.add_child(_box(Vector3(0.04, 0.35, 0.04), Vector3(x, 1.60, 0.98), Color(0.20, 0.22, 0.24)))
	root.add_child(_box(Vector3(2.2, 0.04, 0.04), Vector3(0.35, 1.78, 0.98), Color(0.20, 0.22, 0.24)))
	_add_paved_surface(root, Vector2(3.4, 1.0), Vector3(0, 0.12, 1.35), 0.07, 1.0, false)
	_add_flower_pot(root, Vector3(-1.40, 0.08, 1.35), Color(0.30, 0.32, 0.32), Color(0.25, 0.55, 0.30))
	_add_custom_tree(root, Vector3(1.40, 0.08, 1.30), 2)
	_add_custom_lamp(root, Vector3(-1.45, 0.08, 1.65))
	return root


func _make_country_house() -> Node3D:
	var root := _new_custom_house(Color(0.35, 0.52, 0.27))
	var stone := Color(0.72, 0.66, 0.54)
	var roof := Color(0.55, 0.25, 0.18)
	var front := 0.70
	root.add_child(_box(Vector3(2.8, 2.1, 2.1), Vector3(0, 1.13, -0.35), stone))
	_add_gable_roof(root, 3.1, 2.4, 2.18, -0.35, roof, Color(0.35, 0.20, 0.15))
	root.add_child(_box(Vector3(0.20, 0.85, 0.20), Vector3(0.90, 2.65, -0.80), Color(0.40, 0.30, 0.24)))
	root.add_child(_box(Vector3(0.52, 0.92, 0.09), Vector3(0, 0.54, front + 0.06), Color(0.35, 0.20, 0.12)))
	for y in [0.68, 1.55]:
		for x in [-0.85, 0.85]:
			_add_house_window(root, Vector3(x, y, front + 0.02), "z", 1.0, Color(0.25, 0.18, 0.12), Color(0.55, 0.72, 0.78))
			_add_shutters(root, Vector3(x, y, front + 0.03), "z", 1.0, Color(0.30, 0.42, 0.25))
	for side: float in [-1.0, 1.0]:
		root.add_child(_box(Vector3(0.65, 0.25, 0.45), Vector3(side * 1.25, 0.20, 1.25), Color(0.42, 0.28, 0.16)))
		for x in [-0.18, 0.0, 0.18]:
			root.add_child(_sphere(Vector3(side * 1.25 + x, 0.40, 1.25), 0.10, Vector3.ONE, Color(0.90, 0.35 + (x + 0.18), 0.35)))
	_add_garden_path(root, Color(0.62, 0.60, 0.54))
	_add_fence(root, 1.82, Color(0.42, 0.30, 0.18))
	return root


func _make_bourgeois_house() -> Node3D:
	var root := _new_custom_house(Color(0.40, 0.52, 0.32))
	var wall := Color(0.91, 0.86, 0.72)
	var trim := Color(0.72, 0.62, 0.42)
	var roof := Color(0.24, 0.27, 0.32)
	var front := 0.70
	root.add_child(_box(Vector3(3.0, 2.4, 2.1), Vector3(0, 1.28, -0.35), wall))
	_add_gable_roof(root, 3.2, 2.4, 2.48, -0.35, roof, trim)
	for y in [1.20, 2.42]:
		root.add_child(_box(Vector3(3.15, 0.08, 2.20), Vector3(0, y, -0.35), trim))
	root.add_child(_box(Vector3(0.68, 1.10, 0.10), Vector3(0, 0.63, front + 0.06), Color(0.30, 0.18, 0.12)))
	for y in [0.72, 1.65]:
		for x in [-0.95, 0.95]:
			_add_window(root, Vector3(x, y, front + 0.02), Vector2(0.50, 0.62), "z", 1.0, trim, Color(0.45, 0.65, 0.78), 0.10, 0.05)
			root.add_child(_box(Vector3(0.62, 0.06, 0.08), Vector3(x, y + 0.36, front + 0.05), trim))
	root.add_child(_box(Vector3(1.45, 0.10, 0.48), Vector3(0, 1.35, 0.98), trim))
	for x in [-0.65, 0.0, 0.65]:
		root.add_child(_box(Vector3(0.04, 0.35, 0.04), Vector3(x, 1.57, 1.20), trim))
	root.add_child(_box(Vector3(1.45, 0.04, 0.04), Vector3(0, 1.75, 1.20), trim))
	for side: float in [-1.0, 1.0]:
		root.add_child(_box(Vector3(0.30, 0.55, 0.90), Vector3(side * 1.50, 0.36, 1.20), Color(0.20, 0.40, 0.20)))
		_add_flower_pot(root, Vector3(side * 1.35, 0.08, 1.65), Color(0.65, 0.45, 0.25), Color(0.25, 0.50, 0.25))
		_add_custom_lamp(root, Vector3(side * 1.65, 0.08, 1.65))
	_add_garden_path(root, Color(0.78, 0.72, 0.58))
	return root


func _make_mediterranean_house() -> Node3D:
	var root := _new_custom_house(Color(0.72, 0.62, 0.42))
	var wall := Color(0.95, 0.72, 0.48)
	var roof := Color(0.72, 0.25, 0.16)
	var shutter := Color(0.20, 0.42, 0.55)
	var front := 0.65
	root.add_child(_box(Vector3(2.9, 2.2, 2.0), Vector3(0, 1.18, -0.35), wall))
	_add_gable_roof(root, 3.1, 2.3, 2.28, -0.35, roof, Color(0.45, 0.18, 0.12))
	root.add_child(_box(Vector3(0.52, 0.90, 0.09), Vector3(0, 0.53, front + 0.06), Color(0.35, 0.22, 0.14)))
	for y in [0.68, 1.58]:
		for x in [-0.85, 0.85]:
			_add_house_window(root, Vector3(x, y, front + 0.02), "z", 1.0, Color(0.85, 0.80, 0.65), Color(0.45, 0.70, 0.78))
			_add_shutters(root, Vector3(x, y, front + 0.03), "z", 1.0, shutter)
	root.add_child(_box(Vector3(1.25, 0.10, 0.42), Vector3(0, 1.35, 0.90), Color(0.85, 0.75, 0.58)))
	for x in [-0.50, 0.0, 0.50]:
		root.add_child(_box(Vector3(0.04, 0.30, 0.04), Vector3(x, 1.55, 1.10), shutter))
	root.add_child(_box(Vector3(1.25, 0.04, 0.04), Vector3(0, 1.70, 1.10), shutter))
	_add_paved_surface(root, Vector2(3.4, 1.0), Vector3(0, 0.12, 1.35), 0.07, 1.0, false)
	for x in [-1.35, -0.75, 0.75, 1.35]:
		_add_flower_pot(root, Vector3(x, 0.08, 1.60), Color(0.65, 0.30, 0.16), Color(0.25, 0.50, 0.25))
	_add_custom_tree(root, Vector3(1.40, 0.08, 1.20), 5)
	return root


func _new_utility_building(def: Dictionary) -> Node3D:
	var size_x := int(def.get("size_x", 1))
	var size_z := int(def.get("size_z", 1))
	var reserved := Vector2(2, 2) if size_x == 1 and size_z == 1 else Vector2(4, 4.0 * float(size_z) / float(size_x))
	var root := Node3D.new()
	var grounds := {"electricity": Color(0.55, 0.57, 0.60), "water": Color(0.48, 0.60, 0.62), "gas": Color(0.58, 0.55, 0.50)}
	root.add_child(_box(Vector3(reserved.x, 0.08, reserved.y), Vector3(0, 0.04, 0), grounds.get(def["group"], Color(0.55, 0.57, 0.60))))
	root.set_meta("reserved_footprint", reserved)
	root.set_meta("utility_resource", def["group"])
	root.set_meta("utility_footprint_cells", Vector2i(size_x, size_z))
	root.set_meta("front_direction", Vector3(0, 0, 1))
	return root


func _utility_material(color: Color, metallic: float = 0.1, roughness: float = 0.65) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material


func _utility_pipe_x(root: Node3D, x1: float, x2: float, y: float, z: float, radius: float, color: Color) -> void:
	root.add_child(_cylinder(Vector3((x1 + x2) / 2.0, y, z), radius, absf(x2 - x1), color, Vector3(0, 0, 90)))


func _utility_pipe_z(root: Node3D, z1: float, z2: float, x: float, y: float, radius: float, color: Color) -> void:
	root.add_child(_cylinder(Vector3(x, y, (z1 + z2) / 2.0), radius, absf(z2 - z1), color, Vector3(90, 0, 0)))


func _utility_tank(root: Node3D, pos: Vector3, radius: float, height: float, color: Color) -> void:
	root.add_child(_cylinder(pos + Vector3(0, height / 2.0, 0), radius, height, color))
	root.add_child(_cylinder(pos + Vector3(0, height + 0.10, 0), radius * 1.03, 0.20, color.darkened(0.18), Vector3.ZERO, radius * 0.65))
	for y in [0.25, height - 0.20]:
		root.add_child(_cylinder(pos + Vector3(0, y, 0), radius * 1.04, 0.06, color.darkened(0.28)))


func _utility_transformer(root: Node3D, pos: Vector3, color: Color = Color(0.40, 0.45, 0.48)) -> void:
	root.add_child(_box(Vector3(0.55, 0.45, 0.42), pos + Vector3(0, 0.25, 0), color))
	for x in [-0.17, 0.17]:
		root.add_child(_cylinder(pos + Vector3(x, 0.58, 0), 0.045, 0.22, Color(0.85, 0.82, 0.68)))
	_utility_pipe_x(root, pos.x - 0.45, pos.x + 0.45, pos.y + 0.18, pos.z + 0.24, 0.025, Color(0.25, 0.27, 0.28))


func _utility_fence(root: Node3D, half_x: float, back_z: float, front_z: float, color: Color = Color(0.30, 0.33, 0.34)) -> void:
	for x in [-half_x, half_x]:
		for z in [back_z, 0.0, front_z]:
			root.add_child(_box(Vector3(0.055, 0.65, 0.055), Vector3(x, 0.36, z), color))
		for y in [0.30, 0.55]:
			root.add_child(_box(Vector3(0.045, 0.045, front_z - back_z), Vector3(x, y, (front_z + back_z) / 2.0), color))
	for z in [back_z, front_z]:
		for y in [0.30, 0.55]:
			root.add_child(_box(Vector3(half_x * 2.0, 0.045, 0.045), Vector3(0, y, z), color))


func make_utility(kind: String, def: Dictionary) -> Node3D:
	var root: Node3D
	match kind:
		"eolienne":
			root = _make_eolienne(def)
		"centrale_electrique":
			root = _make_centrale_electrique(def)
		"champ_solaire":
			root = _make_champ_solaire(def)
		"usine_nucleaire":
			root = _make_usine_nucleaire(def)
		"chateau_eau":
			root = _make_chateau_eau(def)
		"reservoir_eau":
			root = _make_reservoir_eau(def)
		"station_compression_gaz":
			root = _make_station_compression(def)
		"terminal_gazier":
			root = _make_terminal_gazier(def)
		_:
			root = _make_eolienne(def)
	root.name = "Utility_" + kind
	root.set_meta("utility_kind", kind)
	return root


func _make_eolienne(def: Dictionary) -> Node3D:
	var root := _new_utility_building(def)
	var metal := Color(0.72, 0.76, 0.78)
	var dark := Color(0.25, 0.29, 0.32)
	root.add_child(_cylinder(Vector3(0, 0.16, 0), 0.58, 0.28, Color(0.62, 0.62, 0.58)))
	root.add_child(_cylinder(Vector3(0, 1.75, 0), 0.10, 3.30, metal, Vector3.ZERO, 0.065))
	root.add_child(_box(Vector3(0.48, 0.24, 0.34), Vector3(0, 3.48, 0), metal))
	root.add_child(_cylinder(Vector3(0, 3.48, 0.20), 0.13, 0.18, dark, Vector3(90, 0, 0)))
	var rotor := Node3D.new()
	rotor.position = Vector3(0, 3.48, 0.31)
	root.add_child(rotor)
	for angle in [0.0, 120.0, 240.0]:
		var pivot := Node3D.new()
		pivot.rotation_degrees.z = angle
		rotor.add_child(pivot)
		pivot.add_child(_box(Vector3(0.11, 0.68, 0.055), Vector3(0, 0.34, 0), Color(0.92, 0.94, 0.93)))
	root.set_meta("animated", true)
	root.set_meta("wind_rotor", rotor)
	return root


func _make_centrale_electrique(def: Dictionary) -> Node3D:
	var root := _new_utility_building(def)
	var wall := Color(0.48, 0.51, 0.54)
	var dark := Color(0.24, 0.27, 0.30)
	var yellow := Color(0.90, 0.72, 0.20)
	root.add_child(_box(Vector3(2.80, 1.40, 1.80), Vector3(0, 0.78, -0.55), wall))
	root.add_child(_box(Vector3(2.95, 0.12, 1.95), Vector3(0, 1.54, -0.55), dark))
	for x in [-0.90, 0.90]:
		root.add_child(_cylinder(Vector3(x, 1.55, -1.10), 0.17, 2.70, Color(0.62, 0.62, 0.58)))
		root.add_child(_cylinder(Vector3(x, 2.93, -1.10), 0.21, 0.16, dark))
		root.add_child(_cylinder(Vector3(x, 0.72, 0.40), 0.34, 0.65, yellow, Vector3(90, 0, 0)))
	for x in [-1.40, 1.40]:
		_utility_transformer(root, Vector3(x, 0.08, 0.90))
	_utility_pipe_x(root, -1.35, 1.35, 0.32, 1.25, 0.045, dark)
	root.add_child(_box(Vector3(0.60, 0.85, 0.08), Vector3(0, 0.50, 0.38), dark))
	_public_sign(root, "CENTRALE", Vector3(0, 1.35, 0.40), yellow, dark)
	_add_paved_surface(root, Vector2(3.4, 0.70), Vector3(0, 0.11, 1.35), 0.06, 0.85, false)
	_utility_fence(root, 1.85, -1.85, 1.85)
	return root


func _make_champ_solaire(def: Dictionary) -> Node3D:
	var root := _new_utility_building(def)
	var metal := Color(0.42, 0.46, 0.50)
	var panel_color := Color(0.12, 0.28, 0.48)
	for z in [-1.10, 0.0, 1.10]:
		for x in [-1.20, 0.0, 1.20]:
			root.add_child(_box(Vector3(0.08, 0.42, 0.08), Vector3(x, 0.29, z), metal))
			var panel := _box(Vector3(0.85, 0.06, 0.55), Vector3(x, 0.55, z), panel_color)
			panel.rotation.x = deg_to_rad(25)
			panel.material_override = _utility_material(panel_color, 0.65, 0.20)
			root.add_child(panel)
	root.add_child(_box(Vector3(0.85, 0.65, 0.50), Vector3(0, 0.40, -1.65), Color(0.72, 0.74, 0.72)))
	_utility_transformer(root, Vector3(1.40, 0.08, -1.55))
	_add_paved_surface(root, Vector2(3.40, 0.45), Vector3(0, 0.11, 1.70), 0.05, 0.75, false)
	return root


func _make_usine_nucleaire(def: Dictionary) -> Node3D:
	var root := _new_utility_building(def)
	var wall := Color(0.66, 0.68, 0.66)
	var dark := Color(0.30, 0.33, 0.34)
	var tower := Color(0.78, 0.79, 0.74)
	root.add_child(_box(Vector3(2.80, 1.80, 2.00), Vector3(0, 0.98, -0.65), wall))
	root.add_child(_box(Vector3(2.95, 0.14, 2.15), Vector3(0, 1.94, -0.65), dark))
	for x in [-1.05, 1.05]:
		root.add_child(_cylinder(Vector3(x, 1.55, -1.35), 0.52, 2.80, tower, Vector3.ZERO, 0.34))
		root.add_child(_cylinder(Vector3(x, 2.98, -1.35), 0.36, 0.16, dark))
	root.add_child(_box(Vector3(1.00, 0.85, 0.50), Vector3(0, 0.50, -1.95), wall))
	for x in [-1.20, 1.20]:
		_utility_transformer(root, Vector3(x, 0.08, 1.10))
	_utility_pipe_x(root, -1.45, 1.45, 0.35, 1.65, 0.05, dark)
	root.add_child(_box(Vector3(0.75, 1.00, 0.08), Vector3(0, 0.58, 0.38), dark))
	_public_sign(root, "NUCLÉAIRE", Vector3(0, 1.65, 0.40), Color(0.90, 0.75, 0.20), dark)
	_utility_fence(root, 1.85, -2.25, 2.25)
	root.add_child(_box(Vector3(1.10, 0.10, 0.18), Vector3(0, 0.65, 2.15), Color(0.85, 0.25, 0.20)))
	return root


func _make_chateau_eau(def: Dictionary) -> Node3D:
	var root := _new_utility_building(def)
	var concrete := Color(0.72, 0.73, 0.70)
	var blue := Color(0.20, 0.48, 0.72)
	root.add_child(_cylinder(Vector3(0, 0.15, 0), 0.85, 0.26, concrete))
	for x in [-0.62, 0.62]:
		for z in [-0.62, 0.62]:
			root.add_child(_cylinder(Vector3(x, 1.20, z), 0.10, 2.10, concrete, Vector3.ZERO, 0.075))
	root.add_child(_box(Vector3(1.65, 0.12, 1.65), Vector3(0, 2.05, 0), Color(0.48, 0.50, 0.50)))
	root.add_child(_cylinder(Vector3(0, 1.25, 0), 0.20, 2.20, concrete, Vector3.ZERO, 0.15))
	_utility_tank(root, Vector3(0, 2.65, 0), 0.82, 0.95, blue)
	for y in [0.85, 1.20, 1.55, 1.90, 2.25]:
		root.add_child(_box(Vector3(0.38, 0.035, 0.035), Vector3(-0.72, y, 0.20), Color(0.30, 0.32, 0.33)))
	for y in [0.75, 2.10]:
		root.add_child(_box(Vector3(0.035, 1.35, 0.035), Vector3(-0.93, y, 0.20), Color(0.30, 0.32, 0.33)))
	_utility_pipe_z(root, -0.70, 0.85, 0.45, 0.35, 0.065, blue)
	root.add_child(_cylinder(Vector3(0.45, 0.48, 0.75), 0.15, 0.08, Color(0.85, 0.30, 0.20), Vector3(90, 0, 0)))
	_public_sign(root, "EAU", Vector3(0, 3.20, 0.84), Color(0.90, 0.95, 0.98), blue)
	return root


func _make_reservoir_eau(def: Dictionary) -> Node3D:
	var root := _new_utility_building(def)
	var blue := Color(0.24, 0.52, 0.74)
	var wall := Color(0.72, 0.76, 0.75)
	var dark := Color(0.28, 0.32, 0.34)
	for x in [-0.85, 0.85]:
		_utility_tank(root, Vector3(x, 0.10, -1.0), 0.70, 1.35, blue)
		_utility_pipe_z(root, -1.0, 1.25, x, 0.35, 0.065, dark)
		root.add_child(_cylinder(Vector3(x, 0.65, 0.35), 0.16, 0.10, Color(0.85, 0.30, 0.20), Vector3(90, 0, 0)))
	root.add_child(_box(Vector3(1.50, 0.85, 1.00), Vector3(0, 0.50, 1.25), wall))
	root.add_child(_box(Vector3(1.62, 0.10, 1.12), Vector3(0, 0.98, 1.25), dark))
	_utility_transformer(root, Vector3(1.40, 0.08, 0.65))
	_utility_pipe_x(root, -1.40, 1.40, 0.32, 1.85, 0.055, dark)
	_public_sign(root, "EAU", Vector3(0, 0.82, 1.78), Color(0.90, 0.95, 0.98), blue)
	_utility_fence(root, 1.85, -2.75, 2.75)
	return root


func _make_station_compression(def: Dictionary) -> Node3D:
	var root := _new_utility_building(def)
	var wall := Color(0.62, 0.60, 0.54)
	var dark := Color(0.27, 0.29, 0.30)
	var orange := Color(0.85, 0.48, 0.18)
	root.add_child(_box(Vector3(1.80, 1.00, 1.30), Vector3(0, 0.58, -0.65), wall))
	root.add_child(_box(Vector3(1.92, 0.10, 1.42), Vector3(0, 1.13, -0.65), dark))
	for x in [-0.55, 0.55]:
		root.add_child(_cylinder(Vector3(x, 0.62, 0.10), 0.30, 0.65, orange, Vector3(90, 0, 0)))
		_utility_pipe_z(root, -0.60, 1.25, x, 0.30, 0.055, dark)
		root.add_child(_cylinder(Vector3(x, 0.85, 0.45), 0.13, 0.08, Color(0.85, 0.25, 0.20), Vector3(90, 0, 0)))
	_utility_pipe_x(root, -1.45, 1.45, 0.32, 1.25, 0.065, dark)
	root.add_child(_box(Vector3(0.65, 0.70, 0.55), Vector3(1.35, 0.43, -1.35), wall))
	_public_sign(root, "GAZ", Vector3(0, 1.02, 0.03), orange, dark)
	_utility_fence(root, 1.85, -1.85, 1.85)
	return root


func _make_terminal_gazier(def: Dictionary) -> Node3D:
	var root := _new_utility_building(def)
	var wall := Color(0.66, 0.64, 0.58)
	var dark := Color(0.27, 0.29, 0.30)
	var orange := Color(0.82, 0.45, 0.16)
	for x in [-1.10, 0.0, 1.10]:
		_utility_tank(root, Vector3(x, 0.10, -1.10), 0.48, 1.40, Color(0.72, 0.72, 0.66))
		_utility_pipe_z(root, -1.10, 1.35, x, 0.32, 0.055, dark)
	root.add_child(_box(Vector3(2.40, 1.00, 1.10), Vector3(0, 0.58, 0.35), wall))
	root.add_child(_box(Vector3(2.52, 0.10, 1.22), Vector3(0, 1.13, 0.35), dark))
	root.add_child(_box(Vector3(1.20, 0.75, 0.65), Vector3(0, 0.45, 1.65), wall))
	_utility_transformer(root, Vector3(1.40, 0.08, 0.75))
	_utility_pipe_x(root, -1.45, 1.45, 0.32, 1.35, 0.065, dark)
	_public_sign(root, "TERMINAL", Vector3(0, 1.00, 0.93), orange, dark)
	_utility_fence(root, 1.85, -2.45, 2.45)
	root.add_child(_box(Vector3(1.10, 0.10, 0.18), Vector3(0, 0.65, 2.35), Color(0.85, 0.25, 0.20)))
	return root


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


func _make_paved_road_shape(_shape: String) -> Node3D:
	var root := Node3D.new()
	_add_paved_surface(root, Vector2(BUILD_CELL * 2.0, BUILD_CELL * 2.0), Vector3(0, 0.05, 0), 0.10, 1.0, true)
	root.set_meta("continuous_surface", true)
	return root


func make_route() -> Node3D:
	return make_route_shape("straight")


func make_route_shape(shape: String, kind: String = "route") -> Node3D:
	if kind == "chemin":
		match shape:
			"curve":
				return _with_pick_aabb(_make_chemin_curve())
			"tee":
				return _with_pick_aabb(_make_chemin_tee())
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
	if kind == "pave":
		return _with_pick_aabb(_make_paved_road_shape(shape))
	match shape:
		"curve":
			return _with_pick_aabb(_make_route_curve())
		"tee":
			return _with_pick_aabb(_make_route_tee())
		"intersection":
			return _with_pick_aabb(_make_route_intersection())
		_:
			return _with_pick_aabb(_make_route_straight())


func make_river_segment() -> Node3D:
	var root := Node3D.new()
	root.add_child(_box(Vector3(4.0, 0.10, 4.0), Vector3(0, 0.02, 0), Color(0.16, 0.48, 0.72)))
	root.add_child(_box(Vector3(4.0, 0.08, 0.22), Vector3(0, 0.08, -1.9), Color(0.76, 0.70, 0.52)))
	root.add_child(_box(Vector3(4.0, 0.08, 0.22), Vector3(0, 0.08, 1.9), Color(0.76, 0.70, 0.52)))
	root.set_meta("river_segment", true)
	return _with_pick_aabb(root)


func make_river_network(cell_offsets: Dictionary, river_cells: Dictionary) -> Node3D:
	var root := Node3D.new()
	var directions := {
		Vector2i(0, -1): Vector3(0, 0, -BUILD_CELL / 2.0 + 0.1),
		Vector2i(1, 0): Vector3(BUILD_CELL / 2.0 - 0.1, 0, 0),
		Vector2i(0, 1): Vector3(0, 0, BUILD_CELL / 2.0 - 0.1),
		Vector2i(-1, 0): Vector3(-BUILD_CELL / 2.0 + 0.1, 0, 0)
	}
	for cell in cell_offsets:
		var offset: Vector3 = cell_offsets[cell]
		root.add_child(_box(Vector3(BUILD_CELL, 0.10, BUILD_CELL), offset + Vector3(0, 0.02, 0), Color(0.16, 0.48, 0.72)))
		for direction in directions:
			if river_cells.has(cell + direction):
				continue
			var bank_offset: Vector3 = offset + directions[direction] + Vector3(0, 0.08, 0)
			var bank_size := Vector3(BUILD_CELL, 0.08, 0.22) if direction.x == 0 else Vector3(0.22, 0.08, BUILD_CELL)
			root.add_child(_box(bank_size, bank_offset, Color(0.76, 0.70, 0.52)))
	root.set_meta("river_segment", true)
	return _with_pick_aabb(root)


func make_bridge(shape: String = "straight", kind: String = "route") -> Node3D:
	var root := make_route_shape(shape, kind)
	if shape == "straight":
		for x in [-1.75, 1.75]:
			root.add_child(_box(Vector3(0.12, 0.42, 4.0), Vector3(x, 0.32, 0), Color(0.42, 0.45, 0.47)))
			for z in [-1.5, 0.0, 1.5]:
				root.add_child(_cylinder(Vector3(x, -0.45, z), 0.12, 1.0, Color(0.35, 0.38, 0.40)))
	else:
		for z in [-1.5, 1.5]:
			root.add_child(_cylinder(Vector3(0, -0.45, z), 0.12, 1.0, Color(0.35, 0.38, 0.40)))
	root.set_meta("bridge", true)
	return root


func _make_chemin_straight() -> Node3D:
	var root := _make_route_straight()
	_recolor_route_surface(root, Color(0.55, 0.42, 0.28))
	root.set_meta("road_kind", "chemin")
	return root


func _make_chemin_curve() -> Node3D:
	var root := _make_route_curve()
	_recolor_route_surface(root, Color(0.55, 0.42, 0.28))
	root.set_meta("road_kind", "chemin")
	return root


func _make_chemin_tee() -> Node3D:
	var root := _make_route_tee()
	_recolor_route_surface(root, Color(0.55, 0.42, 0.28))
	root.set_meta("road_kind", "chemin")
	return root


func _make_chemin_intersection() -> Node3D:
	var root := _make_route_intersection()
	_recolor_route_surface(root, Color(0.55, 0.42, 0.28))
	root.set_meta("road_kind", "chemin")
	return root


func _recolor_route_surface(root: Node3D, color: Color) -> void:
	for child in root.get_children():
		if child is MeshInstance3D and bool(child.get_meta("road_surface", false)):
			child.material_override = _material(color)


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
			root.add_child(_box(Vector3(tile_size, 0.03, tile_size), Vector3(tx, 0.21, tz), tile_color))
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
			root.add_child(_box(Vector3(tile_size, 0.03, tile_size), Vector3(tx, 0.21, tz), tile_color))
	return root


func _make_route_straight() -> Node3D:
	var root := Node3D.new()
	var full := BUILD_CELL * 2.0
	_route_surface(root, full)
	var transforms := _route_dotted_transforms(Vector3(0, 0, -full / 2.0), Vector3(0, 0, full / 2.0))
	_route_marking_batch(root, transforms, "center")
	root.set_meta("route_ports", ["N", "S"])
	root.set_meta("road_kind", "route")
	return root


func _make_route_curve() -> Node3D:
	var root := Node3D.new()
	var full := BUILD_CELL * 2.0
	_route_surface(root, full)
	var center := Vector3(-full / 2.0, 0, -full / 2.0)
	var radius := full / 2.0
	var transforms := _route_arc_dashed_transforms(center, radius, 0.0, PI / 2.0)
	_route_marking_batch(root, transforms, "center")
	root.set_meta("route_ports", ["N", "W"])
	root.set_meta("curve_center", center)
	root.set_meta("curve_radius", radius)
	root.set_meta("road_kind", "route")
	return root


func _make_route_tee() -> Node3D:
	return _make_route_junction(["N", "E", "W"])


func _make_route_intersection() -> Node3D:
	return _make_route_junction(["N", "E", "S", "W"])


func _route_surface(root: Node3D, full: float) -> void:
	var surface := _box(Vector3(full, 0.10, full), Vector3(0, 0.05, 0), Color(0.20, 0.22, 0.25))
	surface.set_meta("road_surface", true)
	root.add_child(surface)
	root.set_meta("continuous_surface", true)
	root.set_meta("lane_count", 2)
	root.set_meta("road_width", full)
	root.set_meta("lane_offset", full / 4.0)
	root.set_meta("center_line", "dotted")


func _route_dash_transform(p0: Vector3, p1: Vector3, width: float = 0.10) -> Transform3D:
	var delta := p1 - p0
	var length := delta.length()
	if length <= 0.001:
		return Transform3D.IDENTITY
	var angle := atan2(delta.x, delta.z)
	var basis := Basis.from_euler(Vector3(0, angle, 0)) * Basis.from_scale(Vector3(width, 0.025, length * 1.08))
	return Transform3D(basis, (p0 + p1) * 0.5 + Vector3(0, 0.125, 0))


func _route_dotted_transforms(start: Vector3, end: Vector3) -> Array:
	var transforms: Array = []
	var delta := end - start
	var length := delta.length()
	if length <= 0.001:
		return transforms
	var direction := delta / length
	var period := 0.50
	var dash := 0.30
	var count := maxi(1, ceili(length / period))
	for i in range(count):
		var center_distance := (float(i) + 0.5) * period
		if center_distance > length:
			continue
		var p0 := start + direction * maxf(0.0, center_distance - dash * 0.5)
		var p1 := start + direction * minf(length, center_distance + dash * 0.5)
		transforms.append(_route_dash_transform(p0, p1))
	return transforms


func _route_arc_dashed_transforms(center: Vector3, radius: float, start_angle: float, end_angle: float) -> Array:
	var transforms: Array = []
	var arc_length := absf(end_angle - start_angle) * radius
	var count := maxi(1, ceili(arc_length / 0.50))
	var step := (end_angle - start_angle) / float(count)
	var dash_angle := minf(0.30 / radius, step * 0.72)
	for i in range(count):
		var middle := start_angle + (float(i) + 0.5) * step
		var a0 := middle - dash_angle * 0.5
		var a1 := middle + dash_angle * 0.5
		var p0 := center + Vector3(cos(a0) * radius, 0, sin(a0) * radius)
		var p1 := center + Vector3(cos(a1) * radius, 0, sin(a1) * radius)
		transforms.append(_route_dash_transform(p0, p1))
	return transforms


func _route_marking_batch(root: Node3D, transforms: Array, marking: String) -> void:
	if transforms.is_empty():
		return
	var batch := _multi_mesh(transforms, Color(0.95, 0.95, 0.90))
	batch.set_meta("road_marking", marking)
	batch.set_meta("dash_count", transforms.size())
	root.add_child(batch)


func _make_route_junction(ports: Array) -> Node3D:
	var root := Node3D.new()
	var full := BUILD_CELL * 2.0
	_route_surface(root, full)
	var transforms: Array = []
	var junction := 0.65
	if ports.has("N"):
		transforms.append_array(_route_dotted_transforms(Vector3(0, 0, -full / 2.0), Vector3(0, 0, -junction)))
	if ports.has("S"):
		transforms.append_array(_route_dotted_transforms(Vector3(0, 0, junction), Vector3(0, 0, full / 2.0)))
	if ports.has("E"):
		transforms.append_array(_route_dotted_transforms(Vector3(junction, 0, 0), Vector3(full / 2.0, 0, 0)))
	if ports.has("W"):
		transforms.append_array(_route_dotted_transforms(Vector3(-full / 2.0, 0, 0), Vector3(-junction, 0, 0)))
	for i in range(12):
		var a0 := TAU * float(i) / 12.0
		var a1 := TAU * (float(i) + 0.58) / 12.0
		var p0 := Vector3(cos(a0) * 0.45, 0, sin(a0) * 0.45)
		var p1 := Vector3(cos(a1) * 0.45, 0, sin(a1) * 0.45)
		transforms.append(_route_dash_transform(p0, p1))
	_route_marking_batch(root, transforms, "center")
	root.set_meta("route_ports", ports)
	root.set_meta("junction_radius", junction)
	root.set_meta("center_line", "junction_dotted")
	root.set_meta("road_kind", "route")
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
