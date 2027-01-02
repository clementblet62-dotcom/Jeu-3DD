extends SceneTree

var game
var failures: Array[String] = []


func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)


func find_placement_cell(rotation_value: int) -> Vector2i:
	var def: Dictionary = game.DEFS["centre_echanges"]
	for y in range(100, 401, 20):
		for x in range(100, 401, 20):
			var candidate := Vector2i(x, y)
			var center: Vector3 = game._building_center(candidate, def, rotation_value)
			if game._load_cells_are_free(candidate, def, rotation_value, "centre_echanges") and not game.island.nature_near(center, game._building_radius(def)):
				return candidate
	return Vector2i(-1, -1)


func current_centre_cell() -> Vector2i:
	for cell in game.buildings:
		if str(game.buildings[cell].get("type", "")) == "centre_echanges":
			return cell
	return Vector2i(-1, -1)


func check_visual_bounds(node: Node3D, rotation_value: int) -> void:
	check_value(node.has_meta("pick_aabb"), "centre des échanges possède une zone de picking")
	if not node.has_meta("pick_aabb"):
		return
	var box: AABB = node.get_meta("pick_aabb")
	var scaled: Vector3 = box.size * node.scale
	var expected_width := 12.0
	var expected_depth := 10.0
	if rotation_value % 180 != 0:
		expected_width = 10.0
		expected_depth = 12.0
	var visual_width := scaled.x if rotation_value % 180 == 0 else scaled.z
	var visual_depth := scaled.z if rotation_value % 180 == 0 else scaled.x
	check_value(node.scale.is_equal_approx(Vector3.ONE), "échelle visuelle uniforme et neutre")
	check_value(visual_width <= expected_width + 0.01, "largeur visuelle contenue dans l’emprise")
	check_value(visual_depth <= expected_depth + 0.01, "profondeur visuelle contenue dans l’emprise")
	check_value(visual_width >= 8.0 and visual_depth >= 6.0, "modèle non réduit excessivement")


func check_grid_and_position(cell: Vector2i, rotation_value: int) -> void:
	var def: Dictionary = game.DEFS["centre_echanges"]
	var cells: Array = game._building_cells(cell, def, rotation_value)
	check_value(cells.size() == 30, "emprise de grille de 30 cases conservée")
	check_value(game._rotated_sizes(def, rotation_value) == (Vector2i(5, 6) if rotation_value % 180 != 0 else Vector2i(6, 5)), "rotation de l’emprise conservée")
	var occupied_count := 0
	for occupied_cell in cells:
		if bool(game.occupied.get(occupied_cell, false)) and game.cell_to_primary.get(occupied_cell, Vector2i(-1, -1)) == cell:
			occupied_count += 1
	check_value(occupied_count == 30, "collisions logiques sur les 30 cases")
	if game.buildings.has(cell):
		var node: Node3D = game.buildings[cell]["node"]
		var center: Vector3 = game._building_center(cell, def, rotation_value)
		check_value(absf(node.position.x - center.x) < 0.001 and absf(node.position.z - center.z) < 0.001, "modèle centré sur son emprise")
		check_value(is_equal_approx(node.rotation.y, deg_to_rad(rotation_value)), "rotation visuelle restaurée")


func place_centre(rotation_value: int) -> Vector2i:
	var cell := find_placement_cell(rotation_value)
	check_value(cell.x >= 0, "cellule libre trouvée pour le centre des échanges")
	if cell.x < 0:
		return cell
	game.mode = "centre_echanges"
	game.build_rotation = rotation_value
	game.build_rotation_manual = true
	game.argent = 1000000
	var occupied_before: int = game.occupied.size()
	check_value(game._place_building_at_cell(cell, false, false), "placement du centre des échanges")
	check_value(game.occupied.size() == occupied_before + 30, "placement occupy exactement les 30 cases")
	check_grid_and_position(cell, rotation_value)
	if game.buildings.has(cell):
		check_visual_bounds(game.buildings[cell]["node"], rotation_value)
	return cell


func reload_game() -> void:
	game.save_game()
	check_value(game.last_save_error.is_empty(), "sauvegarde du centre des échanges")
	game.load_game()
	await process_frame
	await process_frame


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.level = 100

	var first_cell := place_centre(0)
	if first_cell.x >= 0:
		await reload_game()
		var loaded_cell := current_centre_cell()
		check_value(loaded_cell.x >= 0, "centre des échanges restauré après rechargement")
		if loaded_cell.x >= 0:
			check_grid_and_position(loaded_cell, 0)
			check_visual_bounds(game.buildings[loaded_cell]["node"], 0)
			game._sell_building(loaded_cell)

	var rotated_cell := place_centre(90)
	if rotated_cell.x >= 0:
		await reload_game()
		var loaded_rotated_cell := current_centre_cell()
		check_value(loaded_rotated_cell.x >= 0, "centre pivoté restauré après rechargement")
		if loaded_rotated_cell.x >= 0:
			check_value(int(game.buildings[loaded_rotated_cell].get("rotation", 0)) == 90, "rotation sauvegardée à 90 degrés")
			check_grid_and_position(loaded_rotated_cell, 90)
			check_visual_bounds(game.buildings[loaded_rotated_cell]["node"], 90)
			game.info_cell = loaded_rotated_cell
			game._on_info_rotate_pressed()
			var rotated_back_cell := current_centre_cell()
			check_value(rotated_back_cell.x >= 0, "centre présent après rotation visuelle")
			if rotated_back_cell.x >= 0:
				check_value(int(game.buildings[rotated_back_cell].get("rotation", 0)) == 180, "rotation visuelle passant à 180 degrés")
				check_grid_and_position(rotated_back_cell, 180)
				check_visual_bounds(game.buildings[rotated_back_cell]["node"], 180)

	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("EXCHANGE_VISUAL_SCALE_TESTS_OK")
		quit(0)
	else:
		printerr("EXCHANGE_VISUAL_SCALE_TESTS_FAILED: %d" % failures.size())
		quit(1)
