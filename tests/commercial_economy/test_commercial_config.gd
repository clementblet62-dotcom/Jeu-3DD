extends SceneTree

const Commercial = preload("res://scripts/commercial_config.gd")
const Utilities = preload("res://scripts/utility_services.gd")
const Economy = preload("res://scripts/economy_config.gd")
var failures: Array[String] = []

func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var def := {"name": "Épicerie", "cat": "proximite", "cost": 200000, "time": 100.0, "income": 10000}
	var use := Utilities.building_consumption("epicerie", def, 1, 0.0, false)
	var low: Dictionary = Commercial.evaluate("epicerie", def, 1, 1.0, 1.0, 100.0, 1.0, 0, use, {})
	var medium: Dictionary = Commercial.evaluate("epicerie", def, 1, 100.0, 100.0, 100.0, 1.0, 0, use, {})
	var high: Dictionary = Commercial.evaluate("epicerie", def, 1, 1000.0, 1000.0, 100.0, 1.0, 0, use, {})
	check_value(int(low["revenue"]) < int(medium["revenue"]), "la clientèle dépend de la population")
	check_value(int(medium["revenue"]) < int(high["revenue"]), "la recette augmente avec la population")
	check_value(is_equal_approx(float(medium["goods_cost"]), float(medium["revenue"]) * 0.62), "coût des marchandises propre à l'épicerie")
	var expected_net := float(medium["revenue"]) - float(medium["goods_cost"]) - float(medium["fixed_cycle"]) - float(medium["resource_cycle"])
	check_value(is_equal_approx(float(medium["net_cycle"]), expected_net), "bénéfice net complet")
	var competed: Dictionary = Commercial.evaluate("epicerie", def, 1, 100.0, 100.0, 100.0, 1.0, 4, use, {})
	check_value(int(competed["revenue"]) < int(medium["revenue"]), "la concurrence réduit la clientèle")
	var unhappy: Dictionary = Commercial.evaluate("epicerie", def, 1, 100.0, 100.0, 40.0, 1.0, 0, use, {})
	check_value(int(unhappy["revenue"]) < int(medium["revenue"]), "le bonheur influence la fréquentation")
	var inaccessible: Dictionary = Commercial.evaluate("epicerie", def, 1, 100.0, 100.0, 100.0, 0.0, 0, use, {})
	check_value(int(inaccessible["revenue"]) < int(medium["revenue"]), "l'accessibilité influence la fréquentation")
	var imported: Dictionary = Commercial.evaluate("epicerie", def, 1, 100.0, 100.0, 100.0, 1.0, 0, use, {"electricity": 0.5, "water": 0.25})
	check_value(float(imported["imported_resource_daily"]) > 0.0, "part importée identifiée")
	check_value(is_equal_approx(float(imported["local_resource_daily"]) + float(imported["imported_resource_daily"]), float(imported["resource_daily"])), "coûts locaux et importés sans double compte")
	var restaurant_def := {"name": "Restaurant", "cat": "proximite", "cost": 700000, "time": 270.0, "income": 30000}
	var restaurant_use := Utilities.building_consumption("restaurant", restaurant_def, 1, 0.0, true)
	var restaurant: Dictionary = Commercial.evaluate("restaurant", restaurant_def, 1, 100.0, 100.0, 100.0, 1.0, 0, restaurant_use, {})
	check_value(float(restaurant["goods_ratio"]) < float(medium["goods_ratio"]), "marge différenciée selon le secteur")
	check_value(float(restaurant["fixed_costs"]["personnel"]) > 0.0, "salaires affichés")

	var utilities = Utilities.new()
	utilities.add_imported_stock("electricity", 10.0)
	check_value(is_equal_approx(float(utilities.available["electricity"]), 10.0), "stock total inclut l'import une fois")
	check_value(is_equal_approx(float(utilities.imported_available["electricity"]), 10.0), "stock importé suivi séparément")
	var report: Dictionary = utilities.calculate_report({}, {}, 0, 1)
	report["consumption"]["electricity"] = 10.0
	report["production"]["electricity"] = 0.0
	report["supply"]["electricity"] = 0.0
	report["storage"]["electricity"] = 100.0
	utilities._integrate(1440.0, report)
	check_value(is_equal_approx(float(utilities.daily_imported_consumption["electricity"]), 10.0), "import consommé quand nécessaire")
	check_value(is_zero_approx(float(utilities.available["electricity"])), "stock total consommé")

	var local_utilities = Utilities.new()
	local_utilities.add_imported_stock("electricity", 10.0)
	var local_report: Dictionary = local_utilities.calculate_report({}, {}, 0, 1)
	local_report["consumption"]["electricity"] = 10.0
	local_report["production"]["electricity"] = 10.0
	local_report["supply"]["electricity"] = 0.0
	local_report["storage"]["electricity"] = 100.0
	local_utilities._integrate(1440.0, local_report)
	check_value(is_zero_approx(float(local_utilities.daily_imported_consumption["electricity"])), "production locale utilisée en premier")
	check_value(is_equal_approx(float(local_utilities.imported_available["electricity"]), 10.0), "import conservé si production locale suffisante")

	local_utilities.daily_consumption["electricity"] = 10.0
	local_utilities.daily_imported_consumption["electricity"] = 4.0
	var commercial_building := {"type": "epicerie", "level": 1, "progress": 0.0, "construction_duration": 0.0, "construction_complete": true}
	var dashboard: Dictionary = local_utilities.calculate_report({Vector2i(1, 1): commercial_building}, {"epicerie": def}, 0, 1)
	var bucket: Dictionary = dashboard["costs"]["electricity"]
	var gross_consumption := float(dashboard["consumption"]["electricity"])
	check_value(is_equal_approx(float(bucket["gross_consumption_cost"]), gross_consumption * 0.35), "coût brut affiché séparément")
	check_value(is_equal_approx(float(bucket["consumption_cost"]), gross_consumption * 0.60 * 0.35), "tableau de bord sans refacturation importée")

	local_utilities.record_commercial_goods_cost(120.0)
	var zero := {"electricity": 0.0, "water": 0.0, "gas": 0.0}
	var invoices: Array = local_utilities._generate_billing(dashboard, 2, zero, zero, 120.0)
	check_value(invoices.size() == 1, "facture de marchandises créée")
	if invoices.size() == 1:
		check_value(is_equal_approx(float(invoices[0]["commercial_goods_cost"]), 120.0), "marchandises dans la facture")
		check_value(is_equal_approx(float(invoices[0]["total"]), 500.0 + 120.0 + float(dashboard["other_daily_cost"])), "total facture avec marchandises")
	var restored = Utilities.new()
	restored.from_dict(local_utilities.to_dict())
	check_value(is_equal_approx(float(restored.daily_commercial_goods_cost), 120.0), "coût marchandises sauvegardé")

	if failures.is_empty():
		print("COMMERCIAL_CONFIG_TESTS_OK")
		quit(0)
	else:
		printerr("COMMERCIAL_CONFIG_TESTS_FAILED: %d" % failures.size())
		quit(1)
