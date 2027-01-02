extends SceneTree

const Commercial = preload("res://scripts/commercial_config.gd")
var game
var failures: Array[String] = []


func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)


func _initialize() -> void:
	call_deferred("_run")


func make_defs() -> Dictionary:
	return {
		"house": {"cat": "habitation"},
		"shop": {"cat": "proximite", "time": 100.0, "cost": 100, "income": 1, "random": false},
		"route": {"cat": "voirie"}
	}


func make_building(kind: String, complete: bool, duration: float = 10.0) -> Dictionary:
	return {
		"type": kind, "level": 1, "construction_start": 0.0,
		"construction_duration": duration, "construction_complete": complete
	}


func register_building(kind: String, cell: Vector2i, complete: bool, duration: float) -> void:
	var def: Dictionary = game.DEFS[kind]
	var node: Node3D = game.make_building(kind)
	var center: Vector3 = game._building_center(cell, def, 0)
	node.position = Vector3(center.x, game.island.terrain_height_at(center.x, center.z), center.z)
	game.add_child(node)
	game.buildings[cell] = {
		"type": kind, "node": node, "coin": null, "progress": 0.0, "pending": 0,
		"pending_goods_cost": 0.0, "pending_private_expenses": 0.0,
		"pending_fiscal_tax": 0, "pending_fiscal_category": "", "revenue_owner": "municipal",
		"level": 1, "rotation": 0, "auto_rotation": true, "bridge": false,
		"construction_start": 0.0, "construction_duration": duration,
		"construction_complete": complete, "construction_notified": complete
	}
	for c in game._building_cells(cell, def, 0):
		game.occupied[c] = true
		game.cell_to_primary[c] = cell


func complete_building(cell: Vector2i) -> void:
	var b: Dictionary = game.buildings[cell]
	b["construction_complete"] = true
	b["construction_duration"] = 0.0
	b["construction_notified"] = true
	game._set_construction_site_visual(b, false)


func run_unit_checks() -> void:
	var defs := make_defs()
	var target := Vector2i.ZERO
	var unfinished_home := make_building("house", false)
	var finished_home := make_building("house", true, 0.0)
	var unfinished_shop := make_building("shop", false)
	var finished_shop := make_building("shop", true, 0.0)
	var unfinished_route := make_building("route", false)
	var buildings := {
		target: finished_shop,
		Vector2i(-5, 0): unfinished_home,
		Vector2i(5, 0): finished_home,
		Vector2i(1, 0): unfinished_shop,
		Vector2i(2, 0): finished_shop,
		Vector2i(-2, 0): unfinished_route
	}
	var nearby_at_start := Commercial.nearby_population(buildings, defs, target, 100, 20, 0.0)
	var expected_nearby := Commercial.nearby_population({Vector2i(5, 0): finished_home}, defs, target, 100, 20, 0.0)
	check_value(is_equal_approx(nearby_at_start, expected_nearby), "seul le logement opérationnel contribue à la population proche")
	check_value(is_zero_approx(Commercial.nearby_population({Vector2i(-5, 0): unfinished_home}, defs, target, 100, 20, 0.0)), "logement en construction exclu de la population proche")
	check_value(is_equal_approx(Commercial.nearby_population({}, defs, target, 100, 20, 0.0), 20.0), "repli sans logement conservé")
	var nearby_at_completion := Commercial.nearby_population(buildings, defs, target, 100, 20, 10.0)
	var expected_at_completion := Commercial.nearby_population({Vector2i(-5, 0): unfinished_home, Vector2i(5, 0): finished_home}, defs, target, 100, 20, 10.0)
	check_value(is_equal_approx(nearby_at_completion, expected_at_completion), "logement opérationnel à l'échéance réintégré")
	check_value(Commercial.competition_count(buildings, defs, target, 20, 0.0) == 1, "commerce en construction exclu de la concurrence")
	check_value(Commercial.competition_count(buildings, defs, target, 20, 10.0) == 2, "concurrence rétablie à l'échéance")
	check_value(is_equal_approx(Commercial.accessibility(buildings, defs, target, 0.0), 0.35), "route en construction ne valide pas l'accessibilité")
	check_value(is_equal_approx(Commercial.accessibility(buildings, defs, target, 10.0), 1.0), "route opérationnelle valide l'accessibilité")


