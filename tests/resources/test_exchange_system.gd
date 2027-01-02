extends SceneTree

const ExchangeSystem = preload("res://scripts/exchange_system.gd")
const ExchangeContent = preload("res://scripts/exchange_content.gd")
const Utilities = preload("res://scripts/utility_services.gd")
var failures: Array[String] = []

func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)

func _initialize() -> void:
	var system = ExchangeSystem.new()
	var denied = system.purchase("electricity", 100.0, 10000, 1000.0, 1000.0, 1, 480.0, "manual")
	check_value(not bool(denied["ok"]), "un contrat désactivé ne doit pas vendre")
	system.set_enabled("electricity", true)
	var bought = system.purchase("electricity", 100.0, 10000, 1000.0, 1000.0, 1, 480.0, "manual")
	check_value(bool(bought["ok"]), "achat manuel autorisé")
	check_value(is_equal_approx(float(bought["quantity"]), 100.0), "quantité achetée exacte")
	check_value(int(bought["cost"]) == 35, "prix repris du tarif électricité")
	check_value(int(bought["argent"]) == 9965, "solde débité")
	var limited = system.purchase("electricity", 500.0, 10, 1000.0, 1000.0, 1, 481.0, "manual")
	check_value(bool(limited["ok"]) and float(limited["quantity"]) < 500.0, "achat partiel limité par le budget")
	var no_budget = system.purchase("electricity", 500.0, 0, 1000.0, 1000.0, 1, 481.0, "manual")
	check_value(not bool(no_budget["ok"]), "achat impossible sans budget")
	system.set_enabled("water", true)
	var stock_limited = system.purchase("water", 100.0, 10000, 20.0, 1000.0, 1, 482.0, "manual")
	check_value(bool(stock_limited["ok"]) and is_equal_approx(float(stock_limited["quantity"]), 20.0), "achat limité par le stockage")
	var report := {
		"consumption": {"electricity": 100.0}, "production": {"electricity": 40.0}, "supply": {"electricity": 0.0}
	}
	system.set_automatic("electricity", true)
	check_value(is_equal_approx(system.auto_quantity("electricity", report, 0.0, 1000.0), 60.0), "automatique cible le déficit")
	check_value(is_equal_approx(system.auto_quantity("electricity", report, 50.0, 1000.0), 10.0), "automatique évite le surplus")
	report["production"]["electricity"] = 100.0
	check_value(is_equal_approx(system.auto_quantity("electricity", report, 0.0, 1000.0), 0.0), "aucun achat si l'offre locale suffit")
	check_value(not system.advance_automatic(30.0), "pas d'achat automatique avant l'intervalle")
	check_value(system.advance_automatic(30.0), "achat automatique après l'intervalle")
	var restored = ExchangeSystem.new()
	restored.from_dict(system.to_dict())
	check_value(bool(restored.contracts["electricity"]["automatic"]), "contrats restaurés")
	check_value(restored.history.size() == system.history.size(), "historique restauré")

	var utilities = Utilities.new()
	var utility_report: Dictionary = utilities.calculate_report({}, {}, 0, 1)
	utility_report["consumption"]["electricity"] = 10.0
	utility_report["production"]["electricity"] = 0.0
	utility_report["supply"]["electricity"] = 0.0
	utility_report["storage"]["electricity"] = 100.0
	utility_report["other_daily_cost"] = 1.0
	utility_report["costs"] = Utilities.empty_costs()
	utilities.add_imported_stock("electricity", 0.2)
	utilities._integrate(60.0, utility_report)
	check_value(float(utilities.daily_imported_consumption["electricity"]) > 0.0, "stock importé consommé")
	var invoices = utilities._generate_billing(utility_report, 1, utilities.daily_consumption, utilities.daily_imported_consumption)
	check_value(invoices.size() == 1, "facture locale créée")
	if invoices.size() == 1:
		var section: Dictionary = invoices[0]["sections"]["electricity"]
		var expected := maxf(0.0, float(utilities.daily_consumption["electricity"]) - float(utilities.daily_imported_consumption["electricity"])) * 0.35
		check_value(is_equal_approx(float(section["consumption_cost"]), expected), "consommation importée non refacturée")
	var saved_utilities = Utilities.new()
	saved_utilities.from_dict(utilities.to_dict())
	check_value(is_equal_approx(float(saved_utilities.imported_available["electricity"]), float(utilities.imported_available["electricity"])), "stock importé sauvegardé")

	if failures.is_empty():
		print("EXCHANGE_SYSTEM_TESTS_OK")
		quit(0)
	else:
		printerr("EXCHANGE_SYSTEM_TESTS_FAILED: %d" % failures.size())
		quit(1)
