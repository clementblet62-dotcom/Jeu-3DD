extends SceneTree

var game
var failures: Array[String] = []

func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.level = 50
	game.argent = 10000
	game.private_argent = 0.0
	var cell := Vector2i(200, 200)
	var def: Dictionary = game.DEFS["epicerie"]
	var node: Node3D = game.make_building("epicerie")
	var center: Vector3 = game._building_center(cell, def, 0)
	node.position = Vector3(center.x, game.island.terrain_height_at(center.x, center.z), center.z)
	game.add_child(node)
	game.buildings[cell] = {
		"type": "epicerie", "node": node, "progress": 0.0, "pending": 500,
		"pending_goods_cost": 50.0, "pending_private_expenses": 0.0,
		"revenue_owner": "municipal", "coin": null, "level": 1, "rotation": 0,
		"construction_start": game._current_game_minute(), "construction_duration": 0.0,
		"construction_complete": true, "construction_notified": true, "bridge": false
	}
	for c in game._building_cells(cell, def, 0):
		game.occupied[c] = true
		game.cell_to_primary[c] = cell
	game.utility_services.invoices = [{"id": "paid", "status": "paid", "total": 123.45, "payment_amount": 124, "paid_day": 4}]
	game.utility_services.payment_history = [{"invoice_id": "paid", "amount": 124, "custom": "conserver"}]
	game.save_game()
	var file := FileAccess.open(game.SAVE_PATH, FileAccess.READ)
	var parsed: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	parsed.erase("commercial_accounts_version")
	parsed.erase("private_argent")
	for entry in parsed["buildings"]:
		entry.erase("revenue_owner")
		entry.erase("pending_private_expenses")
	file = FileAccess.open(game.SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(parsed))
	file.close()
	game.argent = 1
	game.private_argent = 999.0
	game.load_game()
	await process_frame
	check_value(str(game.buildings[cell]["revenue_owner"]) == "municipal", "ancien commerce reste municipal")
	check_value(int(game.buildings[cell]["pending"]) == 500, "revenu en attente historique conservé")
	check_value(is_equal_approx(float(game.buildings[cell]["pending_goods_cost"]), 50.0), "coût historique conservé")
	check_value(is_zero_approx(game.private_argent), "aucun compte privé inventé pour une ancienne sauvegarde")
	check_value(is_equal_approx(float(game.utility_services.invoices[0]["total"]), 123.45), "facture historique non recalculée")
	var money_before: int = game.argent
	var xp_before: int = game.xp
	game._collect_building(cell)
	check_value(game.argent == money_before + 500 and is_zero_approx(game.private_argent), "collecte legacy vers la mairie")
	check_value(game.xp == xp_before, "aucun XP de collecte legacy")
	game._collect_building(cell)
	check_value(game.argent == money_before + 500, "pas de double collecte legacy")
	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("ECONOMY_MIGRATION_PHASE2_TESTS_OK")
		quit(0)
	else:
		printerr("ECONOMY_MIGRATION_PHASE2_TESTS_FAILED: %d" % failures.size())
		quit(1)
