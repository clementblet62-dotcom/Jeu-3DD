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
	check_value(game.DEFS.has("centre_echanges"), "bâtiment présent")
	check_value(int(game.DEFS["centre_echanges"]["cost"]) == 0, "centre gratuit")
	check_value(int(game.DEFS["centre_echanges"]["unlock"]) == 1, "centre débloqué au début")
	check_value(is_zero_approx(game.DEFS["centre_echanges"]["construction_minutes"]), "construction instantanée")
	check_value(game.CATEGORIES["gouvernement"].has("centre_echanges"), "catégorie gouvernement")
	check_value(game.ExchangeContent.RESOURCES == ["electricity", "water", "gas"], "seules les ressources énergie sont importables")
	game.argent = 10000
	game.exchange_system.set_enabled("electricity", true)
	game._purchase_exchange("electricity", 100.0, "manual")
	check_value(game.argent == 9996, "solde débité via interface avec achat ajusté au stockage")
	check_value(is_equal_approx(float(game.utility_services.imported_available["electricity"]), 10.0), "stock importé crédité")
	check_value(game.utility_services.payment_history.size() == 1, "dépense dans l'historique financier")
	game._show_exchange_panel()
	check_value(game.exchange_panel.visible, "interface centre visible")
	check_value(game.exchange_body.get_child_count() > 0, "contenu interface rempli")
	game.exchange_system.set_enabled("gas", true)
	game._purchase_exchange("gas", 10.0, "manual")
	check_value(is_zero_approx(float(game.utility_services.imported_available["gas"])), "gaz impossible avant déblocage")
	game.save_game()
	game.load_game()
	await process_frame
	check_value(bool(game.exchange_system.contracts["electricity"]["enabled"]), "contrat restauré")
	check_value(is_equal_approx(float(game.utility_services.imported_available["electricity"]), 10.0), "stock restauré")
	check_value(game.exchange_system.history.size() == 1, "historique restauré")
	check_value(game.argent == 9996, "solde restauré")
	game.buildings[Vector2i(200, 200)] = {"type": "centre_echanges"}
	game._open_placed_info(Vector2i(200, 200))
	check_value(game.exchange_panel.visible, "double-clic ouvre le centre")
	game.buildings.clear()
	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("EXCHANGE_INTEGRATION_TESTS_OK")
		quit(0)
	else:
		printerr("EXCHANGE_INTEGRATION_TESTS_FAILED: %d" % failures.size())
		quit(1)
