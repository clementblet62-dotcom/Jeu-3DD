extends RefCounted

const RESIDENCE_ROWS := [
	["residence_traditionnelle", "Résidence traditionnelle", 5, 5, 3, 12, 36, 1800000, 1, 0],
	["residence_contemporaine", "Résidence contemporaine", 5, 6, 4, 20, 64, 2200000, 2, 1],
	["residence_mediterraneenne", "Résidence méditerranéenne", 5, 5, 3, 12, 42, 2000000, 2, 2],
	["residence_bourgeoise", "Résidence bourgeoise", 6, 5, 4, 20, 72, 2800000, 4, 3],
	["residence_japonaise", "Résidence japonaise", 5, 6, 4, 20, 68, 2400000, 5, 4],
	["residence_urbaine", "Résidence urbaine", 6, 7, 6, 36, 150, 4000000, 6, 5],
	["residence_briques", "Résidence en briques", 7, 6, 6, 36, 156, 4500000, 7, 6],
	["residence_standing", "Résidence de standing", 7, 7, 7, 42, 220, 6500000, 8, 7],
	["residence_ecologique", "Résidence écologique", 6, 8, 6, 36, 168, 5500000, 9, 8],
	["residence_cour_interieure", "Résidence avec cour intérieure", 8, 7, 5, 40, 180, 6000000, 10, 9],
	["residence_moderne", "Grande résidence moderne", 8, 8, 9, 72, 420, 10000000, 12, 10],
	["residence_luxe", "Résidence de luxe", 8, 9, 11, 88, 570, 14000000, 14, 11],
	["residence_collective", "Résidence collective", 9, 8, 10, 100, 650, 13000000, 16, 12],
	["residence_terrasses", "Résidence à terrasses étagées", 9, 10, 8, 64, 400, 13000000, 18, 13],
	["grand_ensemble_residentiel", "Grand ensemble résidentiel", 10, 10, 12, 120, 800, 18000000, 20, 14]
]

