extends SceneTree

var game
var failures: Array[String] = []

func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)

func register_building(kind: String, cell: Vector2i, level_value: int = 1) -> void:
	var def: Dictionary = game.DEFS[kind]
	var node: Node3D = game.make_building(kind, level_value)
	var center: Vector3 = game._building_center(cell, def, 0)
	node.position = Vector3(center.x, game.island.terrain_height_at(center.x, center.z), center.z)
	game.add_child(node)
	game.buildings[cell] = {
		"type": kind, "node": node, "progress": 0.0, "pending": 0, "coin": null,
		"level": level_value, "rotation": 0, "construction_start": game._current_game_minute(),
		"construction_duration": 0.0, "construction_complete": true,
		"construction_notified": true, "bridge": false
	}
	for c in game._building_cells(cell, def, 0):
		game.occupied[c] = true
		game.cell_to_primary[c] = cell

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
	var school_cell := Vector2i(200, 200)
	var house_cell := Vector2i(230, 200)
	var second_house_cell := Vector2i(260, 200)
	check_value(game._residential_capacity() == 0 and game._capacity() == 0, "ville sans logement capacité nulle")
	register_building("ecole", school_cell)
	check_value(game._residential_capacity() == 0 and game._capacity() == 0, "école seule aucune capacité résidentielle")
	game.population = 5
	game._sync_population_to_capacity()
	check_value(game.population == 0, "population clampée sans logement")
	register_building("petite_maison_classique", house_cell)
	check_value(game._residential_capacity() == 10 and game._capacity() == 10, "ajout logement capacité 10")
	game._upgrade_building(house_cell)
	check_value(game._residential_capacity() == 12, "amélioration logement capacité 12")
	game.population = 12
	game._sell_building(house_cell)
	check_value(game._residential_capacity() == 0 and game.population == 0, "suppression logement met à jour capacité et population")
	check_value(game.buildings.has(school_cell) and game.DEFS[game.buildings[school_cell]["type"]]["cat"] == "services_publics", "école conservée hors capacité résidentielle")
	register_building("petite_maison_classique", second_house_cell)
	game.population = 9
	game.bonheur = 100
	game.current_utility_report = game.utility_services.calculate_report(game.buildings, game.DEFS, game.population, game.level)
	for category in game.Utilities.SERVICE_CATEGORIES:
		game.current_utility_report["coverage"][category]["active"] = true
		game.current_utility_report["coverage"][category]["ratio"] = 1.0
	game.population_change_progress = 0.99
	game.last_population_game_minute = game._current_game_minute() - 60.0
	game._update_population()
	check_value(game.population <= game._residential_capacity(), "croissance ne dépasse pas la capacité")
	check_value(game.population == 10, "arrivée limitée à la place libre")
	game.population_change_progress = 0.5
	game.last_population_game_minute = game._current_game_minute() - 60.0
	game._update_population()
	check_value(game.population == 10, "aucune arrivée à capacité pleine")
	game.bonheur = 50
	game.protected_population_floor = 4
	game.population_change_progress = 1.0
	game.last_population_game_minute = game._current_game_minute() - 60.0
	game._update_population()
	check_value(game.population <= game._residential_capacity() and game.population >= 4, "départs cohérents avec capacité et protection")
	game._sell_building(second_house_cell)
	register_building("petite_maison_classique", house_cell)
	game.population = 99
	game.save_game()
	var file := FileAccess.open(game.SAVE_PATH, FileAccess.READ)
	var parsed: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	parsed["save_version"] = 1
	parsed["population"] = 99
	file = FileAccess.open(game.SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(parsed))
	file.close()
	game.load_game()
	await process_frame
	check_value(game._residential_capacity() == 10 and game._capacity() == 10, "ancienne sauvegarde capacité réelle")
	check_value(game.population == 10, "ancienne sauvegarde population clampée")
	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("CAPACITY_CORRECTION_TESTS_OK")
		quit(0)
	else:
		printerr("CAPACITY_CORRECTION_TESTS_FAILED: %d" % failures.size())
		quit(1)
