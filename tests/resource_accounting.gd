extends SceneTree

const Commercial = preload("res://scripts/commercial_config.gd")
const Utilities = preload("res://scripts/utility_services.gd")
const Economy = preload("res://scripts/economy_config.gd")
var game
var failures: Array[String] = []

func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)

func shop_def() -> Dictionary:
	return {"name": "Épicerie", "cat": "proximite", "cost": 200000, "time": 100.0, "income": 10000, "resource_multiplier": 3.0}

func private_evaluate(use: Dictionary, shares: Dictionary, recorded: bool = false, supplied: Dictionary = {}, imported: Dictionary = {}) -> Dictionary:
	return Commercial.evaluate("epicerie", shop_def(), 1, 100.0, 100.0, 100.0, 1.0, 0, use, shares, recorded, supplied, imported, true)

func network_case(local_amount: float, imported_amount: float) -> Dictionary:
	var utilities = Utilities.new()
	var b := {
		"type": "epicerie", "level": 1, "progress": 0.0,
		"construction_duration": 0.0, "construction_complete": true,
		"revenue_owner": "private"
	}
	var buildings := {Vector2i(1, 1): b}
	var defs := {"epicerie": shop_def()}
	var report: Dictionary = utilities.calculate_report(buildings, defs, 0, 1)
	for resource in Utilities.RESOURCE_KEYS:
		report["production"][resource] = 0.0
		report["supply"][resource] = 0.0
		report["distribution"][resource] = 0.0
		report["storage"][resource] = 100.0
		utilities.available[resource] = 0.0
		utilities.imported_available[resource] = 0.0
	utilities.available["electricity"] = local_amount + imported_amount
	utilities.imported_available["electricity"] = imported_amount
	utilities._integrate(1440.0, report)
	var evaluation := Commercial.evaluate_building("epicerie", defs["epicerie"], b, Vector2i(1, 1), buildings, defs, 0, 100, 1, utilities, true)
	return {"building": b, "evaluation": evaluation}

func register_game_shop(cell: Vector2i, supplied: Dictionary, imported: Dictionary) -> void:
	var def: Dictionary = game.DEFS["epicerie"]
	var node: Node3D = game.make_building("epicerie")
	var center: Vector3 = game._building_center(cell, def, 0)
	node.position = Vector3(center.x, game.island.terrain_height_at(center.x, center.z), center.z)
	game.add_child(node)
	game.buildings[cell] = {
		"type": "epicerie", "node": node, "progress": 0.0, "pending": 0,
		"pending_goods_cost": 0.0, "pending_private_expenses": 0.0,
		"resource_supplied": supplied.duplicate(true), "resource_imported_supplied": imported.duplicate(true),
		"resource_supply_recorded": true, "revenue_owner": "private", "coin": null,
		"level": 1, "rotation": 0, "construction_start": game._current_game_minute(),
		"construction_duration": 0.0, "construction_complete": true,
		"construction_notified": true, "bridge": false
	}
	for c in game._building_cells(cell, def, 0):
		game.occupied[c] = true
		game.cell_to_primary[c] = cell

