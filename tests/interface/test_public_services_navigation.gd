extends SceneTree
var failures: Array[String] = []

func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)

func grid_text(game) -> String:
	var text := ""
	for child in game.building_grid.get_children():
		text += str(child.get("text"))
	return text

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game._show_public_service_groups()
	var text := grid_text(game)
	check_value(text.contains("ÉNERGIE"), "onglet énergie")
	check_value(text.contains("SERVICES À LA POPULATION"), "onglet population")
	check_value(text.contains("TRANSPORT"), "onglet transport")
	game._show_utility_groups()
	check_value(game.current_public_main_subcategory == "energy", "navigation énergie")
	check_value(grid_text(game).contains("Électricité"), "ressources énergie")
	game._show_population_service_groups()
	check_value(game.current_public_main_subcategory == "population", "navigation population")
	check_value(grid_text(game).contains("Pompiers"), "services population")
	game._show_public_transport()
	check_value(game.current_public_main_subcategory == "transport", "navigation transport")
	check_value(grid_text(game).contains("GESTION DES TRANSPORTS"), "gestion transport")
	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("PUBLIC_SERVICES_NAVIGATION_TESTS_OK")
		quit(0)
	else:
		quit(1)
