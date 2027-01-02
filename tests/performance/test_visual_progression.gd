extends SceneTree

var game
var failures: Array[String] = []


func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)


func register_building(kind: String, cell: Vector2i, level_value: int = 1, rotation_value: int = 0) -> Dictionary:
	var def: Dictionary = game.DEFS[kind]
	var node: Node3D = game.make_building(kind, level_value)
	var center: Vector3 = game._building_center(cell, def, rotation_value)
	node.position = Vector3(center.x, game.island.terrain_height_at(center.x, center.z), center.z)
	node.rotation.y = deg_to_rad(rotation_value)
	game._apply_building_scale(node, kind, def, level_value, rotation_value)
	game.add_child(node)
	var b := {
		"type": kind, "node": node, "progress": 0.0, "pending": 0, "coin": null,
		"level": level_value, "rotation": rotation_value, "auto_rotation": true, "bridge": false,
		"construction_start": game._current_game_minute(), "construction_duration": 0.0,
		"construction_complete": true, "construction_notified": true, "revenue_owner": "municipal"
	}
	game.buildings[cell] = b
	game._mark_buildings_changed()
	for c in game._building_cells(cell, def, rotation_value):
		game.occupied[c] = true
		game.cell_to_primary[c] = cell
	return b


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.level = 100
	game.argent = 100000000

	var house_l1: Node3D = game.make_building("appart_banlieue_classique", 1)
	var house_l10: Node3D = game.make_building("appart_banlieue_classique", 10)
	var dims_l1: Dictionary = house_l1.get_meta("housing_dims")
	var dims_l10: Dictionary = house_l10.get_meta("housing_dims")
	check_value(int(dims_l10["floors"]) > int(dims_l1["floors"]), "le niveau transmet les étages au modèle résidentiel")
	check_value(float(dims_l10["height"]) > float(dims_l1["height"]), "le niveau transmet la hauteur au modèle résidentiel")
	check_value(int(house_l10.get_meta("building_level")) == 10, "le modèle conserve son niveau visuel réel")
	house_l1.free()
	house_l10.free()

	var shop_scale_l1: Vector3 = game._building_scale("epicerie", game.DEFS["epicerie"], 1, 0)
	var shop_scale_l10: Vector3 = game._building_scale("epicerie", game.DEFS["epicerie"], 10, 0)
	check_value(shop_scale_l10.x > shop_scale_l1.x, "la progression visuelle existante des commerces est rétablie")
	var housing_scale_l1: Vector3 = game._building_scale("petite_maison_classique", game.DEFS["petite_maison_classique"], 1, 0)
	var housing_scale_l10: Vector3 = game._building_scale("petite_maison_classique", game.DEFS["petite_maison_classique"], 10, 0)
	check_value(housing_scale_l1.is_equal_approx(housing_scale_l10), "l’échelle de grille résidentielle reste stable")
	var utility_scale_l1: Vector3 = game._building_scale("eolienne", game.DEFS["eolienne"], 1, 0)
	var utility_scale_l10: Vector3 = game._building_scale("eolienne", game.DEFS["eolienne"], 10, 0)
	check_value(utility_scale_l1.is_equal_approx(utility_scale_l10), "les infrastructures sans variation prévue restent stables")

	var house_cell := Vector2i(300, 300)
	var house: Dictionary = register_building("appart_banlieue_classique", house_cell, 1, 90)
	var old_house_node: Node3D = house["node"]
	var old_position: Vector3 = old_house_node.position
	var old_rotation: float = old_house_node.rotation.y
	var old_cells: Array = game._building_cells(house_cell, game.DEFS[house["type"]], 90)
	var old_occupied_count: int = game.occupied.size()
	game._upgrade_building(house_cell)
	await process_frame
	await process_frame
	check_value(int(house["level"]) == 2, "l’amélioration incrémente le niveau réel")
	check_value(not is_instance_valid(old_house_node), "l’ancien nœud résidentiel est libéré")
	var new_house_node: Node3D = house["node"]
	check_value(is_instance_valid(new_house_node) and new_house_node != old_house_node, "le modèle amélioré est reconstruit")
	check_value(int(new_house_node.get_meta("building_level")) == 2, "le modèle amélioré porte le nouveau niveau")
	var expected_dims: Dictionary = game.housing_dimensions("appart_banlieue", 2)
	var actual_dims: Dictionary = new_house_node.get_meta("housing_dims")
	check_value(int(actual_dims["floors"]) == int(expected_dims["floors"]), "la reconstruction utilise les dimensions du niveau réel")
	check_value(new_house_node.position.is_equal_approx(old_position), "la reconstruction conserve la position")
	check_value(is_equal_approx(new_house_node.rotation.y, old_rotation), "la reconstruction conserve la rotation")
	check_value(old_cells == game._building_cells(house_cell, game.DEFS[house["type"]], 90), "la reconstruction conserve l’emprise de grille")
	check_value(game.occupied.size() == old_occupied_count, "la reconstruction ne modifie pas les collisions de grille")

	var shop_cell := Vector2i(340, 300)
	var shop: Dictionary = register_building("epicerie", shop_cell)
	var old_shop_node: Node3D = shop["node"]
	var old_shop_scale: Vector3 = old_shop_node.scale
	var old_shop_cells: Array = game._building_cells(shop_cell, game.DEFS["epicerie"], 0)
	game._upgrade_building(shop_cell)
	await process_frame
	check_value(shop["node"].scale.x > old_shop_scale.x, "l’amélioration applique la progression visuelle d’un commerce")
	check_value(old_shop_cells == game._building_cells(shop_cell, game.DEFS["epicerie"], 0), "l’amélioration commerciale conserve l’emprise")

	var saved_house_scale: Vector3 = house["node"].scale
	var saved_shop_scale: Vector3 = shop["node"].scale
	game.save_game()
	check_value(game.last_save_error.is_empty(), "sauvegarde des niveaux visuels")
	game.load_game()
	await process_frame
	await process_frame
	check_value(game.buildings.has(house_cell) and game.buildings.has(shop_cell), "les bâtiments sont rechargés")
	if game.buildings.has(house_cell) and game.buildings.has(shop_cell):
		var loaded_house: Dictionary = game.buildings[house_cell]
		var loaded_shop: Dictionary = game.buildings[shop_cell]
		check_value(int(loaded_house["level"]) == 2 and int(loaded_shop["level"]) == 2, "les niveaux sont conservés après rechargement")
		check_value(int(loaded_house["node"].get_meta("building_level")) == 2, "le niveau visuel résidentiel est restauré")
		check_value(loaded_house["node"].scale.is_equal_approx(saved_house_scale), "l’échelle résidentielle est restaurée")
		check_value(loaded_shop["node"].scale.is_equal_approx(saved_shop_scale), "l’échelle commerciale est restaurée")
		var loaded_dims: Dictionary = loaded_house["node"].get_meta("housing_dims")
		check_value(int(loaded_dims["floors"]) == int(expected_dims["floors"]), "le modèle résidentiel rechargé utilise le bon niveau")

	game.queue_free()
	await process_frame
	await process_frame
	if failures.is_empty():
		print("VISUAL_PROGRESSION_TESTS_OK")
		quit(0)
	else:
		printerr("VISUAL_PROGRESSION_TESTS_FAILED: %d" % failures.size())
		quit(1)
