extends SceneTree

const FiscalSystem = preload("res://scripts/fiscal_system.gd")
const Economy = preload("res://scripts/economy_config.gd")
const Commercial = preload("res://scripts/commercial_config.gd")
var game
var failures: Array[String] = []


func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)


func register_building(kind: String, cell: Vector2i, owner: String) -> void:
	var def: Dictionary = game.DEFS[kind]
	var node: Node3D = game.make_building(kind)
	var center: Vector3 = game._building_center(cell, def, 0)
	node.position = Vector3(center.x, game.island.terrain_height_at(center.x, center.z), center.z)
	game.add_child(node)
	game.buildings[cell] = {
		"type": kind, "node": node, "progress": 0.0, "pending": 0,
		"pending_goods_cost": 0.0, "pending_private_expenses": 0.0,
		"pending_fiscal_tax": 0, "pending_fiscal_category": "",
		"resource_supplied": {}, "resource_imported_supplied": {}, "resource_supply_recorded": true,
		"revenue_owner": owner, "coin": null, "level": 1, "rotation": 0,
		"construction_start": game._current_game_minute(), "construction_duration": 0.0,
		"construction_complete": true, "construction_notified": true, "bridge": false
	}
	for c in game._building_cells(cell, def, 0):
		game.occupied[c] = true
		game.cell_to_primary[c] = cell


func run_cycle(cell: Vector2i) -> void:
	var b: Dictionary = game.buildings[cell]
	b["progress"] = float(game.DEFS[b["type"]]["time"])
	game._produce(0.0)