func _run() -> void:
	run_unit_checks()
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.level = 100
	game.argent = 100000000
	game.population = 10
	game.bonheur = 100
	game.utility_services.day = 1
	game.utility_services.minute = 0.0
	var shop_cell := Vector2i(220, 200)
	var home_cell := Vector2i(190, 200)
	var competitor_cell := Vector2i(250, 200)
	var route_cell := Vector2i(218, 200)
	register_building("epicerie", shop_cell, false, 10.0)
	register_building("petite_maison_classique", home_cell, true, 0.0)
	register_building("epicerie", competitor_cell, false, 10.0)
	register_building("route", route_cell, false, 10.0)
	game.buildings[shop_cell]["progress"] = float(game.DEFS["epicerie"]["time"])
	game._produce(0.0)
	check_value(int(game.buildings[shop_cell]["pending"]) == 0, "chantier ne produit aucun revenu prématuré")
	var before_reload: Dictionary = Commercial.evaluate_building("epicerie", game.DEFS["epicerie"], game.buildings[shop_cell], shop_cell, game.buildings, game.DEFS, game.population, game.bonheur, game.level, game.utility_services, false, game._current_game_minute())
	var before_nearby := Commercial.nearby_population(game.buildings, game.DEFS, shop_cell, game.population, 35.0, game._current_game_minute())
	check_value(before_nearby > 0.0, "logement opérationnel contribue à la population proche")
	game.save_game()
	game.load_game()
	await process_frame
	await process_frame
	game.bonheur = 100
	var after_reload: Dictionary = Commercial.evaluate_building("epicerie", game.DEFS["epicerie"], game.buildings[shop_cell], shop_cell, game.buildings, game.DEFS, game.population, game.bonheur, game.level, game.utility_services, false, game._current_game_minute())
	check_value(int(before_reload["revenue"]) == int(after_reload["revenue"]), "chiffre d'affaires stable après rechargement")
	check_value(is_equal_approx(float(before_reload["customers"]), float(after_reload["customers"])), "clientèle stable après rechargement")
	check_value(is_equal_approx(before_nearby, Commercial.nearby_population(game.buildings, game.DEFS, shop_cell, game.population, 35.0, game._current_game_minute())), "population proche stable après rechargement")
	check_value(Commercial.competition_count(game.buildings, game.DEFS, shop_cell, 35.0, game._current_game_minute()) == 0, "concurrence non opérationnelle toujours exclue après rechargement")
	check_value(is_equal_approx(Commercial.accessibility(game.buildings, game.DEFS, shop_cell, game._current_game_minute()), 0.35), "route non opérationnelle toujours exclue après rechargement")
	for cell in [shop_cell, home_cell, competitor_cell, route_cell]:
		complete_building(cell)
	game.save_game()
	game.load_game()
	await process_frame
	await process_frame
	game.bonheur = 100
	check_value(Commercial.nearby_population(game.buildings, game.DEFS, shop_cell, game.population, 35.0, game._current_game_minute()) > 0.0, "population proche rétablie après achèvement")
	check_value(Commercial.competition_count(game.buildings, game.DEFS, shop_cell, 35.0, game._current_game_minute()) == 1, "concurrence rétablie après achèvement")
	check_value(is_equal_approx(Commercial.accessibility(game.buildings, game.DEFS, shop_cell, game._current_game_minute()), 1.0), "accessibilité rétablie après achèvement")
	game.buildings[shop_cell]["progress"] = float(game.DEFS["epicerie"]["time"])
	game._produce(0.0)
	check_value(int(game.buildings[shop_cell]["pending"]) > 0, "production rétablie après achèvement")
	var pending_before_reload := int(game.buildings[shop_cell]["pending"])
	game.save_game()
	game.load_game()
	await process_frame
	await process_frame
	check_value(int(game.buildings[shop_cell]["pending"]) == pending_before_reload, "revenu produit conservé après second rechargement")
	game.queue_free()
	await process_frame
	await process_frame
	if failures.is_empty():
		print("OPERATIONAL_BUILDINGS_TESTS_OK")
		quit(0)
	else:
		printerr("OPERATIONAL_BUILDINGS_TESTS_FAILED: %d" % failures.size())
		quit(1)