const URBAN_GROUPS := [
	["arbres", "Arbres", [
		["Chêne majestueux", 1, 1], ["Érable rouge", 1, 1], ["Bouleau blanc", 1, 1], ["Saule pleureur", 1, 1], ["Cerisier japonais", 1, 1],
		["Magnolia fleuri", 1, 1], ["Pin parasol", 1, 1], ["Cyprès méditerranéen", 1, 1], ["Sapin classique", 1, 1], ["Cèdre majestueux", 1, 1],
		["Palmier tropical", 1, 1], ["Olivier ancien", 1, 1], ["Peuplier élancé", 1, 1], ["Hêtre pourpre", 1, 1], ["Acacia", 1, 1],
		["Ginkgo biloba", 1, 1], ["Pommier fruitier", 1, 1], ["Cerisier fruitier", 1, 1], ["Eucalyptus", 1, 1], ["Séquoia géant", 1, 1]
	]],
	["fleurs", "Fleurs et végétation", [
		["Massif de roses", 1, 1], ["Massif de tulipes", 1, 1], ["Massif de lavande", 1, 1], ["Massif de tournesols", 1, 1], ["Massif de coquelicots", 1, 1],
		["Hortensias", 1, 1], ["Buisson fleuri blanc", 1, 1], ["Buisson fleuri rose", 1, 1], ["Bambou décoratif", 1, 1], ["Petit massif de fougères", 1, 1],
		["Plantes méditerranéennes", 1, 1], ["Graminées ornementales", 1, 1], ["Petit buisson taillé en boule", 1, 1], ["Agave décoratif", 1, 1], ["Parterre de fleurs multicolores", 1, 1]
	]],
	["haies", "Haies et buissons", [
		["Haie classique taillée", 1, 3], ["Haie basse fleurie", 1, 2], ["Haie dense de jardin", 1, 3], ["Haie méditerranéenne", 1, 2], ["Rangée de petits cyprès", 1, 3],
		["Plantation de bambous", 1, 3], ["Alignement de buissons ronds", 1, 3], ["Massif de plantes tropicales", 1, 2], ["Massif de conifères nains", 1, 2], ["Composition végétale contemporaine", 1, 3]
	]],
	["petits_espaces", "Petits espaces verts", [
		["Petit jardin fleuri", 2, 2], ["Mini-square urbain", 2, 2], ["Jardin japonais miniature", 2, 2], ["Petit jardin méditerranéen", 2, 2], ["Espace vert avec banc et arbre", 2, 3],
		["Petit jardin avec fontaine", 2, 2], ["Jardin de rosiers", 2, 2], ["Petit jardin contemporain", 2, 3], ["Jardin naturel avec pierres", 2, 2], ["Petit espace vert avec pergola", 2, 3]
	]],
	["parcs_quartier", "Parcs de quartier", [
		["Parc municipal classique", 3, 3], ["Parc français symétrique", 3, 4], ["Parc japonais", 4, 4], ["Parc méditerranéen", 4, 4], ["Parc contemporain", 4, 5],
		["Parc naturel", 4, 5], ["Parc romantique", 4, 6], ["Parc tropical", 4, 6], ["Parc familial", 4, 4], ["Parc écologique", 4, 5]
	]],
	["grands_parcs", "Grands parcs", [
		["Grand parc central avec fontaine", 5, 5], ["Jardin botanique", 5, 6], ["Parc paysager avec étang et pont", 6, 6], ["Grand parc urbain", 6, 8], ["Parc familial avec jeux", 6, 6],
		["Parc japonais traditionnel", 7, 7], ["Grand jardin à la française", 7, 7], ["Parc naturel avec sentiers", 7, 7]
	]],
	["places", "Places publiques", [
		["Place avec fontaine centrale", 3, 3], ["Place pavée avec jardinières", 3, 3], ["Place avec monument et bancs", 3, 4], ["Petite place méditerranéenne", 2, 2], ["Place moderne avec bassin", 4, 4],
		["Place avec sculpture contemporaine", 3, 3], ["Esplanade avec arbres alignés", 4, 4], ["Place avec horloge monumentale", 3, 4], ["Place fleurie avec pergola", 4, 4], ["Petite place piétonne", 2, 2]
	]],
	["mobilier", "Mobilier urbain", [
		["Banc classique", 1, 2], ["Banc contemporain", 1, 2], ["Banc circulaire autour d'un arbre", 2, 2], ["Poubelle urbaine", 1, 1], ["Fontaine à boire", 1, 1],
		["Lampadaire classique", 1, 1], ["Lampadaire contemporain", 1, 1], ["Pergola végétalisée", 2, 2], ["Statue monumentale", 2, 2], ["Petite sculpture moderne", 1, 1],
		["Panneau d'information", 1, 1], ["Jardinière rectangulaire", 1, 2], ["Grande jardinière décorative", 2, 2], ["Arceau à vélos", 1, 2], ["Abri de pique-nique", 2, 2]
	]],
	["fontaines", "Fontaines et bassins", [
		["Petite fontaine ronde", 2, 2], ["Fontaine classique à plusieurs niveaux", 3, 3], ["Fontaine contemporaine", 3, 3], ["Bassin rectangulaire", 4, 4], ["Bassin japonais avec pierres", 3, 3],
		["Petit étang naturel", 4, 4], ["Cascade décorative", 3, 4], ["Bassin avec jets d'eau", 4, 4]
	]]
]

static func def_residences() -> Array:
	var result: Array = []
	for row in RESIDENCE_ROWS:
		result.append({
			"key": row[0], "name": row[1], "size_x": row[2], "size_z": row[3], "floors": row[4],
			"apartments": row[5], "capacity": row[6], "cost": row[7], "unlock": row[8], "variant": row[9]
		})
	return result


