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
	game.argent = 10000
	var report: Dictionary = game.utility_services.calculate_report(game.buildings, game.DEFS, game.population, game.level)
	report["other_daily_cost"] = 1.0
	var zero := {"electricity": 0.0, "water": 0.0, "gas": 0.0}
	var created: Array = game.utility_services._generate_billing(report, 1, zero, zero, 0.0)
	check_value(created.size() == 1, "une facture réelle est générée")
	if created.is_empty():
		game.queue_free()
		await process_frame
		quit(1)
		return
	var invoice: Dictionary = created[0]
	var invoice_id := str(invoice["id"])
	var invoice_amount := int(invoice["payment_amount"])
	game.utility_services.payment_history = []
	game.selected_mail_id = invoice_id
	game._pay_selected_invoice()
	check_value(game.argent == 10000 - invoice_amount, "le premier paiement débite une seule fois")
	check_value(str(game.utility_services.invoices[0]["status"]) == "paid", "la facture est marquée payée")
	check_value(game.utility_services.payment_history.size() == 1, "le premier paiement crée une entrée historique")

	var money_after_first: int = game.argent
	var history_after_first := JSON.stringify(game.utility_services.payment_history)
	var paid_day_after_first: int = int(game.utility_services.invoices[0]["paid_day"])
	game._pay_selected_invoice()
	check_value(game.argent == money_after_first, "un deuxième paiement ne débite pas le solde")
	check_value(JSON.stringify(game.utility_services.payment_history) == history_after_first, "un deuxième paiement ne duplique pas l'historique")
	check_value(int(game.utility_services.invoices[0]["paid_day"]) == paid_day_after_first, "un deuxième paiement ne change pas la date de paiement")

	game.save_game()
	game.load_game()
	await process_frame
	var money_after_reload: int = game.argent
	var history_after_reload := JSON.stringify(game.utility_services.payment_history)
	check_value(str(game.utility_services.invoices[0]["status"]) == "paid", "le statut payée survit au rechargement")
	game.selected_mail_id = invoice_id
	game._pay_selected_invoice()
	check_value(game.argent == money_after_reload, "aucun paiement après rechargement d'une facture payée")
	check_value(JSON.stringify(game.utility_services.payment_history) == history_after_reload, "aucun historique dupliqué après rechargement")

	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("INVOICE_PAYMENT_TESTS_OK")
		quit(0)
	else:
		printerr("INVOICE_PAYMENT_TESTS_FAILED: %d" % failures.size())
		quit(1)
