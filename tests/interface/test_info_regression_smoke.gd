extends SceneTree
const Commercial = preload("res://scripts/commercial_config.gd")
var failures: Array[String] = []
func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)
func find_cell(game, kind: String) -> Vector2i:
	var def: Dictionary = game.DEFS[kind]
	for y in range(200, 300):
		for x in range(200, 300):
			var cell := Vector2i(x, y)
			if game._load_cells_are_free(cell, def, 0, kind) and not game.island.nature_near(game._building_center(cell, def, 0), game._building_radius(def)):
				return cell
	return Vector2i(-1, -1)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.level = 100
	game.argent = 100000000
	check_value(game.DEFS.size() > 100, "définitions présentes")
	check_value(game.CATEGORIES["amenagement"].size() == 109, "catalogue urbain enrichi de trois transports")
	check_value(game.CATEGORIES["residences"].size() == 15, "résidences conservées")
	check_value(game.CATEGORIES["cote"]["maison"].size() == 5, "côte conservée")
	check_value(int(game.DEFS["mairie"]["cost"]) == 0, "mairie gratuite")
	for kind in game.DEFS:
		if str(game.DEFS[kind].get("cat", "")) == "voirie":
			check_value(int(game.DEFS[kind]["xp"]) == 0, "voirie sans XP " + kind)
	var house_cell := find_cell(game, "petite_maison_classique")
	var shop_cell := Vector2i(-1, -1)
	var route_cell := Vector2i(-1, -1)
	check_value(house_cell.x >= 0, "emplacement maison disponible")
	if house_cell.x >= 0:
		game.mode = "petite_maison_classique"
		game.build_rotation = 0
		check_value(game._place_building_at_cell(house_cell, true, false), "placement maison")
	shop_cell = find_cell(game, "epicerie")
	check_value(shop_cell.x >= 0, "emplacement commerce disponible")
	if shop_cell.x >= 0:
		game.mode = "epicerie"
		game.build_rotation = 0
		check_value(game._place_building_at_cell(shop_cell, true, false), "placement commerce")
	route_cell = find_cell(game, "route")
	check_value(route_cell.x >= 0, "emplacement route disponible")
	if route_cell.x >= 0:
		game.mode = "route"
		game.build_rotation = 0
		check_value(game._place_building_at_cell(route_cell, true, false), "placement route")
	for cell in [house_cell, shop_cell]:
		if game.buildings.has(cell):
			game.buildings[cell]["construction_complete"] = true
	if game.buildings.has(shop_cell):
		game.population = 100
		game.bonheur = 100
		game.buildings[shop_cell]["progress"] = float(game.DEFS["epicerie"]["time"])
		var expected_commercial: Dictionary = Commercial.evaluate_building("epicerie", game.DEFS["epicerie"], game.buildings[shop_cell], shop_cell, game.buildings, game.DEFS, game.population, game.bonheur, game.level, game.utility_services)
		game._produce(0.0)
		check_value(int(game.buildings[shop_cell]["pending"]) == int(expected_commercial["revenue"]), "production commerce selon la clientèle")
		check_value(is_equal_approx(float(game.buildings[shop_cell]["pending_goods_cost"]), float(expected_commercial["goods_cost"])), "coût marchandises lié à la production")
	var building_count: int = game.buildings.size()
	var pending: int = int(game.buildings[shop_cell]["pending"]) if game.buildings.has(shop_cell) else 0
	game.save_game()
	game.load_game()
	await process_frame
	check_value(game.buildings.size() == building_count, "bâtiments conservés")
	if game.buildings.has(shop_cell):
		check_value(int(game.buildings[shop_cell]["pending"]) == pending, "revenus conservés")
	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("INFO_REGRESSION_SMOKE_TESTS_OK")
	quit(0 if failures.is_empty() else 1)
