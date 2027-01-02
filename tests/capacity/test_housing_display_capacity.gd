extends SceneTree

var game
var failures: Array[String] = []


func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)


func register_house(cell: Vector2i, level_value: int) -> void:
	var def: Dictionary = game.DEFS["petite_maison_classique"]
	var node: Node3D = game.make_building("petite_maison_classique", level_value)
	var center: Vector3 = game._building_center(cell, def, 0)
	node.position = Vector3(center.x, game.island.terrain_height_at(center.x, center.z), center.z)
	game._apply_building_scale(node, "petite_maison_classique", def, level_value, 0)
	game.add_child(node)
	game.buildings[cell] = {
		"type": "petite_maison_classique", "node": node, "progress": 0.0, "pending": 0,
		"coin": null, "level": level_value, "rotation": 0, "revenue_owner": "municipal",
		"construction_start": game._current_game_minute(), "construction_duration": 0.0,
		"construction_complete": true, "construction_notified": true, "bridge": false
	}
	for occupied_cell in game._building_cells(cell, def, 0):
		game.occupied[occupied_cell] = true
		game.cell_to_primary[occupied_cell] = cell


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

	check_value(game._housing_population(1) == 10, "capacité réelle du niveau 1 inchangée")
	check_value(game._housing_population(2) == 12, "capacité réelle du niveau 2 inchangée")
	check_value(game._housing_population(10) == 28, "capacité réelle du niveau 10 inchangée")
	check_value(game._housing_population(0) == 10, "niveau minimal borné")
	check_value(game._housing_population(11) == 28, "niveau maximal borné")

	var construction_text: String = game._build_info_text("petite_maison_classique")
	check_value(construction_text.contains("Capacité : 10 habitants"), "fiche de construction affiche la capacité réelle")
	check_value(not construction_text.contains("Capacité : 2 habitants"), "ancienne capacité fictive absente de la fiche")
	var collective_text: String = game._build_info_text("residence_traditionnelle")
	check_value(collective_text.contains("Capacité : 36 habitants"), "capacité collective inchangée")

	game._add_building_menu_button("petite_maison_classique")
	var menu_button: Button = game.building_grid.get_child(game.building_grid.get_child_count() - 1)
	check_value(menu_button.text.contains("10 hab."), "bouton du menu affiche la capacité réelle")
	check_value(not menu_button.text.contains("2 hab."), "bouton du menu ne conserve pas l’ancienne capacité")
	menu_button.queue_free()

	var house_cell := Vector2i(200, 200)
	register_house(house_cell, 1)
	game.population = 5
	check_value(game._residential_capacity() == 10, "capacité résidentielle réelle au placement")
	game._open_placed_info(house_cell)
	check_value(game.build_info_details.text.contains("Capacité maximale : 10 habitants"), "fiche installée affiche 10 habitants")
	check_value(not game.build_info_details.text.contains("Capacité maximale : 2 habitants"), "fiche installée n’affiche plus 2 habitants")

	game._upgrade_building(house_cell)
	check_value(game._residential_capacity() == 12, "amélioration conserve la capacité réelle à 12")
	game._open_placed_info(house_cell)
	check_value(game.build_info_details.text.contains("Capacité maximale : 12 habitants"), "fiche améliorée affiche 12 habitants")

	game.save_game()
	check_value(game.last_save_error.is_empty(), "sauvegarde de la capacité affichée")
	game.load_game()
	await process_frame
	await process_frame
	check_value(game.buildings.has(house_cell), "logement restauré")
	check_value(game._residential_capacity() == 12, "capacité réelle restaurée sans changement")
	game._open_placed_info(house_cell)
	check_value(game.build_info_details.text.contains("Capacité maximale : 12 habitants"), "fiche restaurée affiche la capacité réelle")

	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("HOUSING_DISPLAY_CAPACITY_TESTS_OK")
		quit(0)
	else:
		printerr("HOUSING_DISPLAY_CAPACITY_TESTS_FAILED: %d" % failures.size())
		quit(1)
