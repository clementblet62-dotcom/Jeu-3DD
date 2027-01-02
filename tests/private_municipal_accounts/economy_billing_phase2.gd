extends SceneTree

const Utilities = preload("res://scripts/utility_services.gd")
var failures: Array[String] = []

func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)

func building(owner: String) -> Dictionary:
	return {
		"type": "epicerie", "level": 1, "progress": 0.0,
		"construction_duration": 0.0, "construction_complete": true,
		"revenue_owner": owner
	}

func defs() -> Dictionary:
	return {"epicerie": {"name": "Épicerie", "cat": "proximite", "cost": 200000, "time": 100.0, "income": 10000}}

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var private_utils = Utilities.new()
	var private_report: Dictionary = private_utils.calculate_report({Vector2i(1, 1): building("private")}, defs(), 0, 1)
	check_value(float(private_report["consumption"]["electricity"]) > 0.0, "consommation totale présente")
	check_value(is_zero_approx(float(private_report["municipal_consumption"]["electricity"])), "consommation municipale nulle pour commerce privé")
	check_value(float(private_report["private_consumption"]["electricity"]) > 0.0, "consommation privée présente")
	private_utils.day = 1
	private_utils.minute = 480.0
	private_utils.last_billing_day = 0
	var private_events: Array = private_utils.advance_time(240.0, private_report)
	check_value(private_events.is_empty() and private_utils.invoices.is_empty(), "aucune facture municipale pour commerce privé")

	var municipal_utils = Utilities.new()
	var municipal_report: Dictionary = municipal_utils.calculate_report({Vector2i(1, 1): building("municipal")}, defs(), 0, 1)
	check_value(float(municipal_report["municipal_consumption"]["electricity"]) > 0.0, "consommation municipale legacy présente")
	check_value(float(municipal_report["other_daily_cost"]) > 0.0, "charges municipales legacy présentes")
	municipal_utils.day = 1
	municipal_utils.minute = 480.0
	municipal_utils.last_billing_day = 0
	var municipal_events: Array = municipal_utils.advance_time(240.0, municipal_report)
	check_value(municipal_events.size() == 1 and municipal_utils.invoices.size() == 1, "facture legacy conservée")
	if municipal_utils.invoices.size() == 1:
		check_value(float(municipal_utils.invoices[0]["other_daily_cost"]) > 0.0, "charges legacy dans la facture")

	var mixed_utils = Utilities.new()
	var mixed_buildings := {Vector2i(1, 1): building("private"), Vector2i(5, 5): {"type": "petite_maison_classique", "level": 1, "construction_duration": 0.0, "construction_complete": true}}
	var mixed_defs := defs()
	mixed_defs["petite_maison_classique"] = {"name": "Maison", "cat": "habitation", "cost": 300000, "time": 300.0, "income": 3600, "capacity": 10}
	var mixed_report: Dictionary = mixed_utils.calculate_report(mixed_buildings, mixed_defs, 100, 1)
	mixed_utils._integrate(1440.0, mixed_report)
	check_value(float(mixed_utils.daily_consumption["electricity"]) > float(mixed_utils.daily_municipal_consumption["electricity"]), "part privée exclue de la facturation")
	check_value(float(mixed_utils.daily_municipal_consumption["electricity"]) > 0.0, "part municipale conservée")

	if failures.is_empty():
		print("ECONOMY_BILLING_PHASE2_TESTS_OK")
		quit(0)
	else:
		printerr("ECONOMY_BILLING_PHASE2_TESTS_FAILED: %d" % failures.size())
		quit(1)