func run_game_cycle(cell: Vector2i, reload_before_collection: bool = false) -> void:
	var b: Dictionary = game.buildings[cell]
	b["progress"] = float(game.DEFS["epicerie"]["time"])
	var expected: Dictionary = Commercial.evaluate_building("epicerie", game.DEFS["epicerie"], b, cell, game.buildings, game.DEFS, game.population, game.bonheur, game.level, game.utility_services, true)
	var expected_expenses := float(expected["goods_cost"]) + float(expected["fixed_cycle"]) + float(expected["chargeable_resource_cycle"])
	var private_before: float = game.private_argent
	var municipal_before: int = game.argent
	var collected_before: int = game.total_collected
	var xp_before: int = game.xp
	game._produce(0.0)
	check_value(int(game.buildings[cell]["pending"]) == int(expected["revenue"]), "chiffre d'affaires du cycle réel")
	check_value(is_equal_approx(float(game.buildings[cell]["pending_private_expenses"]), expected_expenses), "dépenses privées basées sur les livraisons")
	if reload_before_collection:
		game.save_game()
		game.load_game()
		await process_frame
		check_value(is_equal_approx(float(game.buildings[cell]["pending_private_expenses"]), expected_expenses), "dépenses privées conservées après rechargement")
		check_value(bool(game.buildings[cell]["resource_supply_recorded"]), "registre de livraison conservé après rechargement")
	game._collect_building(cell)
	var expected_net := snappedf(float(expected["revenue"]) - expected_expenses, 0.01)
	check_value(is_equal_approx(game.private_argent, snappedf(private_before + expected_net, 0.01)), "net privé correspondant à l'encaissement")
	check_value(game.argent == municipal_before and game.total_collected == collected_before, "aucun bénéfice privé dans la trésorerie municipale")
	check_value(game.xp == xp_before, "aucun XP de collecte commerciale")
	var private_after: float = game.private_argent
	game._collect_building(cell)
	check_value(is_equal_approx(game.private_argent, private_after) and game.argent == municipal_before, "pas de double encaissement")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var local := private_evaluate({"electricity": 10.0}, {"electricity": 0.0})
	check_value(is_zero_approx(float(local["imported_resource_cycle"])), "scénario local sans importation")
	check_value(is_equal_approx(float(local["chargeable_resource_cycle"]), float(local["local_resource_cycle"])), "resources locales facturées")
	check_value(is_equal_approx(float(local["net_cycle"]), float(local["revenue"]) - float(local["goods_cost"]) - float(local["fixed_cycle"]) - float(local["local_resource_cycle"])), "net local correct")

	var imported := private_evaluate({"electricity": 10.0}, {"electricity": 1.0})
	check_value(float(imported["imported_resource_cycle"]) > 0.0 and is_zero_approx(float(imported["local_resource_cycle"])), "scénario importé sans part locale")
	check_value(is_zero_approx(float(imported["chargeable_resource_cycle"])), "importation déjà payée non déduite du net privé")
	check_value(is_equal_approx(float(imported["net_cycle"]), float(imported["revenue"]) - float(imported["goods_cost"]) - float(imported["fixed_cycle"])), "net importé sans double déduction")

	var mixed := private_evaluate({"electricity": 10.0}, {"electricity": 0.25})
	check_value(is_equal_approx(float(mixed["chargeable_resource_cycle"]), float(mixed["resource_cycle"]) * 0.75), "mélange local importé")
	check_value(is_equal_approx(float(mixed["net_cycle"]), float(mixed["revenue"]) - float(mixed["goods_cost"]) - float(mixed["fixed_cycle"]) - float(mixed["local_resource_cycle"])), "net mélange correct")

	var all_resources := private_evaluate(
		{"electricity": 10.0, "water": 4.0, "gas": 2.0},
		{"electricity": 1.0, "water": 0.5, "gas": 0.0}
	)
	for resource in Utilities.RESOURCE_KEYS:
		var resource_cost: Dictionary = all_resources["resource_costs"][resource]
		check_value(is_equal_approx(float(resource_cost["local"]) + float(resource_cost["imported"]), float(resource_cost["total"])), "répartition locale importée " + resource)
	check_value(is_zero_approx(float(all_resources["resource_costs"]["electricity"]["local"])), "électricité importée sans part locale")
	check_value(is_equal_approx(float(all_resources["resource_costs"]["water"]["local"]), 2.0 * float(Economy.TARIFFS["water"])), "eau locale facturée")
	check_value(is_equal_approx(float(all_resources["resource_costs"]["gas"]["local"]), 2.0 * float(Economy.TARIFFS["gas"])), "gaz local facturé")

	var none := private_evaluate({"electricity": 10.0}, {}, true, {}, {})
	check_value(is_zero_approx(float(none["resource_cycle"])) and is_zero_approx(float(none["chargeable_resource_cycle"])), "aucune ressource non fournie facturée")
	check_value(is_equal_approx(float(none["net_cycle"]), float(none["revenue"]) - float(none["goods_cost"]) - float(none["fixed_cycle"])), "net sans ressource livrée")

	var shortage := private_evaluate({"electricity": 10.0}, {}, true, {"electricity": 4.0}, {"electricity": 1.0})
	check_value(is_equal_approx(float(shortage["resource_costs"]["electricity"]["cycle_quantity"]), 4.0), "quantité livrée en pénurie")
	check_value(is_equal_approx(float(shortage["local_resource_cycle"]), 3.0 * float(Economy.TARIFFS["electricity"])), "seule la part locale livrée est déduite")
	check_value(is_equal_approx(float(shortage["imported_resource_cycle"]), float(Economy.TARIFFS["electricity"])), "part importée livrée identifiée")

	var network_cases := [
		[3.0, 0.0, 3.0, 0.0, "local seul"],
		[0.0, 3.0, 3.0, 3.0, "importé seul"],
		[2.0, 1.0, 3.0, 1.0, "mélange"],
		[0.0, 0.0, 0.0, 0.0, "aucune livraison"],
		[1.0, 0.0, 1.0, 0.0, "pénurie"]
	]
	for case in network_cases:
		var result: Dictionary = network_case(float(case[0]), float(case[1]))
		var b: Dictionary = result["building"]
		var evaluation: Dictionary = result["evaluation"]
		check_value(is_equal_approx(float(b["resource_supplied"]["electricity"]), float(case[2])), "livraison réseau " + str(case[4]))
		check_value(is_equal_approx(float(b["resource_imported_supplied"]["electricity"]), float(case[3])), "part importée réseau " + str(case[4]))
		check_value(bool(b["resource_supply_recorded"]), "livraison effective enregistrée " + str(case[4]))
		check_value(is_equal_approx(float(evaluation["resource_costs"]["electricity"]["cycle_quantity"]), float(case[2])), "coût basé sur quantité livrée " + str(case[4]))
		check_value(is_equal_approx(float(evaluation["chargeable_resource_cycle"]), float(case[2] - case[3]) * float(Economy.TARIFFS["electricity"])), "seule la part locale livrée est facturable " + str(case[4]))

	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.level = 50
	game.argent = 100000000
	game.private_argent = 0.0
	game.population = 100
	game.bonheur = 100

	register_game_shop(Vector2i(200, 200), {"electricity": 3.0}, {"electricity": 0.0})
	await run_game_cycle(Vector2i(200, 200))
	register_game_shop(Vector2i(230, 200), {"electricity": 3.0}, {"electricity": 3.0})
	await run_game_cycle(Vector2i(230, 200))
	register_game_shop(Vector2i(260, 200), {"electricity": 3.0}, {"electricity": 1.0})
	await run_game_cycle(Vector2i(260, 200), true)
	register_game_shop(Vector2i(290, 200), {}, {})
	await run_game_cycle(Vector2i(290, 200))
	register_game_shop(Vector2i(320, 200), {"electricity": 1.0}, {"electricity": 0.0})
	await run_game_cycle(Vector2i(320, 200))

	var legacy := Commercial.evaluate_building("epicerie", game.DEFS["epicerie"], {"type": "epicerie", "level": 1, "revenue_owner": "municipal"}, Vector2i(-1, -1), game.buildings, game.DEFS, 100, 100, 50, game.utility_services)
	check_value(is_equal_approx(float(legacy["net_cycle"]), float(legacy["revenue"]) - float(legacy["goods_cost"]) - float(legacy["fixed_cycle"]) - float(legacy["resource_cycle"])), "ancien commerce municipal inchangé")

	var persistence_cell := Vector2i(350, 200)
	register_game_shop(persistence_cell, {"electricity": 2.0, "water": 1.0}, {"electricity": 1.0})
	game.buildings[persistence_cell]["pending_private_expenses"] = 45.67
	game.save_game()
	game.buildings[persistence_cell]["resource_supplied"] = {}
	game.buildings[persistence_cell]["resource_imported_supplied"] = {}
	game.buildings[persistence_cell]["resource_supply_recorded"] = false
	game.buildings[persistence_cell]["pending_private_expenses"] = 0.0
	game.load_game()
	await process_frame
	var restored: Dictionary = game.buildings[persistence_cell]
	check_value(is_equal_approx(float(restored["resource_supplied"]["electricity"]), 2.0), "livraison locale sauvegardée")
	check_value(is_equal_approx(float(restored["resource_supplied"]["water"]), 1.0), "livraison d'eau sauvegardée")
	check_value(is_equal_approx(float(restored["resource_imported_supplied"]["electricity"]), 1.0), "part importée sauvegardée")
	check_value(bool(restored["resource_supply_recorded"]), "indicateur de livraison restauré")
	check_value(is_equal_approx(float(restored["pending_private_expenses"]), 45.67), "dépenses privées en attente restaurées")

	game.save_game()
	var file := FileAccess.open(game.SAVE_PATH, FileAccess.READ)
	var parsed: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	for entry in parsed["buildings"]:
		if int(entry["x"]) == persistence_cell.x and int(entry["y"]) == persistence_cell.y:
			entry.erase("resource_supplied")
			entry.erase("resource_imported_supplied")
			entry.erase("resource_supply_recorded")
	file = FileAccess.open(game.SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(parsed))
	file.close()
	game.load_game()
	await process_frame
	var legacy_private: Dictionary = game.buildings[persistence_cell]
	check_value(str(legacy_private["revenue_owner"]) == "private", "ancien compte privé conservé")
	check_value(is_equal_approx(float(legacy_private["pending_private_expenses"]), 45.67), "anciennes dépenses privées non recalculées")
	check_value(bool(legacy_private["resource_supply_recorded"]), "ancien compte privé initialisé sans recalcul")
	check_value(legacy_private["resource_supplied"].is_empty() and legacy_private["resource_imported_supplied"].is_empty(), "aucune livraison fictive inventée")

	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("RESOURCE_ACCOUNTING_TESTS_OK")
		quit(0)
	else:
		printerr("RESOURCE_ACCOUNTING_TESTS_FAILED: %d" % failures.size())
		quit(1)