func content_text(content: VBoxContainer) -> String:
	var text := ""
	for child in content.get_children():
		if child is Label:
			text += str(child.text) + "\n"
	return text


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var fiscal = FiscalSystem.new()
	check_value(is_equal_approx(fiscal.rate("residential"), 100.0), "taux résidentiel par défaut")
	check_value(is_zero_approx(fiscal.rate("commercial")) and is_zero_approx(fiscal.rate("industrial")), "taux commerciaux et industriels initiaux neutres")
	check_value(fiscal.residential_tax(100) == 50000, "barème résidentiel actuel conservé")
	check_value(fiscal.residential_tax(100, 120) == 60000, "taxe résidentielle configurable")
	check_value(fiscal.tax_for("commercial", 10000, 10) == 1000, "calcul de la taxe commerciale")
	check_value(fiscal.tax_for("industrial", 10000, 20) == 2000, "calcul de la taxe industrielle")
	check_value(FiscalSystem.category_for_def({"cat": "usine"}) == "industrial", "catégorie industrielle réelle")
	check_value(FiscalSystem.category_for_def({"cat": "proximite"}) == "commercial", "catégorie commerciale réelle")
	check_value(fiscal.set_rate("residential", 120) and is_equal_approx(fiscal.rate("residential"), 120.0), "modification résidentielle")
	check_value(is_zero_approx(fiscal.rate("commercial")) and is_zero_approx(fiscal.rate("industrial")), "modification indépendante des autres taux")
	check_value(fiscal.set_rate("commercial", 10) and is_equal_approx(fiscal.rate("commercial"), 10.0), "modification commerciale indépendante")
	check_value(fiscal.set_rate("industrial", 20) and is_equal_approx(fiscal.rate("industrial"), 20.0), "modification industrielle indépendante")
	check_value(is_equal_approx(fiscal.rate("commercial"), 10.0), "les autres taux ne sont pas écrasés")
	fiscal.set_rate("commercial", 1000)
	check_value(is_equal_approx(fiscal.rate("commercial"), float(FiscalSystem.MAX_RATES["commercial"])), "plafond commercial")
	fiscal.set_rate("commercial", -10)
	check_value(is_zero_approx(fiscal.rate("commercial")), "plancher commercial")
	fiscal.reset()
	var neutral_modifier := fiscal.happiness_modifier()
	fiscal.set_rate("residential", 200)
	var high_modifier := fiscal.happiness_modifier()
	fiscal.set_rate("residential", 0)
	var low_modifier := fiscal.happiness_modifier()
	check_value(is_zero_approx(neutral_modifier) and high_modifier < neutral_modifier and low_modifier > neutral_modifier, "impact progressif du bonheur")
	fiscal.set_rate("commercial", 10)
	fiscal.record_collection("commercial", 123)
	var restored = FiscalSystem.new()
	restored.from_dict(fiscal.to_dict())
	check_value(is_equal_approx(restored.rate("commercial"), 10.0) and int(restored.collected["commercial"]) == 123, "sauvegarde pure des taux et recettes")
	restored.from_dict({})
	check_value(is_equal_approx(restored.rate("residential"), 100.0) and int(restored.collected["commercial"]) == 0, "valeurs par défaut des anciennes données")

	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.level = 50
	game.population = 100
	game.bonheur = 100
	game.argent = 1000000
	game.private_argent = 0.0
	game.fiscal_system.reset()
	var mairie_cell := Vector2i(280, 280)
	var municipal_shop_cell := Vector2i(200, 200)
	var private_shop_cell := Vector2i(230, 200)
	var industrial_cell := Vector2i(260, 200)
	register_building("mairie", mairie_cell, "municipal")
	register_building("epicerie", municipal_shop_cell, "municipal")
	register_building("epicerie", private_shop_cell, "private")
	register_building("usine", industrial_cell, "private")

	game.fiscal_system.reset()
	game.bonheur = 100
	var activity_report: Dictionary = game.utility_services.calculate_report(game.buildings, game.DEFS, game.population, game.level)
	activity_report["happiness"] = 100.0
	game._update_utility_happiness(1.0, activity_report)
	check_value(game.bonheur == 100, "bonheur neutre aux taux par défaut")
	game.fiscal_system.set_rate("commercial", 50)
	game._update_utility_happiness(1.0, activity_report)
	check_value(game.bonheur < 100, "pression fiscale réduite dans le bonheur réel")
	var taxed_activity: Dictionary = Commercial.evaluate_building("epicerie", game.DEFS["epicerie"], game.buildings[private_shop_cell], private_shop_cell, game.buildings, game.DEFS, game.population, game.bonheur, game.level, game.utility_services, true)
	game.bonheur = 100
	var normal_activity: Dictionary = Commercial.evaluate_building("epicerie", game.DEFS["epicerie"], game.buildings[private_shop_cell], private_shop_cell, game.buildings, game.DEFS, game.population, game.bonheur, game.level, game.utility_services, true)
	check_value(int(taxed_activity["revenue"]) < int(normal_activity["revenue"]), "activité commerciale pénalisée par le bonheur fiscal")
	game.fiscal_system.reset()
	game.bonheur = 100

	game.mairie_tab = "fiscal"
	var fiscal_content := VBoxContainer.new()
	game._mairie_fiscal_content(fiscal_content)
	var fiscal_text := content_text(fiscal_content)
	check_value(fiscal_text.contains("FISCALITÉ municipale") or fiscal_text.contains("FISCALITÉ MUNICIPALE"), "interface fiscale présente")
	check_value(fiscal_text.contains("Taxe Résidentielle") and fiscal_text.contains("Taxe Commerciale") and fiscal_text.contains("Taxe Industrielle"), "trois catégories dans l'interface")
	fiscal_content.free()
	var finances_content := VBoxContainer.new()
	game._mairie_finances_content(finances_content, game.utility_services.calculate_report(game.buildings, game.DEFS, game.population, game.level))
	var finances_text := content_text(finances_content)
	check_value(finances_text.contains("Taxe résidentielle encaissée") and finances_text.contains("Taxe commerciale encaissée") and finances_text.contains("Taxe industrielle encaissée"), "répartition des recettes dans les finances")
	check_value(finances_text.contains("Dépenses municipales payées") and finances_text.contains("trésorerie actuelle"), "dépenses et trésorerie dans les finances")
	finances_content.free()
	game._change_fiscal_rate("commercial", 10.0)
	check_value(is_equal_approx(game.fiscal_system.rate("commercial"), 10.0), "bouton de modification du taux commercial")
	check_value(is_equal_approx(game.fiscal_system.rate("residential"), 100.0) and is_zero_approx(game.fiscal_system.rate("industrial")), "réglage indépendant dans le jeu")

	game.fiscal_system.set_rate("residential", 120)
	var municipal_before: int = game.argent
	var collected_before: int = game.total_collected
	var fiscal_before := int(game.fiscal_system.collected["residential"])
	var expected_residential: int = game.fiscal_system.residential_tax(game.population)
	run_cycle(mairie_cell)
	check_value(int(game.buildings[mairie_cell]["pending_fiscal_tax"]) == expected_residential, "impôt résidentiel produit au taux courant")
	game._collect_building(mairie_cell)
	check_value(game.argent == municipal_before + expected_residential, "recette résidentielle créditée une fois")
	check_value(game.total_collected == collected_before + expected_residential, "compteur municipal résidentiel exact")
	check_value(int(game.fiscal_system.collected["residential"]) == fiscal_before + expected_residential, "historique fiscal résidentiel exact")
	var residential_after: int = game.argent
	game._collect_building(mairie_cell)
	check_value(game.argent == residential_after, "pas de double encaissement résidentiel")

	game.fiscal_system.set_rate("commercial", 10)
	var expected_municipal: Dictionary = Commercial.evaluate_building("epicerie", game.DEFS["epicerie"], game.buildings[municipal_shop_cell], municipal_shop_cell, game.buildings, game.DEFS, game.population, game.bonheur, game.level, game.utility_services)
	var expected_municipal_tax: int = game.fiscal_system.tax_for("commercial", expected_municipal["revenue"])
	run_cycle(municipal_shop_cell)
	check_value(int(game.buildings[municipal_shop_cell]["pending"]) == int(expected_municipal["revenue"]), "chiffre d'affaires municipal conservé")
	check_value(int(game.buildings[municipal_shop_cell]["pending_fiscal_tax"]) == expected_municipal_tax, "taxe commerciale municipale identifiée")
	municipal_before = game.argent
	collected_before = game.total_collected
	var commercial_before := int(game.fiscal_system.collected["commercial"])
	game._collect_building(municipal_shop_cell)
	check_value(game.argent == municipal_before + int(expected_municipal["revenue"]), "la taxe municipale n'est pas ajoutant une seconde recette")
	check_value(game.total_collected == collected_before + int(expected_municipal["revenue"]), "collecte municipale unique")
	check_value(int(game.fiscal_system.collected["commercial"]) == commercial_before + expected_municipal_tax, "part fiscale commerciale réelle")
	var municipal_after: int = game.argent
	game._collect_building(municipal_shop_cell)
	check_value(game.argent == municipal_after, "pas de double encaissement commercial municipal")

	game.fiscal_system.set_rate("commercial", 10)
	var expected_private: Dictionary = Commercial.evaluate_building("epicerie", game.DEFS["epicerie"], game.buildings[private_shop_cell], private_shop_cell, game.buildings, game.DEFS, game.population, game.bonheur, game.level, game.utility_services, true)
	var expected_private_expenses := float(expected_private["goods_cost"]) + float(expected_private["fixed_cycle"]) + float(expected_private["chargeable_resource_cycle"])
	var expected_private_tax: int = game.fiscal_system.tax_for("commercial", expected_private["revenue"])
	run_cycle(private_shop_cell)
	municipal_before = game.argent
	collected_before = game.total_collected
	var private_before: float = game.private_argent
	commercial_before = int(game.fiscal_system.collected["commercial"])
	game._collect_building(private_shop_cell)
	var expected_net := snappedf(float(expected_private["revenue"]) - expected_private_expenses - float(expected_private_tax), 0.01)
	check_value(is_equal_approx(game.private_argent, snappedf(private_before + expected_net, 0.01)), "net privé après taxe exacte")
	check_value(game.argent == municipal_before + expected_private_tax, "taxe privée transférée à la mairie")
	check_value(game.total_collected == collected_before + expected_private_tax, "seule la taxe privée entre dans les collectes municipales")
	check_value(int(game.fiscal_system.collected["commercial"]) == commercial_before + expected_private_tax, "historique fiscal du commerce privé")
	var private_after: float = game.private_argent
	var municipal_after_private: int = game.argent
	game._collect_building(private_shop_cell)
	check_value(is_equal_approx(game.private_argent, private_after) and game.argent == municipal_after_private, "pas de double transfert privé")

	game.fiscal_system.set_rate("industrial", 20)
	var expected_industrial: Dictionary = Commercial.evaluate_building("usine", game.DEFS["usine"], game.buildings[industrial_cell], industrial_cell, game.buildings, game.DEFS, game.population, game.bonheur, game.level, game.utility_services, true)
	var expected_industrial_tax: int = game.fiscal_system.tax_for("industrial", expected_industrial["revenue"])
	run_cycle(industrial_cell)
	municipal_before = game.argent
	var industrial_before := int(game.fiscal_system.collected["industrial"])
	game._collect_building(industrial_cell)
	check_value(game.argent == municipal_before + expected_industrial_tax, "taxe industrielle transférée")
	check_value(int(game.fiscal_system.collected["industrial"]) == industrial_before + expected_industrial_tax, "historique fiscal industriel")

	game.fiscal_system.set_rate("commercial", 15)
	run_cycle(municipal_shop_cell)
	var pending_tax_before := int(game.buildings[municipal_shop_cell]["pending_fiscal_tax"])
	var pending_revenue_before := int(game.buildings[municipal_shop_cell]["pending"])
	game.fiscal_system.set_rate("commercial", 40)
	check_value(int(game.buildings[municipal_shop_cell]["pending_fiscal_tax"]) == pending_tax_before, "aucun recalcul rétroactif après changement de taux")
	game.fiscal_system.set_rate("commercial", 15)
	game.utility_services.invoices = [{"id": "fiscal_paid", "status": "paid", "total": 123.45, "payment_amount": 124}]
	game.utility_services.payment_history = [{"invoice_id": "fiscal_paid", "amount": 124, "custom": "conserver"}]
	var invoices_before := JSON.stringify(game.utility_services.invoices)
	var history_before := JSON.stringify(game.utility_services.payment_history)
	var rates_before: Dictionary = game.fiscal_system.to_dict()
	game.save_game()
	game.fiscal_system.set_rate("commercial", 40)
	game.fiscal_system.collected["commercial"] = 0
	game.buildings[municipal_shop_cell]["pending_fiscal_tax"] = 0
	game.load_game()
	await process_frame
	check_value(is_equal_approx(game.fiscal_system.rate("commercial"), 15.0), "taux restaurés exactement")
	check_value(int(game.buildings[municipal_shop_cell]["pending_fiscal_tax"]) == pending_tax_before, "impôt en attente restauré sans recalcul")
	check_value(int(game.buildings[municipal_shop_cell]["pending"]) == pending_revenue_before, "revenu en attente restauré")
	check_value(JSON.stringify(game.fiscal_system.to_dict()) == JSON.stringify(rates_before), "état fiscal complet restauré")
	check_value(JSON.stringify(game.utility_services.invoices) == invoices_before and JSON.stringify(game.utility_services.payment_history) == history_before, "factures et historiques conservés")
	var fiscal_snapshot := JSON.stringify(game.fiscal_system.to_dict())
	game.load_game()
	await process_frame
	check_value(JSON.stringify(game.fiscal_system.to_dict()) == fiscal_snapshot, "chargements fiscaux idempotents")

	game.save_game()
	var file := FileAccess.open(game.SAVE_PATH, FileAccess.READ)
	var parsed: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	parsed.erase("fiscal")
	for entry in parsed["buildings"]:
		entry.erase("pending_fiscal_tax")
		entry.erase("pending_fiscal_category")
	file = FileAccess.open(game.SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(parsed))
	file.close()
	game.fiscal_system.set_rate("commercial", 40)
	game.load_game()
	await process_frame
	check_value(is_equal_approx(game.fiscal_system.rate("residential"), 100.0) and is_zero_approx(game.fiscal_system.rate("commercial")) and is_zero_approx(game.fiscal_system.rate("industrial")), "ancienne sauvegarde avec taux par défaut")
	check_value(int(game.fiscal_system.collected["commercial"]) == 0, "aucune recette fiscale inventée pour une ancienne sauvegarde")
	check_value(int(game.buildings[municipal_shop_cell]["pending_fiscal_tax"]) == 0, "aucun impôt rétroactif sur ancienne recette")
	var legacy_pending := int(game.buildings[municipal_shop_cell]["pending"])
	var legacy_money: int = game.argent
	var legacy_collected := int(game.fiscal_system.collected["commercial"])
	game._collect_building(municipal_shop_cell)
	check_value(game.argent == legacy_money + legacy_pending and int(game.fiscal_system.collected["commercial"]) == legacy_collected, "collecte legacy sans nouvelle taxe")
	check_value(JSON.stringify(game.utility_services.invoices) == invoices_before and JSON.stringify(game.utility_services.payment_history) == history_before, "historiques legacy intacts")

	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("FISCAL_PHASE3_TESTS_OK")
		quit(0)
	else:
		printerr("FISCAL_PHASE3_TESTS_FAILED: %d" % failures.size())
		quit(1)
