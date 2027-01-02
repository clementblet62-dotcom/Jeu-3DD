extends SceneTree

const Commercial = preload("res://scripts/commercial_config.gd")
var game
var failures: Array[String] = []

func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)

func register_building(kind: String, cell: Vector2i) -> void:
	var def: Dictionary = game.DEFS[kind]
	var node: Node3D = game.make_building(kind)
	var center: Vector3 = game._building_center(cell, def, 0)
	node.position = Vector3(center.x, game.island.terrain_height_at(center.x, center.z), center.z)
	game.add_child(node)
	game.buildings[cell] = {
		"type": kind, "node": node, "progress": 0.0, "pending": 0, "pending_goods_cost": 0.0,
		"pending_private_expenses": 0.0, "revenue_owner": "municipal",
		"coin": null, "level": 1, "rotation": 0, "construction_start": game._current_game_minute(),
		"construction_duration": 0.0, "construction_complete": true, "construction_notified": true, "bridge": false
	}
	for c in game._building_cells(cell, def, 0):
		game.occupied[c] = true
		game.cell_to_primary[c] = cell

func find_shop() -> Vector2i:
	for cell in game.buildings:
		if str(game.buildings[cell]["type"]) == "epicerie":
			return cell
	return Vector2i(-1, -1)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.level = 100
	game.population = 100
	game.bonheur = 100
	game.argent = 100000000
	register_building("petite_maison_classique", Vector2i(200, 200))
	register_building("epicerie", Vector2i(220, 200))
	register_building("route", Vector2i(220, 210))
	var shop_cell := Vector2i(220, 200)
	var expected: Dictionary = Commercial.evaluate_building("epicerie", game.DEFS["epicerie"], game.buildings[shop_cell], shop_cell, game.buildings, game.DEFS, game.population, game.bonheur, game.level, game.utility_services)
	game.buildings[shop_cell]["progress"] = float(game.DEFS["epicerie"]["time"])
	game._produce(0.0)
	check_value(int(game.buildings[shop_cell]["pending"]) == int(expected["revenue"]), "recette dynamique")
	check_value(is_equal_approx(float(game.buildings[shop_cell]["pending_goods_cost"]), float(expected["goods_cost"])), "coût marchandises par bâtiment")
	check_value(is_equal_approx(float(game.utility_services.daily_commercial_goods_cost), float(expected["goods_cost"])), "coût marchandises municipal")
	var dashboard_content := VBoxContainer.new()
	game._mairie_commerces_content(dashboard_content)
	var dashboard_text := ""
	for child in dashboard_content.get_children():
		dashboard_text += str(child.get("text"))
	check_value(dashboard_text.contains("GESTION ÉCONOMIQUE DES COMMERCES"), "tableau de gestion des commerces")
	check_value(dashboard_text.contains("Chiffre d'affaires"), "chiffre d'affaires dans le tableau")
	check_value(dashboard_text.contains("Bénéfice net"), "bénéfice net dans le tableau")
	dashboard_content.free()
	game.save_game()
	game.load_game()
	await process_frame
	shop_cell = find_shop()
	check_value(shop_cell.x >= 0, "commerce rechargé")
	if shop_cell.x < 0:
		game.queue_free()
		quit(1)
		return
	check_value(int(game.buildings[shop_cell]["pending"]) == int(expected["revenue"]), "recette sauvegardée")
	check_value(is_equal_approx(float(game.buildings[shop_cell]["pending_goods_cost"]), float(expected["goods_cost"])), "coût bâtiment sauvegardé")
	check_value(is_equal_approx(float(game.utility_services.daily_commercial_goods_cost), float(expected["goods_cost"])), "coût municipal sauvegardé")
	var report: Dictionary = game.utility_services.calculate_report(game.buildings, game.DEFS, game.population, game.level)
	var invoices: Array = game.utility_services._generate_billing(report, game.utility_services.day + 1, game.utility_services.daily_consumption, game.utility_services.daily_imported_consumption, game.utility_services.daily_commercial_goods_cost)
	check_value(invoices.size() == 1, "facture commerciale créée")
	var invoice: Dictionary = invoices[0] if invoices.size() == 1 else {}
	if not invoice.is_empty():
		check_value(is_equal_approx(float(invoice["commercial_goods_cost"]), float(expected["goods_cost"])), "marchandises facturées une fois")
		var money_before_collection: int = game.argent
		var pending: int = int(game.buildings[shop_cell]["pending"])
		game._collect_building(shop_cell)
		check_value(game.argent == money_before_collection + pending, "collecte du chiffre d'affaires brut")
		check_value(int(game.buildings[shop_cell]["pending"]) == 0, "recette collectée")
		check_value(is_zero_approx(float(game.buildings[shop_cell]["pending_goods_cost"])), "coût bâtiment réinitialisé")
		var money_before_payment: int = game.argent
		game.selected_mail_id = str(invoice["id"])
		game._pay_selected_invoice()
		check_value(game.argent == money_before_payment - int(invoice["payment_amount"]), "paiement unique de la facture")
		check_value(game.utility_services.payment_history.size() > 0, "historique financier")
	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("COMMERCIAL_INTEGRATION_TESTS_OK")
		quit(0)
	else:
		printerr("COMMERCIAL_INTEGRATION_TESTS_FAILED: %d" % failures.size())
		quit(1)
