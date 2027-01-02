extends SceneTree

const Economy = preload("res://scripts/economy_config.gd")
const Commercial = preload("res://scripts/commercial_config.gd")
const Utilities = preload("res://scripts/utility_services.gd")
var game
var failures: Array[String] = []

func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)

func find_free(kind: String) -> Vector2i:
	var def: Dictionary = game.DEFS[kind]
	for radius in range(0, 120):
		for dx in range(-radius, radius + 1):
			for dz in range(-radius, radius + 1):
				if maxi(absi(dx), absi(dz)) != radius:
					continue
				var cell := Vector2i(250, 250) + Vector2i(dx, dz)
				if not game._load_cells_are_free(cell, def, 0, kind):
					continue
				if game.island.nature_near(game._building_center(cell, def, 0), game._building_radius(def)):
					continue
				return cell
	return Vector2i(-1, -1)

func register_building(kind: String, cell: Vector2i, owner: String) -> void:
	var def: Dictionary = game.DEFS[kind]
	var node: Node3D = game.make_building(kind)
	var center: Vector3 = game._building_center(cell, def, 0)
	node.position = Vector3(center.x, game.island.terrain_height_at(center.x, center.z), center.z)
	game.add_child(node)
	game.buildings[cell] = {
		"type": kind, "node": node, "progress": 0.0, "pending": 0,
		"pending_goods_cost": 0.0, "pending_private_expenses": 0.0,
		"revenue_owner": owner, "coin": null, "level": 1, "rotation": 0,
		"construction_start": game._current_game_minute(), "construction_duration": 0.0,
		"construction_complete": true, "construction_notified": true, "bridge": false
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

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	check_value(Economy.housing_price_for("petite_maison", "moderne") == Economy.price_for("petite_maison_moderne"), "prix residential centralisé")
	check_value(Economy.price_for("epicerie", 1) == 200000, "prix commerce centralisé")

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

	var public_cost: Dictionary = Utilities.cost_for_building("caserne_pompiers", game.DEFS["caserne_pompiers"])
	check_value(is_equal_approx(float(public_cost["operating"]), 8.0) and is_equal_approx(float(public_cost["maintenance"]), 4.0), "coûts publics explicites conservés")
	var utility_cost: Dictionary = Utilities.cost_for_building("eolienne", game.DEFS["eolienne"])
	check_value(is_equal_approx(float(utility_cost["operating"]), 2.0) and is_equal_approx(float(utility_cost["maintenance"]), 1.0), "coûts infrastructure explicites conservés")

	var shop_cell := find_free("epicerie")
	check_value(shop_cell.x >= 0, "emplacement commerce construction")
	if shop_cell.x < 0:
		game.queue_free()
		quit(1)
		return
	game.mode = "epicerie"
	game.build_rotation = 0
	var money_before_build: int = game.argent
	var xp_before_build: int = game.xp
	check_value(game._place_building_at_cell(shop_cell, true, false), "construction commerce")
	check_value(game.argent == money_before_build - int(game.DEFS["epicerie"]["cost"]), "paiement construction exact")
	check_value(game.xp > xp_before_build, "XP construction légitime conservée")
	complete_building(shop_cell)
	game.buildings[shop_cell]["resource_supplied"] = {"electricity": 3.0}
	game.buildings[shop_cell]["resource_imported_supplied"] = {}
	game.buildings[shop_cell]["resource_supply_recorded"] = true
	game.buildings[shop_cell]["progress"] = float(game.DEFS["epicerie"]["time"])
	var expected: Dictionary = Commercial.evaluate_building("epicerie", game.DEFS["epicerie"], game.buildings[shop_cell], shop_cell, game.buildings, game.DEFS, game.population, game.bonheur, game.level, game.utility_services, true)
	var expected_private_expenses := float(expected["goods_cost"]) + float(expected["fixed_cycle"]) + float(expected["chargeable_resource_cycle"])
	check_value(is_equal_approx(float(expected["gross_margin_cycle"]), float(expected["revenue"]) - float(expected["goods_cost"])), "marge brute calculée")
	check_value(is_equal_approx(float(expected["net_cycle"]), float(expected["revenue"]) - expected_private_expenses), "bénéfice net complet")
	game._produce(0.0)
	check_value(int(game.buildings[shop_cell]["pending"]) == int(expected["revenue"]), "chiffre d'affaires produit")
	check_value(is_equal_approx(float(game.buildings[shop_cell]["pending_private_expenses"]), expected_private_expenses), "dépenses privées accumulées")
	check_value(is_zero_approx(float(game.utility_services.daily_commercial_goods_cost)), "marchandises privées non facturées à la mairie")
	var private_report: Dictionary = game.utility_services.calculate_report(game.buildings, game.DEFS, game.population, game.level)
	check_value(float(private_report["private_consumption"]["electricity"]) > 0.0, "consommation privée identifiée")
	check_value(float(private_report["municipal_consumption"]["electricity"]) < float(private_report["consumption"]["electricity"]), "consommation municipale séparée")
	var zero := {"electricity": 0.0, "water": 0.0, "gas": 0.0}
	var private_billing = Utilities.new()
	check_value(private_billing._generate_billing(private_report, 20, zero, zero, 0.0).is_empty(), "aucune facture municipale pour commerce privé")

	var municipal_before: int = game.argent
	var collected_before: int = game.total_collected
	var private_before: float = game.private_argent
	var xp_before_collection: int = game.xp
	game._collect_building(shop_cell)
	var expected_net := snappedf(float(expected["revenue"]) - expected_private_expenses, 0.01)
	check_value(is_equal_approx(game.private_argent, snappedf(private_before + expected_net, 0.01)), "bénéfice net privé crédité")
	check_value(is_equal_approx(game.private_argent * 100.0, round(game.private_argent * 100.0)), "compte privé arrondi au centime")
	check_value(game.argent == municipal_before and game.total_collected == collected_before, "aucun bénéfice privé dans la mairie")
	check_value(game.xp == xp_before_collection, "aucun XP de collecte commerciale")
	var private_after: float = game.private_argent
	game._collect_building(shop_cell)
	check_value(is_equal_approx(game.private_argent, private_after) and game.argent == municipal_before, "pas de double paiement commercial")

	game.save_game()
	var saved_private: float = game.private_argent
	var saved_municipal: int = game.argent
	var saved_xp: int = game.xp
	game.private_argent = 999.0
	game.argent = 1
	game.xp = 0
	game.load_game()
	await process_frame
	check_value(is_equal_approx(game.private_argent, saved_private), "compte privé sauvegardé")
	check_value(game.argent == saved_municipal and game.xp == saved_xp, "solde municipal et XP sauvegardés")
	check_value(str(game.buildings[shop_cell]["revenue_owner"]) == "private", "propriétaire commercial sauvegardé")
	game._collect_building(shop_cell)
	check_value(is_equal_approx(game.private_argent, saved_private), "pas de paiement répété après rechargement")

	var house_cell := find_free("petite_maison_classique")
	check_value(house_cell.x >= 0, "emplacement habitation")
	if house_cell.x >= 0:
		register_building("petite_maison_classique", house_cell, "municipal")
		game.buildings[house_cell]["pending"] = 1000
		var house_money: int = game.argent
		var house_xp: int = game.xp
		game._collect_all_housing_income()
		check_value(game.argent == house_money + 1000, "recette résidentielle municipale")
		check_value(game.xp == house_xp, "aucun XP de collecte résidentielle")
		game._collect_all_housing_income()
		check_value(game.argent == house_money + 1000, "pas de double paiement résidentiel")

	var legacy_cell := find_free("boucherie")
	if legacy_cell.x >= 0:
		register_building("boucherie", legacy_cell, "municipal")
		game.buildings[legacy_cell]["pending"] = 500
		var legacy_money: int = game.argent
		var legacy_private: float = game.private_argent
		var legacy_xp: int = game.xp
		game._collect_building(legacy_cell)
		check_value(game.argent == legacy_money + 500 and is_equal_approx(game.private_argent, legacy_private), "ancien revenu municipal préservé")
		check_value(game.xp == legacy_xp, "aucun XP de collecte legacy")

	var utilities = Utilities.new()
	var paid := {"id": "paid", "status": "paid", "total": 123.45, "payment_amount": 124, "paid_day": 4}
	var unpaid := {"id": "unpaid", "status": "unpaid", "total": 77.7, "payment_amount": 78}
	utilities.invoices = [paid, unpaid]
	utilities.payment_history = [{"invoice_id": "paid", "amount": 124, "custom": "conserver"}]
	var history_before := JSON.stringify(utilities.payment_history)
	utilities.migrate_legacy_money({})
	check_value(is_equal_approx(float(utilities.invoices[0]["total"]), 123.45) and int(utilities.invoices[0]["payment_amount"]) == 124, "historique payée inchangé")
	check_value(is_equal_approx(float(utilities.invoices[1]["total"]), 77.7) and str(utilities.invoices[1]["status"]) == "unpaid", "facture impayée inchangée")
	check_value(JSON.stringify(utilities.payment_history) == history_before, "historique financier inchangé")

	game.objectives = [{"id": "test_objective", "text": "Objectif test", "type": "level", "target": 1, "reward_argent": 100, "reward_xp": 5, "done": false}]
	game.level = 1
	game.xp = 0
	game.argent = 1000
	game._check_objectives()
	check_value(game.argent == 1100 and game.xp == 5, "récompense objectif légitime")
	var objective_money: int = game.argent
	var objective_xp: int = game.xp
	game._check_objectives()
	check_value(game.argent == objective_money and game.xp == objective_xp, "pas de récompense objectif répétée")
	game.save_game()
	game.load_game()
	await process_frame
	game._check_objectives()
	check_value(game.argent == objective_money and game.xp == objective_xp, "pas de récompense objectif après rechargement")

	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("ECONOMY_PHASE2_TESTS_OK")
		quit(0)
	else:
		printerr("ECONOMY_PHASE2_TESTS_FAILED: %d" % failures.size())
		quit(1)
