extends SceneTree

var game
var failures: Array[String] = []

func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)

func building(kind: String) -> Dictionary:
	return {
		"type": kind, "level": 1, "progress": 0.0, "pending": 0, "coin": null,
		"construction_start": 0.0, "construction_duration": 0.0,
		"construction_complete": true, "construction_notified": true,
		"rotation": 0, "bridge": false
	}

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	var house_cell := Vector2i(200, 200)
	var school_cell := Vector2i(210, 200)
	game.buildings[house_cell] = building("petite_maison_classique")
	game.buildings[school_cell] = building("ecole")
	check_value(game._residential_capacity() == 10, "l'école ne doit pas ajouter de places résidentielles")
	check_value(game._capacity() == 10, "la capacité legacy utilise uniquement la capacité résidentielle réelle")
	var report: Dictionary = game.utility_services.calculate_report(game.buildings, game.DEFS, 0, 100)
	for category in game.Utilities.SERVICE_CATEGORIES:
		report["coverage"][category]["active"] = true
		report["coverage"][category]["ratio"] = 1.0
	game.current_utility_report = report
	game.population = 0
	game.bonheur = 100
	game.last_population_game_minute = game._current_game_minute() - 30.0
	game._update_population()
	game.last_population_game_minute = game._current_game_minute() - 30.0
	game._update_population()
	check_value(game.population > 0, "la croissance intégrée doit ajouter des habitants après accumulation")
	check_value(game.population_arrivals_recent == game.population, "les arrivées réelles doivent être comptabilisées")
	game.buildings.clear()
	game.occupied.clear()
	game.cell_to_primary.clear()
	game.population_change_progress = 0.42
	game.population_arrivals_recent = 3
	game.save_game()
	game.load_game()
	await process_frame
	check_value(is_equal_approx(game.population_change_progress, 0.42), "la progression doit être restaurée")
	check_value(game.population_arrivals_recent == 3, "les arrivées récentes doivent être restaurées")
	game._show_population_panel()
	var diagnostic_text := ""
	for child in game.population_gauges.get_children():
		if child is Label:
			diagnostic_text += child.text + "\n"
	check_value(diagnostic_text.contains("DIAGNOSTIC DE CROISSANCE"), "le diagnostic doit être visible")
	check_value(diagnostic_text.contains("Capacité résidentielle"), "le diagnostic doit afficher la capacité résidentielle")
	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("POPULATION_INTEGRATION_TESTS_OK")
		quit(0)
	else:
		printerr("POPULATION_INTEGRATION_TESTS_FAILED: %d" % failures.size())
		quit(1)
