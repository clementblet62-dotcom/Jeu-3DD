extends SceneTree

const Utilities = preload("res://scripts/utility_services.gd")
var failures: Array[String] = []

func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)

func invoice(id: String, status: String, total: float, amount: int) -> Dictionary:
	return {
		"id": id, "status": status, "total": total, "payment_amount": amount,
		"day": 4, "minute": 960.0, "paid_day": 5 if status == "paid" else 0,
		"paid_minute": 961.0 if status == "paid" else 0.0,
		"sections": {"electricity": {"total": float(amount)}, "water": {"total": 2.0}},
		"consumption": {"electricity": 3.0, "water": 1.0},
		"details": {"electricity": 3.0, "water": 1.0}
	}

func register_shop(game, cell: Vector2i) -> void:
	var def: Dictionary = game.DEFS["epicerie"]
	var node: Node3D = game.make_building("epicerie")
	var center: Vector3 = game._building_center(cell, def, 0)
	node.position = Vector3(center.x, game.island.terrain_height_at(center.x, center.z), center.z)
	game.add_child(node)
	game.buildings[cell] = {
		"type": "epicerie", "node": node, "progress": 0.0, "pending": 777,
		"pending_goods_cost": 12.0, "coin": null, "level": 1, "rotation": 0,
		"auto_rotation": true, "bridge": false, "construction_start": game._current_game_minute(),
		"construction_duration": 0.0, "construction_complete": true, "construction_notified": true
	}
	for c in game._building_cells(cell, def, 0):
		game.occupied[c] = true
		game.cell_to_primary[c] = cell

func financial_snapshot(game) -> String:
	var building: Dictionary = game.buildings[Vector2i(200, 200)]
	return JSON.stringify({
		"argent": game.argent, "total_collected": game.total_collected,
		"utilities": game.utility_services.to_dict(),
		"pending": building["pending"], "goods_cost": building["pending_goods_cost"]
	})

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var utilities = Utilities.new()
	var paid := invoice("paid", "paid", 123.45, 124)
	var unpaid := invoice("unpaid", "unpaid", 77.70, 78)
	var legacy := {"id": "legacy", "total": 55.5, "consumption": {"electricity": 2.0}, "details": {"electricity": 2.0}}
	var paid_without_total := invoice("paid_without_total", "paid", 0.0, 88)
	paid_without_total.erase("total")
	utilities.invoices = [paid, unpaid, legacy, paid_without_total]
	utilities.payment_history = [{"invoice_id": "paid", "amount": 124, "sections": {"custom": {"total": 9.0}}, "custom": "conserver"}]
	var history_before := JSON.stringify(utilities.payment_history)
	utilities.migrate_legacy_money({})
	check_value(is_equal_approx(float(utilities.invoices[0]["total"]), 123.45), "facture payée total inchangé")
	check_value(int(utilities.invoices[0]["payment_amount"]) == 124, "facture payée montant inchangé")
	check_value(str(utilities.invoices[0]["status"]) == "paid" and int(utilities.invoices[0]["paid_day"]) == 5, "statut et date payée conservés")
	check_value(is_equal_approx(float(utilities.invoices[1]["total"]), 77.70) and int(utilities.invoices[1]["payment_amount"]) == 78, "facture impayée inchangée")
	check_value(str(utilities.invoices[1]["status"]) == "unpaid", "statut impayé conservé")
	check_value(int(utilities.invoices[2]["payment_amount"]) == 56 and str(utilities.invoices[2]["status"]) == "unpaid", "champs absent normalisés sans recalcul tarifaire")
	check_value(is_equal_approx(float(utilities.invoices[3]["total"]), 88.0) and str(utilities.invoices[3]["status"]) == "paid", "total déduit du montant historique sans changer le statut")
	check_value(JSON.stringify(utilities.payment_history) == history_before, "historique financier intact")
	var first_serialization := JSON.stringify(utilities.to_dict())
	utilities.migrate_legacy_money({})
	check_value(JSON.stringify(utilities.to_dict()) == first_serialization, "migration utilitaire idempotente")

	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.argent = 50000
	game.total_collected = 987654
	register_shop(game, Vector2i(200, 200))
	game.utility_services.invoices = [paid.duplicate(true), unpaid.duplicate(true)]
	game.utility_services.payment_history = [{"invoice_id": "paid", "amount": 124, "custom": "conserver"}]
	game.save_game()
	var file := FileAccess.open(game.SAVE_PATH, FileAccess.READ)
	var parsed: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	parsed["save_version"] = 1
	file = FileAccess.open(game.SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(parsed))
	file.close()
	game.argent = 1
	game.total_collected = 0
	game.load_game()
	await process_frame
	check_value(game.argent == 50000, "solde historique conservé après migration")
	check_value(game.total_collected == 987654, "recettes historiques conservées")
	check_value(int(game.buildings[Vector2i(200, 200)]["pending"]) == 777, "revenu en attente conservé")
	check_value(is_equal_approx(float(game.buildings[Vector2i(200, 200)]["pending_goods_cost"]), 12.0), "coût en attente conservé")
	check_value(str(game.utility_services.invoices[0]["status"]) == "paid" and int(game.utility_services.invoices[0]["payment_amount"]) == 124, "facture payée conservée dans la sauvegarde")
	check_value(JSON.stringify(game.utility_services.payment_history) == JSON.stringify([{"invoice_id": "paid", "amount": 124, "custom": "conserver"}]), "historique de la sauvegarde intact")
	var main_first := financial_snapshot(game)
	game.load_game()
	await process_frame
	var main_second := financial_snapshot(game)
	check_value(main_second == main_first, "chargements successifs idempotents")
	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("FINANCIAL_MIGRATION_CORRECTION_TESTS_OK")
		quit(0)
	else:
		printerr("FINANCIAL_MIGRATION_CORRECTION_TESTS_FAILED: %d" % failures.size())
		quit(1)
