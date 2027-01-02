extends RefCounted

const UrbanContent = preload("res://scripts/urban_content.gd")

const ROWS := [
	["peche_petit", "Petite maison de pêcheur", "maison", 4, 4, 1, 8, 1200000, 1, 0, 12.0],
	["balneaire_family", "Maison balnéaire familiale", "maison", 5, 5, 2, 20, 2200000, 3, 1, 22.0],
	["villa_contemporaine", "Villa contemporaine face à la mer", "maison", 6, 6, 2, 28, 4200000, 6, 2, 35.0],
	["villa_mediterranee", "Villa méditerranéenne côtière", "maison", 7, 6, 2, 32, 5000000, 8, 3, 42.0],
	["residence_luxe_cote", "Grande résidence balnéaire de luxe", "maison", 8, 7, 3, 48, 8000000, 12, 4, 65.0],
	["bar_plage", "Bar de plage", "commerce", 4, 4, 1, 0, 650000, 2, 5, 25.0],
	["magasin_surf", "Magasin de surf", "commerce", 3, 4, 1, 0, 800000, 3, 6, 22.0],
	["glacier_snacks", "Glacier et snacks", "commerce", 3, 3, 1, 0, 500000, 2, 7, 18.0],
	["restaurant_fruits_mer", "Restaurant de fruits de mer", "commerce", 6, 5, 2, 0, 2800000, 7, 8, 35.0],
	["location_nautique", "Location nautique et excursions", "commerce", 5, 4, 1, 0, 1800000, 6, 9, 30.0],
	["club_surf_sauvetage", "Club de surf et de sauvetage", "loisir", 6, 5, 2, 0, 2200000, 5, 10, 45.0],
	["centre_nautique", "Centre nautique", "loisir", 7, 6, 1, 0, 2800000, 8, 11, 55.0],
	["parc_aquatique", "Parc aquatique de plage", "loisir", 8, 8, 1, 0, 4200000, 12, 12, 90.0],
	["beach_volley", "Espace de beach-volley", "loisir", 6, 8, 1, 0, 1500000, 6, 13, 50.0],
	["promenade_cotiere", "Promenade et espace de détente côtier", "loisir", 8, 5, 1, 0, 1800000, 7, 14, 60.0]
]


static func def_rows() -> Array:
	var result: Array = []
	for row in ROWS:
		result.append({
			"key": row[0], "name": row[1], "kind": row[2], "size_x": row[3], "size_z": row[4],
			"floors": row[5], "capacity": row[6], "cost": row[7], "unlock": row[8], "variant": row[9],
			"construction_minutes": row[10]
		})
	return result