static func def_urban() -> Array:
	var result: Array = []
	var index := 0
	for group in URBAN_GROUPS:
		var group_index := URBAN_GROUPS.find(group)
		for row in group[2]:
			var price := _urban_price(group_index, index)
			var maintenance := 0.0
			if group_index in [4, 5, 6, 8]:
				maintenance = maxf(10.0, float(price) * 0.0004)
			result.append({
				"key": "urban_%03d" % index, "name": row[0], "size_x": row[1], "size_z": row[2],
				"cost": price, "unlock": 1, "xp": 2, "group_index": group_index, "group": group[0],
				"variant": index, "maintenance": maintenance, "urban_maintenance": maintenance > 0.0
			})
			index += 1
	return result


static func _urban_price(group: int, index: int) -> int:
	match group:
		0: return 150 + (index % 20) * 18
		1: return 120 + (index % 15) * 45
		2: return 450 + (index % 10) * 120
		3: return 2500 + (index % 10) * 750
		4: return 40000 + (index % 10) * 9000
		5: return 180000 + (index % 8) * 90000
		6: return 25000 + (index % 10) * 22000
		7: return 250 + (index % 15) * 85
		8: return 18000 + (index % 8) * 3500
	return 100


static func make_model(kind: String, def: Dictionary) -> Node3D:
	if def.get("collective_residence", false):
		return _residence_model(def)
	return _urban_model(def)


static func _residence_model(def: Dictionary) -> Node3D:
	var root := Node3D.new()
	var variant := int(def.get("variant", 0))
	var floors := int(def.get("floors", 3))
	var wall_colors := [Color(0.78, 0.68, 0.52), Color(0.72, 0.78, 0.82), Color(0.88, 0.66, 0.45), Color(0.72, 0.66, 0.58), Color(0.62, 0.55, 0.43), Color(0.65, 0.72, 0.78), Color(0.65, 0.25, 0.18), Color(0.82, 0.78, 0.68), Color(0.45, 0.62, 0.48), Color(0.76, 0.72, 0.62), Color(0.60, 0.68, 0.76), Color(0.82, 0.84, 0.88), Color(0.55, 0.58, 0.62), Color(0.72, 0.76, 0.68), Color(0.48, 0.55, 0.62)]
	var wall: Color = wall_colors[variant % wall_colors.size()]
	var roof := wall.darkened(0.35)
	var glass := Color(0.30, 0.52, 0.68)
	var trim := Color(0.92, 0.90, 0.82)
	var h := 0.32 + float(floors) * 0.19
	var courtyard := variant == 9
	var terraced := variant == 13
	if courtyard:
		_box(root, Vector3(3.4, h, 1.15), Vector3(0, h * 0.5, -1.15), wall)
		_box(root, Vector3(3.4, h, 1.15), Vector3(0, h * 0.5, 1.15), wall)
		_box(root, Vector3(1.1, h, 1.2), Vector3(-1.15, h * 0.5, 0), wall)
		_box(root, Vector3(1.1, h, 1.2), Vector3(1.15, h * 0.5, 0), wall)
		_box(root, Vector3(1.2, 0.06, 1.2), Vector3(0, 0.04, 0), Color(0.35, 0.58, 0.30))
		_tree(root, Vector3(0, 0.05, 0), 0.55, 2)
	else:
		for floor in range(floors):
			var inset := 0.0
			if terraced:
				inset = float(floor / 2) * 0.20
			var y := 0.18 + (float(floor) + 0.5) * 0.19
			_box(root, Vector3(3.3 - inset * 2.0, 0.19, 3.1 - inset * 2.0), Vector3(0, y, 0), wall)
			if floor % 2 == 0 or variant in [1, 7, 11]:
				_box(root, Vector3(3.45 - inset * 2.0, 0.06, 0.42), Vector3(0, y - 0.07, 1.65 - inset), trim)
				_box(root, Vector3(3.45 - inset * 2.0, 0.25, 0.04), Vector3(0, y + 0.08, 1.84 - inset), glass)
			for side in [-1.0, 1.0]:
				for x in [-0.95, 0.0, 0.95]:
					_box(root, Vector3(0.42, 0.11, 0.035), Vector3(x * (1.0 - inset * 0.2), y, side * (1.56 - inset)), glass)
			if floor == floors - 1:
				_box(root, Vector3(3.5 - inset * 2.0, 0.10, 3.3 - inset * 2.0), Vector3(0, y + 0.14, 0), roof)
	_box(root, Vector3(0.62, 0.42, 0.10), Vector3(0, 0.22, 1.62), trim)
	_box(root, Vector3(0.42, 0.34, 0.06), Vector3(0, 0.18, 1.69), Color(0.25, 0.18, 0.12))
	if variant in [2, 3]:
		_box(root, Vector3(3.6, 0.16, 3.4), Vector3(0, h + 0.18, 0), Color(0.65, 0.24, 0.16))
	if variant == 4:
		for x in [-1.2, 0.0, 1.2]:
			_box(root, Vector3(0.08, h, 0.08), Vector3(x, h * 0.5, 1.65), Color(0.30, 0.20, 0.12))
	if variant == 8:
		_box(root, Vector3(3.0, 0.10, 2.8), Vector3(0, h + 0.22, 0), Color(0.30, 0.55, 0.28))
		for x in [-1.0, 0.0, 1.0]:
			_box(root, Vector3(0.65, 0.04, 0.85), Vector3(x, h + 0.30, -0.5), Color(0.15, 0.25, 0.42))
	if variant == 11:
		_box(root, Vector3(1.5, 0.08, 1.0), Vector3(0.7, h + 0.25, 0.5), Color(0.20, 0.60, 0.75))
	root.set_meta("residence_floors", floors)
	root.set_meta("residence_apartments", int(def.get("apartments", 0)))
	return root