static func make_model(kind: String, def: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "Coastal_" + kind
	root.set_meta("coastal_model", true)
	root.set_meta("front_direction", Vector3(0, 0, 1))
	root.set_meta("reserved_footprint", Vector2(float(def.get("size_x", 4)), float(def.get("size_z", 4))))
	var variant := int(def.get("variant", 0))
	match variant:
		0: _fisher(root)
		1: _family(root)
		2: _contemporary(root)
		3: _mediterranean(root)
		4: _luxury(root)
		5: _bar(root)
		6: _surf_shop(root)
		7: _ice_cream(root)
		8: _seafood_restaurant(root)
		9: _nautical_rental(root)
		10: _rescue_club(root)
		11: _nautical_center(root)
		12: _water_park(root)
		13: _volleyball(root)
		14: _promenade(root)
	return root


static func box(root: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	UrbanContent._box(root, size, pos, color)
	return root.get_child(root.get_child_count() - 1) as MeshInstance3D


static func cylinder(root: Node3D, pos: Vector3, radius: float, height: float, color: Color, top_radius: float = -1.0) -> void:
	UrbanContent._cylinder(root, pos, radius, height, color, top_radius)


static func sphere(root: Node3D, pos: Vector3, radius: float, color: Color, scale_value: Vector3 = Vector3.ONE) -> void:
	UrbanContent._sphere(root, pos, radius, color, scale_value)


static func tree(root: Node3D, pos: Vector3, size: float, variant: int) -> void:
	UrbanContent._tree(root, pos, size, variant)


static func roof(root: Node3D, width: float, depth: float, y: float, color: Color) -> void:
	var left := box(root, Vector3(width * 0.58, 0.10, depth), Vector3(-width * 0.23, y, 0), color)
	left.rotation.z = deg_to_rad(-24)
	var right := box(root, Vector3(width * 0.58, 0.10, depth), Vector3(width * 0.23, y, 0), color)
	right.rotation.z = deg_to_rad(24)


static func windows(root: Node3D, floors: int, width: float, depth: float, color: Color) -> void:
	for floor in range(floors):
		var y := 0.45 + float(floor) * 0.65
		for x in [-width * 0.28, 0.0, width * 0.28]:
			box(root, Vector3(0.42, 0.30, 0.04), Vector3(x, y, depth * 0.5 + 0.03), color)


static func umbrella(root: Node3D, pos: Vector3, color: Color) -> void:
	cylinder(root, pos + Vector3(0, 0.45, 0), 0.035, 0.9, Color(0.35, 0.28, 0.20))
	cylinder(root, pos + Vector3(0, 0.95, 0), 0.48, 0.10, color, 0.05)


static func bench(root: Node3D, pos: Vector3) -> void:
	box(root, Vector3(0.85, 0.10, 0.28), pos + Vector3(0, 0.25, 0), Color(0.42, 0.27, 0.14))
	box(root, Vector3(0.85, 0.35, 0.08), pos + Vector3(0, 0.43, -0.12), Color(0.42, 0.27, 0.14))


static func pool(root: Node3D, pos: Vector3, size: Vector2) -> void:
	box(root, Vector3(size.x + 0.18, 0.16, size.y + 0.18), pos, Color(0.78, 0.76, 0.68))
	box(root, Vector3(size.x, 0.08, size.y), pos + Vector3(0, 0.10, 0), Color(0.18, 0.58, 0.78))


static func _fisher(root: Node3D) -> void:
	box(root, Vector3(2.5, 1.15, 2.0), Vector3(0, 0.62, -0.35), Color(0.88, 0.86, 0.76))
	roof(root, 2.8, 2.3, 1.35, Color(0.35, 0.48, 0.58))
	box(root, Vector3(2.8, 0.10, 0.75), Vector3(0, 0.55, 1.05), Color(0.55, 0.38, 0.22))
	box(root, Vector3(0.55, 0.65, 0.08), Vector3(0, 0.35, 0.68), Color(0.25, 0.40, 0.55))
	windows(root, 1, 2.5, 2.0, Color(0.25, 0.50, 0.68))
	tree(root, Vector3(-1.35, 0.05, 1.25), 0.35, 2)


static func _family(root: Node3D) -> void:
	box(root, Vector3(2.8, 1.75, 2.25), Vector3(0, 0.92, -0.35), Color(0.94, 0.91, 0.82))
	roof(root, 3.1, 2.5, 1.95, Color(0.55, 0.35, 0.24))
	box(root, Vector3(3.0, 0.10, 0.85), Vector3(0, 1.05, 1.0), Color(0.72, 0.62, 0.45))
	for x in [-1.25, 1.25]:
		cylinder(root, Vector3(x, 0.65, 1.35), 0.06, 1.3, Color(0.45, 0.32, 0.20))
	box(root, Vector3(2.8, 0.10, 1.0), Vector3(0, 1.35, 1.25), Color(0.65, 0.48, 0.28))
	windows(root, 2, 2.8, 2.25, Color(0.25, 0.52, 0.72))
	tree(root, Vector3(1.35, 0.05, 1.35), 0.35, 0)


static func _contemporary(root: Node3D) -> void:
	box(root, Vector3(3.0, 1.75, 2.4), Vector3(0, 0.92, -0.35), Color(0.72, 0.76, 0.76))
	box(root, Vector3(3.15, 0.12, 2.55), Vector3(0, 1.85, -0.35), Color(0.30, 0.36, 0.40))
	for x in [-1.0, 0.0, 1.0]:
		box(root, Vector3(0.75, 1.35, 0.05), Vector3(x, 0.95, 0.88), Color(0.25, 0.55, 0.72))
	box(root, Vector3(3.1, 0.08, 0.85), Vector3(0, 1.05, 1.15), Color(0.55, 0.62, 0.64))
	pool(root, Vector3(0.75, 0.10, 1.35), Vector2(1.25, 0.65))


static func _mediterranean(root: Node3D) -> void:
	box(root, Vector3(3.0, 1.65, 2.25), Vector3(0, 0.88, -0.35), Color(0.94, 0.82, 0.64))
	roof(root, 3.3, 2.5, 1.85, Color(0.68, 0.25, 0.16))
	for x in [-1.15, 0.0, 1.15]:
		cylinder(root, Vector3(x, 0.55, 1.0), 0.10, 1.1, Color(0.90, 0.84, 0.70))
	box(root, Vector3(3.0, 0.10, 1.0), Vector3(0, 1.15, 1.15), Color(0.72, 0.55, 0.35))
	windows(root, 2, 3.0, 2.25, Color(0.25, 0.48, 0.62))
	tree(root, Vector3(-1.35, 0.05, 1.25), 0.38, 3)


static func _luxury(root: Node3D) -> void:
	for floor in range(3):
		box(root, Vector3(3.0 - floor * 0.15, 0.62, 2.3), Vector3(0, 0.35 + floor * 0.62, -0.35), Color(0.88, 0.90, 0.88))
		box(root, Vector3(3.1, 0.08, 0.75), Vector3(0, 0.55 + floor * 0.62, 1.0), Color(0.55, 0.65, 0.70))
		windows(root, 1, 3.0, 2.3, Color(0.20, 0.48, 0.68))
	box(root, Vector3(3.2, 0.12, 2.5), Vector3(0, 2.15, -0.35), Color(0.32, 0.38, 0.42))
	pool(root, Vector3(0.65, 0.10, 1.35), Vector2(1.45, 0.70))


static func _bar(root: Node3D) -> void:
	box(root, Vector3(2.4, 1.1, 1.5), Vector3(0, 0.60, -0.75), Color(0.72, 0.48, 0.28))
	box(root, Vector3(2.7, 0.12, 0.65), Vector3(0, 0.65, 0.35), Color(0.45, 0.28, 0.15))
	for x in [-1.0, 0.0, 1.0]:
		umbrella(root, Vector3(x, 0.05, 1.15), Color(0.90, 0.45, 0.25))
		bench(root, Vector3(x, 0.05, 1.45))
	box(root, Vector3(2.6, 0.10, 1.8), Vector3(0, 0.06, 0.65), Color(0.76, 0.68, 0.50))


static func _surf_shop(root: Node3D) -> void:
	box(root, Vector3(2.2, 1.35, 1.8), Vector3(0, 0.70, -0.55), Color(0.30, 0.65, 0.72))
	box(root, Vector3(2.4, 0.35, 0.10), Vector3(0, 1.25, 0.40), Color(0.95, 0.65, 0.20))
	for x in [-0.65, 0.0, 0.65]:
		var board := box(root, Vector3(0.22, 1.25, 0.08), Vector3(x, 0.75, 0.48), Color(0.95, 0.35, 0.25))
		board.rotation.z = deg_to_rad(12 * x)
	box(root, Vector3(2.5, 0.10, 1.0), Vector3(0, 0.08, 0.95), Color(0.75, 0.68, 0.52))


static func _ice_cream(root: Node3D) -> void:
	box(root, Vector3(1.8, 1.15, 1.5), Vector3(0, 0.62, -0.45), Color(0.95, 0.65, 0.75))
	box(root, Vector3(2.0, 0.15, 1.7), Vector3(0, 1.25, -0.45), Color(0.35, 0.65, 0.80))
	box(root, Vector3(1.5, 0.45, 0.10), Vector3(0, 0.65, 0.35), Color(0.30, 0.55, 0.70))
	for x in [-0.65, 0.65]:
		bench(root, Vector3(x, 0.05, 1.0))
	umbrella(root, Vector3(0, 0.05, 1.25), Color(0.95, 0.80, 0.25))


static func _seafood_restaurant(root: Node3D) -> void:
	box(root, Vector3(3.0, 1.65, 2.0), Vector3(0, 0.88, -0.65), Color(0.72, 0.55, 0.36))
	for x in [-1.0, 0.0, 1.0]:
		box(root, Vector3(0.75, 1.25, 0.05), Vector3(x, 0.90, 0.38), Color(0.25, 0.52, 0.65))
	box(root, Vector3(3.2, 0.12, 2.2), Vector3(0, 1.80, -0.65), Color(0.40, 0.30, 0.22))
	for x in [-1.1, 0.0, 1.1]:
		cylinder(root, Vector3(x, 0.65, 1.15), 0.07, 1.3, Color(0.42, 0.30, 0.18))
	box(root, Vector3(3.1, 0.10, 1.3), Vector3(0, 1.35, 1.15), Color(0.55, 0.40, 0.25))
	bench(root, Vector3(-0.8, 0.05, 1.45))
	bench(root, Vector3(0.8, 0.05, 1.45))


static func _nautical_rental(root: Node3D) -> void:
	box(root, Vector3(2.4, 1.25, 1.65), Vector3(0, 0.68, -0.65), Color(0.35, 0.60, 0.68))
	box(root, Vector3(2.6, 0.12, 1.85), Vector3(0, 1.35, -0.65), Color(0.25, 0.40, 0.48))
	for x in [-0.75, 0.0, 0.75]:
		var kayak := box(root, Vector3(0.25, 0.12, 1.5), Vector3(x, 0.30, 0.85), Color(0.90, 0.45, 0.20))
		kayak.rotation.x = deg_to_rad(8)
	cylinder(root, Vector3(1.1, 0.75, 0.75), 0.05, 1.4, Color(0.75, 0.75, 0.70))
	box(root, Vector3(2.5, 0.10, 1.0), Vector3(0, 0.08, 0.85), Color(0.72, 0.66, 0.52))


static func _rescue_club(root: Node3D) -> void:
	box(root, Vector3(2.5, 1.35, 1.8), Vector3(0, 0.70, -0.65), Color(0.90, 0.92, 0.88))
	box(root, Vector3(2.7, 0.12, 2.0), Vector3(0, 1.40, -0.65), Color(0.75, 0.25, 0.20))
	cylinder(root, Vector3(1.15, 1.65, -0.65), 0.08, 2.8, Color(0.45, 0.45, 0.42))
	box(root, Vector3(0.85, 0.55, 0.65), Vector3(1.15, 3.0, -0.65), Color(0.90, 0.90, 0.82))
	box(root, Vector3(0.18, 0.55, 0.06), Vector3(-0.65, 0.85, 0.30), Color(0.85, 0.20, 0.20))
	box(root, Vector3(0.55, 0.18, 0.06), Vector3(-0.65, 0.85, 0.30), Color(0.85, 0.20, 0.20))
	for x in [-0.6, 0.0, 0.6]:
		box(root, Vector3(0.20, 1.1, 0.08), Vector3(x, 0.60, 0.55), Color(0.95, 0.65, 0.20))


static func _nautical_center(root: Node3D) -> void:
	box(root, Vector3(2.8, 1.35, 1.8), Vector3(0, 0.70, -0.75), Color(0.40, 0.65, 0.70))
	box(root, Vector3(3.0, 0.12, 2.0), Vector3(0, 1.40, -0.75), Color(0.25, 0.42, 0.48))
	for x in [-0.9, -0.3, 0.3, 0.9]:
		box(root, Vector3(0.35, 0.15, 1.4), Vector3(x, 0.28, 0.75), Color(0.90, 0.50, 0.20))
	box(root, Vector3(3.0, 0.10, 1.1), Vector3(0, 0.08, 0.85), Color(0.72, 0.68, 0.55))


static func _water_park(root: Node3D) -> void:
	pool(root, Vector3(-0.65, 0.10, 0.35), Vector2(1.5, 1.25))
	pool(root, Vector3(1.0, 0.10, -0.65), Vector2(1.0, 0.85))
	for x in [-1.1, 0.0, 1.1]:
		umbrella(root, Vector3(x, 0.05, 1.35), Color(0.95, 0.45, 0.35))
	var slide := box(root, Vector3(0.35, 1.8, 0.35), Vector3(1.15, 1.0, -0.65), Color(0.95, 0.65, 0.20))
	slide.rotation.z = deg_to_rad(-25)
	bench(root, Vector3(-1.1, 0.05, -1.1))


static func _volleyball(root: Node3D) -> void:
	box(root, Vector3(3.4, 0.08, 3.4), Vector3(0, 0.06, 0), Color(0.86, 0.76, 0.52))
	for x in [-1.25, 1.25]:
		cylinder(root, Vector3(x, 0.65, 0), 0.06, 1.3, Color(0.35, 0.35, 0.32))
	box(root, Vector3(2.5, 0.35, 0.04), Vector3(0, 1.15, 0), Color(0.90, 0.90, 0.85))
	for z in [-1.2, 1.2]:
		bench(root, Vector3(0, 0.05, z))
	for x in [-1.5, 1.5]:
		cylinder(root, Vector3(x, 0.85, -1.4), 0.05, 1.7, Color(0.30, 0.30, 0.28))
		sphere(root, Vector3(x, 1.75, -1.4), 0.13, Color(1.0, 0.85, 0.35))


static func _promenade(root: Node3D) -> void:
	for z in [-1.2, -0.4, 0.4, 1.2]:
		box(root, Vector3(3.4, 0.10, 0.65), Vector3(0, 0.12, z), Color(0.55, 0.38, 0.22))
	for x in [-1.2, 0.0, 1.2]:
		bench(root, Vector3(x, 0.15, 0.4))
		cylinder(root, Vector3(x, 0.85, -1.25), 0.05, 1.5, Color(0.35, 0.28, 0.18))
	box(root, Vector3(2.8, 0.10, 1.0), Vector3(0, 1.55, -1.25), Color(0.45, 0.32, 0.20))
	tree(root, Vector3(-1.35, 0.10, 1.25), 0.35, 3)