static func _urban_model(def: Dictionary) -> Node3D:
	var root := Node3D.new()
	var group := int(def.get("group_index", 0))
	var variant := int(def.get("variant", 0))
	match group:
		0: _tree(root, Vector3.ZERO, 1.0 + float(variant % 4) * 0.12, variant)
		1: _flower_bed(root, variant)
		2: _hedge(root, variant)
		3: _small_green(root, variant)
		4, 5: _park(root, variant, group == 5)
		6: _square(root, variant)
		7: _furniture(root, variant)
		8: _water_feature(root, variant)
	return root


static func _box(root: Node3D, size: Vector3, pos: Vector3, color: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = _material(color)
	root.add_child(instance)


static func _cylinder(root: Node3D, pos: Vector3, radius: float, height: float, color: Color, top_radius: float = -1.0) -> void:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius
	mesh.top_radius = radius if top_radius < 0.0 else top_radius
	mesh.height = height
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = _material(color)
	root.add_child(instance)


static func _sphere(root: Node3D, pos: Vector3, radius: float, color: Color, scale_value: Vector3 = Vector3.ONE) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = pos
	instance.scale = scale_value
	instance.material_override = _material(color)
	root.add_child(instance)


static func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.85
	return mat


static func _tree(root: Node3D, pos: Vector3, size: float, variant: int) -> void:
	var trunk := Color(0.34, 0.22, 0.12) if variant % 3 != 1 else Color(0.82, 0.80, 0.70)
	var leaves := [Color(0.20, 0.48, 0.20), Color(0.65, 0.20, 0.16), Color(0.35, 0.62, 0.28), Color(0.18, 0.42, 0.30), Color(0.80, 0.48, 0.62)]
	var color: Color = leaves[variant % leaves.size()]
	_cylinder(root, pos + Vector3(0, 0.65 * size, 0), 0.10 * size, 1.3 * size, trunk, 0.07 * size)
	match variant % 6:
		0:
			_sphere(root, pos + Vector3(0, 1.55 * size, 0), 0.62 * size, color, Vector3(1.0, 0.85, 1.0))
			_sphere(root, pos + Vector3(0.35 * size, 1.35 * size, 0.1), 0.38 * size, color.lightened(0.08))
		1:
			_cylinder(root, pos + Vector3(0, 1.25 * size, 0), 0.62 * size, 1.65 * size, color, 0.05)
		2:
			for angle in range(5):
				var a := float(angle) * TAU / 5.0
				_sphere(root, pos + Vector3(cos(a) * 0.38 * size, 1.35 * size, sin(a) * 0.38 * size), 0.34 * size, color)
		3:
			_cylinder(root, pos + Vector3(0, 1.45 * size, 0), 0.22 * size, 2.1 * size, color, 0.08)
		4:
			_cylinder(root, pos + Vector3(0, 1.1 * size, 0), 0.08 * size, 1.8 * size, trunk)
			for angle in range(6):
				var a := float(angle) * TAU / 6.0
				_box(root, Vector3(0.75 * size, 0.06 * size, 0.16 * size), pos + Vector3(cos(a) * 0.35 * size, 1.75 * size, sin(a) * 0.35 * size), color)
		5:
			_sphere(root, pos + Vector3(0, 1.45 * size, 0), 0.52 * size, color, Vector3(0.75, 1.35, 0.75))


static func _flower_bed(root: Node3D, variant: int) -> void:
	_box(root, Vector3(3.2, 0.12, 3.2), Vector3(0, 0.06, 0), Color(0.30, 0.20, 0.12))
	var colors := [Color(0.90, 0.20, 0.30), Color(0.95, 0.55, 0.15), Color(0.55, 0.35, 0.75), Color(0.95, 0.85, 0.20), Color(0.90, 0.25, 0.15), Color(0.45, 0.65, 0.90)]
	for i in range(18):
		var x := -1.25 + float(i % 6) * 0.50
		var z := -1.25 + float(i / 6) * 0.75
		var h := 0.25 + float((i + variant) % 4) * 0.09
		_cylinder(root, Vector3(x, h * 0.5 + 0.12, z), 0.025, h, Color(0.20, 0.48, 0.18))
		_sphere(root, Vector3(x, h + 0.14, z), 0.12 + float(variant % 3) * 0.015, colors[(i + variant) % colors.size()])


static func _hedge(root: Node3D, variant: int) -> void:
	for i in range(3):
		var x := -1.1 + float(i) * 1.1
		var h := 0.55 + float(variant % 4) * 0.16
		_box(root, Vector3(0.85, h, 2.8), Vector3(x, h * 0.5, 0), Color(0.20 + float(i) * 0.03, 0.42, 0.20))
		if variant % 3 == 1:
			for z in [-0.8, 0.0, 0.8]:
				_sphere(root, Vector3(x, h + 0.05, z), 0.12, Color(0.95, 0.55, 0.65))


static func _small_green(root: Node3D, variant: int) -> void:
	_box(root, Vector3(3.7, 0.10, 3.7), Vector3(0, 0.05, 0), Color(0.35, 0.60, 0.28))
	_box(root, Vector3(0.55, 0.04, 3.5), Vector3(0, 0.12, 0), Color(0.72, 0.68, 0.56))
	_tree(root, Vector3(-0.9, 0.1, -0.8), 0.55, variant)
	_box(root, Vector3(1.0, 0.12, 0.30), Vector3(0.8, 0.28, 0.8), Color(0.45, 0.30, 0.18))
	if variant % 3 == 2:
		_cylinder(root, Vector3(0.8, 0.25, -0.8), 0.55, 0.25, Color(0.55, 0.55, 0.50))
		_cylinder(root, Vector3(0.8, 0.40, -0.8), 0.42, 0.05, Color(0.20, 0.55, 0.75))


static func _park(root: Node3D, variant: int, grand: bool) -> void:
	_box(root, Vector3(3.8, 0.10, 3.8), Vector3(0, 0.05, 0), Color(0.32, 0.56 + float(variant % 3) * 0.04, 0.26))
	for i in range(4):
		var a := float(i) * TAU / 4.0 + float(variant) * 0.2
		_tree(root, Vector3(cos(a) * 1.15, 0.1, sin(a) * 1.15), 0.48 + float(variant % 3) * 0.08, variant + i)
	_box(root, Vector3(0.45, 0.05, 3.5), Vector3(0, 0.12, 0), Color(0.76, 0.70, 0.55))
	_box(root, Vector3(3.5, 0.05, 0.45), Vector3(0, 0.12, 0), Color(0.76, 0.70, 0.55))
	if variant % 4 == 0:
		_cylinder(root, Vector3(0, 0.25, 0), 0.65, 0.25, Color(0.60, 0.60, 0.55))
		_cylinder(root, Vector3(0, 0.40, 0), 0.50, 0.05, Color(0.20, 0.55, 0.78))
	elif variant % 4 == 1:
		_box(root, Vector3(1.2, 0.10, 1.2), Vector3(0.8, 0.15, 0.8), Color(0.75, 0.35, 0.20))
		_cylinder(root, Vector3(0.8, 0.65, 0.8), 0.08, 1.0, Color(0.85, 0.75, 0.20))
	elif variant % 4 == 2:
		for x in [-0.5, 0.5]:
			_cylinder(root, Vector3(x, 0.65, 0.8), 0.06, 1.1, Color(0.35, 0.25, 0.15))
		_box(root, Vector3(1.3, 0.10, 1.0), Vector3(0, 1.20, 0.8), Color(0.40, 0.28, 0.16))
	else:
		_box(root, Vector3(1.4, 0.08, 0.8), Vector3(-0.7, 0.18, 0.8), Color(0.25, 0.45, 0.70))


static func _square(root: Node3D, variant: int) -> void:
	_box(root, Vector3(3.8, 0.12, 3.8), Vector3(0, 0.06, 0), Color(0.72, 0.70, 0.64))
	for x in [-1.2, 0.0, 1.2]:
		_box(root, Vector3(0.05, 0.03, 3.6), Vector3(x, 0.14, 0), Color(0.52, 0.50, 0.46))
	if variant % 4 == 0:
		_cylinder(root, Vector3(0, 0.35, 0), 0.75, 0.35, Color(0.60, 0.60, 0.55))
		_cylinder(root, Vector3(0, 0.55, 0), 0.58, 0.06, Color(0.20, 0.55, 0.78))
	elif variant % 4 == 1:
		for x in [-1.1, 1.1]:
			_box(root, Vector3(0.65, 0.45, 0.65), Vector3(x, 0.35, 0.8), Color(0.45, 0.30, 0.18))
			_tree(root, Vector3(x, 0.55, 0.8), 0.35, variant)
	elif variant % 4 == 2:
		_box(root, Vector3(0.65, 1.8, 0.65), Vector3(0, 1.0, 0), Color(0.55, 0.52, 0.48))
		_sphere(root, Vector3(0, 2.0, 0), 0.35, Color(0.70, 0.65, 0.55))
	else:
		_cylinder(root, Vector3(0, 1.0, 0), 0.10, 1.8, Color(0.25, 0.25, 0.28))
		_cylinder(root, Vector3(0, 1.9, 0), 0.42, 0.12, Color(0.90, 0.85, 0.65))


static func _furniture(root: Node3D, variant: int) -> void:
	match variant % 15:
		0, 1:
			_box(root, Vector3(2.8, 0.16, 0.65), Vector3(0, 0.45, 0), Color(0.45, 0.28, 0.14) if variant == 0 else Color(0.25, 0.28, 0.30))
			_box(root, Vector3(2.8, 0.65, 0.12), Vector3(0, 0.75, -0.28), Color(0.45, 0.28, 0.14) if variant == 0 else Color(0.25, 0.28, 0.30))
		2:
			_tree(root, Vector3.ZERO, 0.65, 0)
			for i in range(8):
				var a := float(i) * TAU / 8.0
				_box(root, Vector3(0.55, 0.12, 0.25), Vector3(cos(a) * 0.9, 0.35, sin(a) * 0.9), Color(0.45, 0.28, 0.14))
		3:
			_cylinder(root, Vector3(0, 0.45, 0), 0.28, 0.8, Color(0.25, 0.30, 0.28))
		4:
			_cylinder(root, Vector3(0, 0.35, 0), 0.22, 0.6, Color(0.65, 0.65, 0.60))
			_sphere(root, Vector3(0, 0.68, 0), 0.12, Color(0.20, 0.55, 0.75))
		5, 6:
			_cylinder(root, Vector3(0, 1.0, 0), 0.07, 1.9, Color(0.20, 0.22, 0.25))
			_sphere(root, Vector3(0, 2.0, 0), 0.22, Color(1.0, 0.85, 0.40))
		7:
			for x in [-1.2, 1.2]:
				_cylinder(root, Vector3(x, 0.8, 0), 0.08, 1.5, Color(0.35, 0.25, 0.15))
			_box(root, Vector3(2.6, 0.12, 2.2), Vector3(0, 1.55, 0), Color(0.30, 0.50, 0.25))
		8, 9:
			_box(root, Vector3(0.8, 1.5, 0.8), Vector3(0, 0.8, 0), Color(0.55, 0.55, 0.52))
			_sphere(root, Vector3(0, 1.75, 0), 0.35, Color(0.65, 0.62, 0.55))
		10:
			_box(root, Vector3(1.8, 0.9, 0.12), Vector3(0, 1.0, 0), Color(0.20, 0.35, 0.55))
			_cylinder(root, Vector3(0, 0.45, 0), 0.06, 0.9, Color(0.30, 0.30, 0.30))
		11, 12:
			_box(root, Vector3(2.4, 0.55, 0.8), Vector3(0, 0.30, 0), Color(0.45, 0.30, 0.18))
			_box(root, Vector3(2.1, 0.10, 0.55), Vector3(0, 0.62, 0), Color(0.25, 0.50, 0.22))
		13:
			for x in [-0.6, 0.6]:
				_cylinder(root, Vector3(x, 0.45, 0), 0.35, 0.08, Color(0.25, 0.25, 0.28))
		14:
			_box(root, Vector3(2.8, 0.12, 2.2), Vector3(0, 1.3, 0), Color(0.50, 0.32, 0.16))
			for x in [-1.2, 1.2]:
				_cylinder(root, Vector3(x, 0.65, 0), 0.08, 1.3, Color(0.35, 0.25, 0.15))


static func _water_feature(root: Node3D, variant: int) -> void:
	_box(root, Vector3(3.6, 0.25, 3.6), Vector3(0, 0.12, 0), Color(0.62, 0.62, 0.58))
	_box(root, Vector3(3.0, 0.10, 3.0), Vector3(0, 0.27, 0), Color(0.20, 0.55, 0.78))
	if variant % 4 == 0:
		_cylinder(root, Vector3(0, 0.65, 0), 0.35, 0.75, Color(0.65, 0.65, 0.60))
		_cylinder(root, Vector3(0, 1.05, 0), 0.65, 0.12, Color(0.65, 0.65, 0.60))
	elif variant % 4 == 1:
		for x in [-0.8, 0.0, 0.8]:
			_cylinder(root, Vector3(x, 0.75, 0), 0.06, 0.9, Color(0.75, 0.85, 0.90))
	elif variant % 4 == 2:
		for i in range(7):
			var a := float(i) * TAU / 7.0
			_sphere(root, Vector3(cos(a) * 1.25, 0.35, sin(a) * 1.25), 0.25, Color(0.45, 0.45, 0.40))
	else:
		_box(root, Vector3(0.5, 1.4, 0.5), Vector3(-1.0, 0.8, 0), Color(0.50, 0.50, 0.48))
		_box(root, Vector3(1.4, 0.08, 0.6), Vector3(-0.4, 1.45, 0), Color(0.35, 0.65, 0.85))
