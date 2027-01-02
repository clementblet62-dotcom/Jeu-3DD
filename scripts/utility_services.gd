extends RefCounted

const Economy = preload("res://scripts/economy_config.gd")
const Construction = preload("res://scripts/construction_config.gd")
const RESOURCE_KEYS := ["electricity", "water", "gas"]
const RESOURCE_NAMES := {"electricity": "Électricité", "water": "Eau", "gas": "Gaz"}
const RESOURCE_UNITS := {"electricity": "kWh", "water": "m³", "gas": "m³"}
const RESOURCE_SENDERS := {"electricity": "Fournisseur d'électricité", "water": "Service des eaux", "gas": "Fournisseur de gaz"}
const TARIFFS := Economy.TARIFFS
const FIXED_INVOICE_FEE := Economy.FIXED_INVOICE_FEE
const UTILITY_GROUPS := {"electricity": "Électricité", "water": "Eau", "gas": "Gaz"}
const UTILITY_DEFS := {
	"eolienne": {"name": "Éolienne", "group": "electricity", "size_x": 2, "size_z": 2, "cost": 80, "xp": 10, "unlock": 1, "production": 40.0, "supply": 0.0, "storage": 20.0, "distribution": 0.0, "maintenance": 1.0, "efficiency": 0.80, "animated": true},
	"centrale_electrique": {"name": "Centrale électrique", "group": "electricity", "size_x": 5, "size_z": 5, "cost": 350, "xp": 30, "unlock": 5, "production": 180.0, "supply": 0.0, "storage": 80.0, "distribution": 0.0, "maintenance": 8.0, "efficiency": 0.95, "animated": false},
	"champ_solaire": {"name": "Champ de panneaux solaires", "group": "electricity", "size_x": 7, "size_z": 7, "cost": 500, "xp": 40, "unlock": 10, "production": 140.0, "supply": 0.0, "storage": 60.0, "distribution": 0.0, "maintenance": 4.0, "efficiency": 0.75, "animated": false},
	"usine_nucleaire": {"name": "Usine nucléaire", "group": "electricity", "size_x": 10, "size_z": 12, "cost": 1200, "xp": 70, "unlock": 20, "production": 650.0, "supply": 0.0, "storage": 250.0, "distribution": 0.0, "maintenance": 20.0, "efficiency": 0.98, "animated": false},
	"chateau_eau": {"name": "Château d'eau", "group": "water", "size_x": 2, "size_z": 2, "cost": 70, "xp": 8, "unlock": 1, "production": 0.0, "supply": 20.0, "storage": 80.0, "distribution": 60.0, "maintenance": 1.0, "efficiency": 0.90, "animated": false, "use": {"electricity": 0.5}},
	"reservoir_eau": {"name": "Réservoir d'eau", "group": "water", "size_x": 4, "size_z": 6, "cost": 300, "xp": 25, "unlock": 5, "production": 0.0, "supply": 100.0, "storage": 300.0, "distribution": 220.0, "maintenance": 6.0, "efficiency": 0.95, "animated": false, "use": {"electricity": 2.0}},
	"station_compression_gaz": {"name": "Station de compression", "group": "gas", "size_x": 4, "size_z": 4, "cost": 400, "xp": 35, "unlock": 12, "production": 0.0, "supply": 50.0, "storage": 100.0, "distribution": 80.0, "maintenance": 7.0, "efficiency": 0.90, "animated": false, "use": {"electricity": 2.0}},
	"terminal_gazier": {"name": "Terminal gazier", "group": "gas", "size_x": 6, "size_z": 8, "cost": 900, "xp": 60, "unlock": 20, "production": 0.0, "supply": 150.0, "storage": 350.0, "distribution": 250.0, "maintenance": 15.0, "efficiency": 0.95, "animated": false, "use": {"electricity": 4.0}}
}
const GAS_LEVEL := 12
const GAME_MINUTES_PER_SECOND := 2.0
const START_MINUTE := 8.0 * 60.0
const BILLING_MINUTE := 16.0 * 60.0
const DAY_MINUTES := 1440.0
const XP_BASE := 20.0
const XP_LINEAR := 2.0
const XP_CURVE := 1.06
const XP_CURVE_STRENGTH := 12.0
const BASE_PRODUCTION := {"electricity": 10.0, "water": 0.0, "gas": 0.0}
const BASE_SUPPLY := {"electricity": 0.0, "water": 12.0, "gas": 0.0}
const BASE_STORAGE := {"electricity": 10.0, "water": 10.0, "gas": 5.0}
const SERVICE_CATEGORIES := ["electricity", "water", "gas", "pompiers", "police", "sante", "education"]
const SERVICE_NAMES := {"electricity": "Électricité", "water": "Eau", "gas": "Gaz", "pompiers": "Pompiers", "police": "Police", "sante": "Santé", "education": "Éducation"}
const SERVICE_UNITS := {"electricity": "kWh", "water": "m³", "gas": "m³", "pompiers": "unités", "police": "unités", "sante": "unités", "education": "unités"}
const SERVICE_UNLOCK_LEVELS := {"electricity": 1, "water": 1, "gas": GAS_LEVEL, "pompiers": 3, "police": 4, "sante": 5, "education": 3}
const SERVICE_WEIGHTS := {"electricity": 0.25, "water": 0.25, "gas": 0.10, "pompiers": 0.10, "police": 0.10, "sante": 0.10, "education": 0.10}
const LEGACY_CATEGORIES := {"pompiers": "pompiers", "commissariat": "police", "hopital": "sante", "ecole": "education", "college": "education", "universite": "education", "eau": "water", "electricite": "electricity", "assainissement": "water"}
const PUBLIC_COST_DEFS := {
	"eolienne": {"operating": 2.0, "personnel": 0.0, "equipment": 0.0},
	"centrale_electrique": {"operating": 8.0, "personnel": 2.0, "equipment": 1.0},
	"champ_solaire": {"operating": 4.0, "personnel": 1.0, "equipment": 1.0},
	"usine_nucleaire": {"operating": 25.0, "personnel": 8.0, "equipment": 4.0},
	"chateau_eau": {"operating": 2.0, "personnel": 0.0, "equipment": 0.0},
	"reservoir_eau": {"operating": 8.0, "personnel": 2.0, "equipment": 1.0},
	"station_compression_gaz": {"operating": 8.0, "personnel": 2.0, "equipment": 1.0},
	"terminal_gazier": {"operating": 20.0, "personnel": 5.0, "equipment": 3.0},
	"caserne_pompiers": {"operating": 8.0, "maintenance": 4.0, "personnel": 6.0, "equipment": 2.0},
	"centre_secours_principal": {"operating": 18.0, "maintenance": 8.0, "personnel": 12.0, "equipment": 6.0},
	"commissariat_police": {"operating": 7.0, "maintenance": 3.0, "personnel": 5.0, "equipment": 2.0},
	"hotel_de_police": {"operating": 16.0, "maintenance": 7.0, "personnel": 10.0, "equipment": 5.0},
	"clinique": {"operating": 8.0, "maintenance": 3.0, "personnel": 6.0, "equipment": 1.0},
	"hopital_central": {"operating": 20.0, "maintenance": 8.0, "personnel": 14.0, "equipment": 4.0},
	"ecole_primaire": {"operating": 5.0, "maintenance": 2.0, "personnel": 4.0, "equipment": 1.0},
	"college_public": {"operating": 12.0, "maintenance": 4.0, "personnel": 8.0, "equipment": 2.0},
	"lycee_moderne": {"operating": 18.0, "maintenance": 6.0, "personnel": 12.0, "equipment": 3.0},
	"pompiers": {"operating": 6.0, "maintenance": 3.0, "personnel": 4.0, "equipment": 1.0},
	"commissariat": {"operating": 6.0, "maintenance": 3.0, "personnel": 4.0, "equipment": 1.0},
	"hopital": {"operating": 12.0, "maintenance": 5.0, "personnel": 8.0, "equipment": 2.0},
	"ecole": {"operating": 4.0, "maintenance": 2.0, "personnel": 3.0, "equipment": 1.0},
	"college": {"operating": 9.0, "maintenance": 3.0, "personnel": 6.0, "equipment": 2.0},
	"universite": {"operating": 15.0, "maintenance": 5.0, "personnel": 10.0, "equipment": 3.0},
	"eau": {"operating": 4.0, "maintenance": 2.0, "personnel": 1.0, "equipment": 1.0},
	"electricite": {"operating": 5.0, "maintenance": 2.0, "personnel": 1.0, "equipment": 1.0},
	"assainissement": {"operating": 3.0, "maintenance": 2.0, "personnel": 1.0, "equipment": 1.0}
}
const PUBLIC_COVERAGE_DEFS := {
	"pompiers": {"coverage": 1.0, "unlock": 9}, "caserne_pompiers": {"coverage": 1.0, "unlock": 3}, "centre_secours_principal": {"coverage": 2.5, "unlock": 8},
	"commissariat": {"coverage": 1.0, "unlock": 6}, "commissariat_police": {"coverage": 1.0, "unlock": 4}, "hotel_de_police": {"coverage": 2.5, "unlock": 9},
	"hopital": {"coverage": 1.5, "unlock": 10}, "clinique": {"coverage": 1.0, "unlock": 5}, "hopital_central": {"coverage": 2.5, "unlock": 10},
	"ecole": {"coverage": 1.0, "unlock": 5}, "ecole_primaire": {"coverage": 1.0, "unlock": 3}, "college": {"coverage": 1.5, "unlock": 8}, "college_public": {"coverage": 2.0, "unlock": 7}, "universite": {"coverage": 2.5, "unlock": 12}, "lycee_moderne": {"coverage": 3.0, "unlock": 10}
}
const CATEGORY_FALLBACK_COSTS := {
	"pompiers": {"operating": 5.0, "maintenance": 2.0, "personnel": 3.0, "equipment": 1.0},
	"police": {"operating": 5.0, "maintenance": 2.0, "personnel": 3.0, "equipment": 1.0},
	"sante": {"operating": 6.0, "maintenance": 2.0, "personnel": 4.0, "equipment": 1.0},
	"education": {"operating": 4.0, "maintenance": 2.0, "personnel": 3.0, "equipment": 1.0}
}

var day := 1
var minute := START_MINUTE
var last_billing_day := 0
var available := {}
var daily_consumption := {}
var last_daily_consumption := {}
var shortage := {}
var shortage_time := {}
var messages: Array = []
var invoices: Array = []
var payment_history: Array = []
var transport_daily_cost := 0.0
var transport_electricity_use := 0.0
var imported_available := {}
var daily_imported_consumption := {}
var last_daily_imported_consumption := {}
var daily_commercial_goods_cost := 0.0
var last_daily_commercial_goods_cost := 0.0
var daily_municipal_consumption := {}
var daily_municipal_imported_consumption := {}
var last_daily_municipal_consumption := {}
var last_daily_municipal_imported_consumption := {}


func _init() -> void:
	reset()


func reset() -> void:
	day = 1
	minute = START_MINUTE
	last_billing_day = 0
	available = _zero_map()
	daily_consumption = _zero_map()
	last_daily_consumption = _zero_map()
	shortage = _zero_map()
	shortage_time = _zero_map()
	messages.clear()
	invoices.clear()
	payment_history.clear()
	transport_daily_cost = 0.0
	transport_electricity_use = 0.0
	imported_available = _zero_map()
	daily_imported_consumption = _zero_map()
	last_daily_imported_consumption = _zero_map()
	daily_commercial_goods_cost = 0.0
	last_daily_commercial_goods_cost = 0.0
	daily_municipal_consumption = _zero_map()
	daily_municipal_imported_consumption = _zero_map()
	last_daily_municipal_consumption = _zero_map()
	last_daily_municipal_imported_consumption = _zero_map()


func record_commercial_goods_cost(amount: float) -> void:
	daily_commercial_goods_cost += maxf(0.0, amount)


func _zero_map() -> Dictionary:
	return {"electricity": 0.0, "water": 0.0, "gas": 0.0}


static func _ensure_supply_ledger(b: Dictionary) -> void:
	if not b.get("resource_supplied", null) is Dictionary:
		b["resource_supplied"] = {}
	if not b.get("resource_imported_supplied", null) is Dictionary:
		b["resource_imported_supplied"] = {}


static func _record_supply(b: Dictionary, resource: String, delivered: float, imported: float) -> void:
	_ensure_supply_ledger(b)
	b["resource_supply_recorded"] = true
	var supplied := maxf(0.0, float(b["resource_supplied"].get(resource, 0.0)) + delivered)
	var imported_supplied := clampf(float(b["resource_imported_supplied"].get(resource, 0.0)) + imported, 0.0, supplied)
	b["resource_supplied"][resource] = supplied
	b["resource_imported_supplied"][resource] = imported_supplied


func add_imported_stock(resource: String, quantity: float) -> void:
	if not RESOURCE_KEYS.has(resource) or quantity <= 0.0:
		return
	imported_available[resource] = maxf(0.0, float(imported_available.get(resource, 0.0)) + quantity)
	available[resource] = maxf(0.0, float(available.get(resource, 0.0)) + quantity)


func record_exchange_purchase(entry: Dictionary) -> void:
	var resource := str(entry.get("resource", ""))
	var purchase_day := int(entry.get("day", day))
	var purchase_minute := float(entry.get("minute", minute))
	var amount := int(entry.get("total", 0))
	payment_history.append({
		"invoice_id": str(entry.get("id", "exchange")),
		"service": "Centre des échanges interurbains", "amount": amount,
		"invoice_day": purchase_day, "invoice_minute": purchase_minute,
		"payment_day": purchase_day, "payment_minute": purchase_minute,
		"period": "Achat interurbain - Jour %d" % purchase_day,
		"sections": {resource: {"total": float(amount)}},
		"consumption": {resource: float(entry.get("quantity", 0.0))}
	})


static func category_for_building(kind: String, def: Dictionary) -> String:
	if def.get("utility", false):
		return str(def.get("group", ""))
	if def.get("public_service", false):
		return str(def.get("public_group", ""))
	return str(LEGACY_CATEGORIES.get(kind, ""))


static func cost_for_building(kind: String, def: Dictionary) -> Dictionary:
	var defaults: Dictionary = PUBLIC_COST_DEFS.get(kind, {})
	var category := category_for_building(kind, def)
	if def.get("cat", "") == "commodites" and not def.has("maintenance"):
		return {"operating": 0.0, "maintenance": 0.0, "personnel": 0.0, "equipment": 0.0, "total": 0.0}
	if (def.get("collective_residence", false) or def.get("urban_maintenance", false) or category in ["proximite", "commercial", "entreprise", "usine"] or str(def.get("cat", "")) in ["proximite", "commercial", "entreprise", "usine"]) and int(def.get("cost", 0)) > 0:
		defaults = Economy.cost_breakdown(kind, int(def["cost"]))
	var fallback: Dictionary = CATEGORY_FALLBACK_COSTS.get(category, {})
	var operating := float(def.get("operating", defaults.get("operating", fallback.get("operating", 0.0))))
	var maintenance := float(def.get("maintenance", defaults.get("maintenance", fallback.get("maintenance", 0.0))))
	var personnel := float(def.get("personnel", defaults.get("personnel", fallback.get("personnel", 0.0))))
	var equipment := float(def.get("equipment", defaults.get("equipment", fallback.get("equipment", 0.0))))
	if category in ["electricity", "water", "gas"] and maintenance <= 0.0:
		maintenance = 1.0
	return {
		"operating": operating,
		"maintenance": maintenance,
		"personnel": personnel,
		"equipment": equipment,
		"total": operating + maintenance + personnel + equipment
	}


static func coverage_for_kind(kind: String) -> float:
	return float(PUBLIC_COVERAGE_DEFS.get(kind, {}).get("coverage", 0.0))


static func service_unlocked(category: String, level_value: int) -> bool:
	return level_value >= int(SERVICE_UNLOCK_LEVELS.get(category, 1))


static func empty_costs() -> Dictionary:
	var result := {}
	for category in SERVICE_CATEGORIES:
		result[category] = {"count": 0, "operating": 0.0, "maintenance": 0.0, "personnel": 0.0, "equipment": 0.0, "consumption_cost": 0.0, "total": 0.0}
	return result


static func building_consumption(kind: String, def: Dictionary, building_level: int, residents: float, gas_needed: bool) -> Dictionary:
	var use := {}
	if def.get("utility", false):
		use = def.get("use", {}).duplicate(true)
	elif def["cat"] == "habitation":
		_add_housing_consumption(use, building_level, residents, gas_needed)
	elif def["cat"] == "proximite" or def["cat"] == "commercial" or def["cat"] == "entreprise" or def["cat"] == "usine":
		_add_commercial_consumption(use, building_level, def["cat"] == "usine" or def["cat"] == "entreprise", gas_needed, def)
	elif def["cat"] == "services_publics":
		use["electricity"] = 1.0 + 0.20 * building_level
		use["water"] = 0.50 + 0.10 * building_level
		if gas_needed:
			use["gas"] = 0.20 + 0.05 * building_level
	var filtered := {}
	for resource in use:
		if float(use[resource]) > 0.0:
			filtered[resource] = float(use[resource])
	return filtered


static func housing_residents_for_cell(buildings: Dictionary, defs: Dictionary, target_cell: Vector2i, population_value: int) -> float:
	var total_capacity := 0
	var target_capacity := 0
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		var kind: String = b["type"]
		if not defs.has(kind) or defs[kind]["cat"] != "habitation":
			continue
		var capacity := int(defs[kind].get("capacity", 10 + (clampi(int(b.get("level", 1)), 1, 10) - 1) * 2)) if defs[kind].get("collective_residence", false) else 10 + (clampi(int(b.get("level", 1)), 1, 10) - 1) * 2
		total_capacity += capacity
		if cell == target_cell:
			target_capacity = capacity
	if total_capacity <= 0 or target_capacity <= 0:
		return 0.0
	return float(population_value) * float(target_capacity) / float(total_capacity)


static func xp_needed_for_level(level_value: int) -> int:
	var current := maxi(1, level_value)
	var curve := XP_CURVE_STRENGTH * (pow(XP_CURVE, float(current - 1)) - 1.0)
	return maxi(1, int(round(XP_BASE + XP_LINEAR * float(current - 1) + curve)))


static func format_game_time(minute_value: float) -> String:
	var total := int(floor(minute_value)) % int(DAY_MINUTES)
	return "%02d:%02d" % [total / 60, total % 60]


func gas_active(level_value: int) -> bool:
	return level_value >= GAS_LEVEL


func calculate_report(buildings: Dictionary, defs: Dictionary, population_value: int, level_value: int) -> Dictionary:
	var report := {
		"production": _zero_map(),
		"supply": _zero_map(),
		"storage": _zero_map(),
		"distribution": _zero_map(),
		"consumption": _zero_map(),
		"municipal_consumption": _zero_map(),
		"private_consumption": _zero_map(),
		"resource_consumers": [],
		"maintenance": _zero_map(),
		"costs": empty_costs(),
		"infrastructures": [],
		"coverage": {},
		"happiness": 100.0,
		"total_daily_cost": 0.0,
		"other_daily_cost": transport_daily_cost,
		"gas_active": gas_active(level_value),
		"population": population_value,
		"available": available.duplicate(true),
		"imported_available": imported_available.duplicate(true),
		"daily_imported_consumption": daily_imported_consumption.duplicate(true),
		"imported_consumption_rate": _zero_map(),
		"pending_commercial_goods_cost": daily_commercial_goods_cost
	}
	for resource in RESOURCE_KEYS:
		report["production"][resource] = float(BASE_PRODUCTION[resource])
		report["supply"][resource] = float(BASE_SUPPLY[resource])
		report["storage"][resource] = float(BASE_STORAGE[resource])
	var housing: Array = []
	var total_housing_capacity := 0
	var current_absolute := Construction.absolute_minute(day, minute)
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		if not Construction.is_operational(b, current_absolute):
			continue
		var kind: String = b["type"]
		if not defs.has(kind):
			continue
		var def: Dictionary = defs[kind]
		var building_level := clampi(int(b.get("level", 1)), 1, 10)
		var category := category_for_building(kind, def)
		var commercial_category: bool = def["cat"] in ["proximite", "commercial", "entreprise", "usine"]
		var private_commercial: bool = commercial_category and str(b.get("revenue_owner", "private")) != "municipal"
		var cost := cost_for_building(kind, def)
		if def.get("urban_maintenance", false) or def.get("collective_residence", false) or (commercial_category and not private_commercial):
			report["other_daily_cost"] += float(cost["total"])
		if not category.is_empty():
			var bucket: Dictionary = report["costs"][category]
			bucket["count"] += 1
			for field in ["operating", "maintenance", "personnel", "equipment"]:
				bucket[field] += float(cost[field])
			report["infrastructures"].append({
				"kind": kind,
				"name": def["name"],
				"resource": def.get("group", category),
				"category": category,
				"production": float(def.get("production", 0.0)),
				"supply": float(def.get("supply", 0.0)),
				"storage": float(def.get("storage", 0.0)),
				"maintenance": float(cost["maintenance"]),
				"operating": float(cost["operating"]),
				"personnel": float(cost["personnel"]),
				"equipment": float(cost["equipment"]),
				"cost_total": float(cost["total"]),
				"coverage": coverage_for_kind(kind),
				"efficiency": float(def.get("efficiency", 1.0)),
				"level": building_level
			})
		if kind == "electricite":
			report["production"]["electricity"] += 60.0
			report["maintenance"]["electricity"] += 2.0
		if kind == "eau":
			report["supply"]["water"] += 50.0
			report["storage"]["water"] += 50.0
			report["distribution"]["water"] += 50.0
			report["maintenance"]["water"] += 2.0
		if def.get("utility", false):
			var group: String = def["group"]
			report["production"][group] += float(def.get("production", 0.0))
			report["supply"][group] += float(def.get("supply", 0.0))
			report["storage"][group] += float(def.get("storage", 0.0))
			report["distribution"][group] += float(def.get("distribution", 0.0))
			report["maintenance"][group] += float(def.get("maintenance", 0.0))
		elif def["cat"] == "habitation":
			var capacity := int(def.get("capacity", 10 + (building_level - 1) * 2)) if def.get("collective_residence", false) else 10 + (building_level - 1) * 2
			housing.append({"cell": cell, "level": building_level, "capacity": capacity})
			total_housing_capacity += capacity
		if def.get("utility", false) or def["cat"] == "proximite" or def["cat"] == "commercial" or def["cat"] == "entreprise" or def["cat"] == "usine" or def["cat"] == "services_publics":
			var use := building_consumption(kind, def, building_level, 1.0, report["gas_active"])
			_ensure_supply_ledger(b)
			report["resource_consumers"].append({"building": b, "demand": use.duplicate(true)})
			for resource in use:
				report["consumption"][resource] += float(use[resource])
				if private_commercial:
					report["private_consumption"][resource] += float(use[resource])
				else:
					report["municipal_consumption"][resource] += float(use[resource])
	if not housing.is_empty():
		for item in housing:
			var residents := float(population_value) * float(item["capacity"]) / float(total_housing_capacity)
			var kind: String = buildings[item["cell"]]["type"]
			var use := building_consumption(kind, defs[kind], float(item["level"]), residents, report["gas_active"])
			var housing_building: Dictionary = buildings[item["cell"]]
			_ensure_supply_ledger(housing_building)
			report["resource_consumers"].append({"building": housing_building, "demand": use.duplicate(true)})
			for resource in use:
				report["consumption"][resource] += float(use[resource])
				report["municipal_consumption"][resource] += float(use[resource])
	elif population_value > 0:
		_add_housing_consumption(report["consumption"], 1, float(population_value), report["gas_active"])
		_add_housing_consumption(report["municipal_consumption"], 1, float(population_value), report["gas_active"])
	report["consumption"]["electricity"] += transport_electricity_use
	report["municipal_consumption"]["electricity"] += transport_electricity_use
	for resource in RESOURCE_KEYS:
		if resource != "electricity" and float(report["distribution"][resource]) <= 0.0:
			report["distribution"][resource] = float(report["production"][resource]) + float(report["supply"][resource])
	for resource in RESOURCE_KEYS:
		var consumed := float(daily_consumption.get(resource, 0.0))
		var imported := float(daily_imported_consumption.get(resource, 0.0))
		var imported_ratio := clampf(imported / consumed, 0.0, 1.0) if consumed > 0.01 else 0.0
		report["imported_consumption_rate"][resource] = float(report["consumption"][resource]) * imported_ratio
	for category in SERVICE_CATEGORIES:
		var bucket: Dictionary = report["costs"][category]
		if category in RESOURCE_KEYS:
			var gross_consumption := float(report["consumption"][category])
			var imported_consumption := float(report["imported_consumption_rate"][category])
			var billable_consumption := maxf(0.0, gross_consumption - imported_consumption)
			bucket["gross_consumption_cost"] = gross_consumption * float(TARIFFS[category])
			bucket["imported_consumption_cost"] = imported_consumption * float(TARIFFS[category])
			bucket["billable_consumption"] = billable_consumption
			bucket["consumption_cost"] = billable_consumption * float(TARIFFS[category])
		bucket["total"] = float(bucket["operating"]) + float(bucket["maintenance"]) + float(bucket["personnel"]) + float(bucket["equipment"]) + float(bucket["consumption_cost"])
		report["total_daily_cost"] += float(bucket["total"])
	report["total_daily_cost"] += float(report["other_daily_cost"])
	report["coverage"] = calculate_coverage(report, level_value)
	report["happiness"] = calculate_happiness(report)
	return report


static func _add_housing_consumption(consumption: Dictionary, building_level: int, residents: float, gas_needed: bool) -> void:
	for resource in RESOURCE_KEYS:
		if not consumption.has(resource):
			consumption[resource] = 0.0
	var factor := 1.0 + 0.08 * float(building_level - 1)
	consumption["electricity"] += residents * 0.35 * factor
	consumption["water"] += residents * 0.25 * factor
	if gas_needed:
		consumption["gas"] += residents * 0.12 * factor


static func _add_commercial_consumption(consumption: Dictionary, building_level: int, industrial: bool, gas_needed: bool, def: Dictionary = {}) -> void:
	for resource in RESOURCE_KEYS:
		if not consumption.has(resource):
			consumption[resource] = 0.0
	var multiplier := (2.0 if industrial else 1.0) * float(def.get("resource_multiplier", 1.0))
	consumption["electricity"] += (2.0 + float(building_level)) * multiplier
	consumption["water"] += (1.0 + 0.50 * float(building_level)) * multiplier
	if gas_needed:
		consumption["gas"] += (0.50 + 0.25 * float(building_level)) * multiplier * float(def.get("gas_multiplier", 1.0))


func effective_supply(report: Dictionary, resource: String) -> float:
	var supply := float(report["production"][resource]) + float(report["supply"][resource])
	if resource != "electricity":
		var distribution := float(report["distribution"][resource])
		if distribution > 0.0:
			supply = minf(supply, distribution)
	return maxf(0.0, supply)


func calculate_coverage(report: Dictionary, level_value: int) -> Dictionary:
	var result := {}
	for category in SERVICE_CATEGORIES:
		var active := service_unlocked(category, level_value)
		var capacity := 0.0
		var need := 0.0
		if category in RESOURCE_KEYS:
			active = active and float(report["consumption"][category]) > 0.01
			capacity = effective_supply(report, category) + float(available.get(category, 0.0))
			if active:
				need = float(report["consumption"][category])
		else:
			active = active and int(report["population"]) > 0
			if active:
				need = ceil(float(report["population"]) / 100.0)
				for item in report["infrastructures"]:
					if item["category"] == category:
						capacity += float(item.get("coverage", 0.0))
		var ratio := 1.0
		if active and need > 0.0:
			ratio = clampf(capacity / need, 0.0, 1.0)
		var deficit := maxf(0.0, need - capacity) if active else 0.0
		result[category] = {
			"active": active,
			"capacity": capacity,
			"need": need,
			"ratio": ratio,
			"deficit": deficit,
			"unit": SERVICE_UNITS[category]
		}
	return result


func calculate_happiness(report: Dictionary) -> float:
	var weighted := 0.0
	var total_weight := 0.0
	for category in SERVICE_CATEGORIES:
		var item: Dictionary = report["coverage"].get(category, {})
		if not bool(item.get("active", false)):
			continue
		var weight := float(SERVICE_WEIGHTS[category])
		weighted += float(item["ratio"]) * weight
		total_weight += weight
	if total_weight <= 0.0:
		return 100.0
	return clampf(round(weighted / total_weight * 100.0), 0.0, 100.0)


static func recommendation_for_service(report: Dictionary, category: String, level_value: int, defs: Dictionary) -> String:
	var coverage: Dictionary = report["coverage"].get(category, {})
	var deficit := float(coverage.get("deficit", 0.0))
	if deficit <= 0.01:
		return "Capacité suffisante."
	var best_kind := ""
	var best_capacity := 0.0
	if category in RESOURCE_KEYS:
		for kind in defs:
			var def: Dictionary = defs[kind]
			if category_for_building(kind, def) != category or int(def["unlock"]) > level_value:
				continue
			var capacity := float(def.get("production", 0.0)) + float(def.get("supply", 0.0))
			if kind == "electricite":
				capacity = 60.0
			elif kind == "eau":
				capacity = 50.0
			if category != "electricity" and float(def.get("distribution", 0.0)) > 0.0:
				capacity = minf(capacity, float(def["distribution"]))
			if capacity > best_capacity:
				best_capacity = capacity
				best_kind = kind
	else:
		for kind in PUBLIC_COVERAGE_DEFS:
			if not defs.has(kind) or int(defs[kind]["unlock"]) > level_value:
				continue
			if category_for_building(kind, defs[kind]) != category:
				continue
			var capacity := coverage_for_kind(kind)
			if capacity > best_capacity:
				best_capacity = capacity
				best_kind = kind
	if best_kind.is_empty() or best_capacity <= 0.0:
		return "Il manque %.2f %s de capacité." % [deficit, SERVICE_UNITS[category]]
	var count := int(ceil(deficit / best_capacity))
	return "Il manque %.2f %s. Construisez %d × %s." % [deficit, SERVICE_UNITS[category], count, defs[best_kind]["name"]]


func resource_status(report: Dictionary, resource: String, available_value: float) -> String:
	var consumption := float(report["consumption"][resource])
	if consumption <= 0.01:
		return "green"
	var supply := effective_supply(report, resource) + maxf(0.0, available_value)
	if supply + 0.01 >= consumption:
		return "green"
	if supply + consumption * 0.25 >= consumption:
		return "orange"
	return "red"


func update_shortage(report: Dictionary) -> void:
	for resource in RESOURCE_KEYS:
		var consumption := float(report["consumption"][resource])
		var supply := effective_supply(report, resource)
		var ratio := 0.0
		if consumption > 0.01:
			ratio = clampf((consumption - supply - float(available[resource])) / consumption, 0.0, 1.0)
		shortage[resource] = ratio


func advance_time(delta_seconds: float, report: Dictionary) -> Array:
	var events: Array = []
	events.append_array(catch_up_due(report))
	var remaining := maxf(0.0, delta_seconds) * GAME_MINUTES_PER_SECOND
	var guard := 0
	while remaining > 0.0001 and guard < 1000:
		guard += 1
		var current_absolute := float(day - 1) * DAY_MINUTES + minute
		var billing_day := day if last_billing_day < day else day + 1
		var billing_absolute := float(billing_day - 1) * DAY_MINUTES + BILLING_MINUTE
		var step := remaining
		var billing_due := false
		if billing_absolute > current_absolute and billing_absolute <= current_absolute + remaining:
			step = billing_absolute - current_absolute
			billing_due = true
		_integrate(step, report)
		minute += step
		remaining -= step
		while minute >= DAY_MINUTES:
			minute -= DAY_MINUTES
			day += 1
		if billing_due:
			var created := _generate_billing(report, day, daily_municipal_consumption, daily_municipal_imported_consumption, daily_commercial_goods_cost)
			last_billing_day = day
			last_daily_consumption = daily_consumption.duplicate(true)
			last_daily_imported_consumption = daily_imported_consumption.duplicate(true)
			last_daily_municipal_consumption = daily_municipal_consumption.duplicate(true)
			last_daily_municipal_imported_consumption = daily_municipal_imported_consumption.duplicate(true)
			last_daily_commercial_goods_cost = daily_commercial_goods_cost
			daily_consumption = _zero_map()
			daily_imported_consumption = _zero_map()
			daily_municipal_consumption = _zero_map()
			daily_municipal_imported_consumption = _zero_map()
			daily_commercial_goods_cost = 0.0
			events.append_array(created)
			if step <= 0.0001:
				break
	update_shortage(report)
	return events


func _integrate(minutes_value: float, report: Dictionary) -> void:
	if minutes_value <= 0.0:
		return
	var fraction := minutes_value / DAY_MINUTES
	for resource in RESOURCE_KEYS:
		var demand := maxf(0.0, float(report["consumption"][resource]))
		var municipal_demand := maxf(0.0, float(report.get("municipal_consumption", report["consumption"]).get(resource, demand)))
		var municipal_ratio := clampf(municipal_demand / demand, 0.0, 1.0) if demand > 0.01 else 1.0
		var supply := effective_supply(report, resource)
		var demand_amount := demand * fraction
		var supply_amount := supply * fraction
		var total_before := maxf(0.0, float(available.get(resource, 0.0)))
		var imported_before := clampf(float(imported_available.get(resource, 0.0)), 0.0, total_before)
		var local_stock_before := maxf(0.0, total_before - imported_before)
		var local_supply_used := minf(supply_amount, demand_amount)
		var local_stock_used := minf(local_stock_before, maxf(0.0, demand_amount - local_supply_used))
		var local_delivered := local_supply_used + local_stock_used
		var imported_used := minf(imported_before, maxf(0.0, demand_amount - local_delivered))
		var delivered_amount := local_delivered + imported_used
		var imported_after := maxf(0.0, imported_before - imported_used)
		var storage := maxf(0.0, float(report["storage"][resource]))
		var total_after := total_before + supply_amount - delivered_amount
		total_after = clampf(total_after, imported_after, maxf(imported_after, storage))
		available[resource] = total_after
		imported_available[resource] = imported_after
		daily_imported_consumption[resource] += imported_used
		daily_consumption[resource] += delivered_amount
		daily_municipal_imported_consumption[resource] += imported_used * municipal_ratio
		daily_municipal_consumption[resource] += delivered_amount * municipal_ratio
		for consumer in report.get("resource_consumers", []):
			var target: Dictionary = consumer.get("building", {})
			var consumer_demand := maxf(0.0, float(consumer.get("demand", {}).get(resource, 0.0)))
			if target.is_empty() or consumer_demand <= 0.0 or demand <= 0.0:
				continue
			var share := consumer_demand * fraction / demand
			_record_supply(target, resource, delivered_amount * share, imported_used * share)
		if demand > 0.01:
			shortage[resource] = clampf((demand_amount - delivered_amount) / maxf(demand_amount, 0.000001), 0.0, 1.0)
		else:
			shortage[resource] = 0.0


func catch_up_due(report: Dictionary) -> Array:
	var created: Array = []
	var guard := 0
	while guard < 100:
		guard += 1
		var due_day := last_billing_day + 1
		var current_absolute := float(day - 1) * DAY_MINUTES + minute
		var due_absolute := float(due_day - 1) * DAY_MINUTES + BILLING_MINUTE
		if due_absolute > current_absolute:
			break
		var consumption: Dictionary = daily_municipal_consumption if due_day == day else last_daily_municipal_consumption
		var imported_consumption: Dictionary = daily_municipal_imported_consumption if due_day == day else last_daily_municipal_imported_consumption
		var goods_cost := daily_commercial_goods_cost if due_day == day else last_daily_commercial_goods_cost
		created.append_array(_generate_billing(report, due_day, consumption, imported_consumption, goods_cost))
		last_billing_day = due_day
		last_daily_consumption = (daily_consumption if due_day == day else last_daily_consumption).duplicate(true)
		last_daily_imported_consumption = (daily_imported_consumption if due_day == day else last_daily_imported_consumption).duplicate(true)
		last_daily_municipal_consumption = consumption.duplicate(true)
		last_daily_municipal_imported_consumption = imported_consumption.duplicate(true)
		last_daily_commercial_goods_cost = goods_cost
		if due_day == day:
			daily_consumption = _zero_map()
			daily_imported_consumption = _zero_map()
			daily_municipal_consumption = _zero_map()
			daily_municipal_imported_consumption = _zero_map()
			daily_commercial_goods_cost = 0.0
	return created


func _generate_billing(report: Dictionary, billing_day: int, consumption: Dictionary, imported_consumption: Dictionary = {}, commercial_goods_cost: float = 0.0) -> Array:
	var created: Array = []
	var sections := {}
	var billable_consumption := {}
	var total := 0.0
	var has_charges := false
	var maintenance_total := 0.0
	var goods_cost := maxf(0.0, commercial_goods_cost)
	var costs: Dictionary = report.get("costs", empty_costs())
	for category in SERVICE_CATEGORIES:
		var section: Dictionary = costs.get(category, empty_costs()[category]).duplicate(true)
		if category in RESOURCE_KEYS:
			var billable := maxf(0.0, float(consumption.get(category, 0.0)) - float(imported_consumption.get(category, 0.0)))
			billable_consumption[category] = billable
			section["consumption_cost"] = billable * float(TARIFFS[category])
		section["total"] = float(section["operating"]) + float(section["maintenance"]) + float(section["personnel"]) + float(section["equipment"]) + float(section["consumption_cost"])
		sections[category] = section
		total += float(section["total"])
		maintenance_total += float(section["maintenance"])
		if float(section["total"]) > 0.01 or (category in RESOURCE_KEYS and float(billable_consumption.get(category, 0.0)) > 0.01):
			has_charges = true
	var other_daily_cost := float(report.get("other_daily_cost", 0.0))
	if not has_charges and other_daily_cost <= 0.01 and goods_cost <= 0.01:
		return created
	total += other_daily_cost
	total += goods_cost
	total += FIXED_INVOICE_FEE
	var id := "global_%d" % billing_day
	if invoice_by_id(id) != null:
		return created
	var invoice := {
		"id": id,
		"kind": "invoice",
		"day": billing_day,
		"minute": BILLING_MINUTE,
		"resource": "global",
		"sender": "Services publics",
		"subject": "Facture globale des services publics - Jour %d" % billing_day,
		"period": "Jour %d - 16:00" % billing_day,
		"sections": sections,
		"consumption": consumption.duplicate(true),
		"details": consumption.duplicate(true),
		"imported_consumption": imported_consumption.duplicate(true),
		"billable_consumption": billable_consumption.duplicate(true),
		"maintenance_total": maintenance_total,
		"other_daily_cost": other_daily_cost,
		"commercial_goods_cost": goods_cost,
		"total": total,
		"payment_amount": Economy.payment_amount(total),
		"status": "unpaid",
		"read": false
	}
	invoices.append(invoice)
	created.append(invoice)
	messages.append({
		"id": id,
		"kind": "invoice",
		"invoice_id": id,
		"day": billing_day,
		"minute": BILLING_MINUTE,
		"sender": invoice["sender"],
		"subject": invoice["subject"],
		"preview": "Total des charges : %s" % Economy.format_exact(total),
		"read": false,
		"archived": false
	})
	return created


func invoice_by_id(id: String) -> Variant:
	for invoice in invoices:
		if str(invoice.get("id", "")) == id:
			return invoice
	return null


func message_by_id(id: String) -> Variant:
	for message in messages:
		if str(message.get("id", "")) == id:
			return message
	return null


func mark_message_read(id: String) -> void:
	var message = message_by_id(id)
	if message != null:
		message["read"] = true
	var invoice = invoice_by_id(id)
	if invoice != null:
		invoice["read"] = true


func active_messages() -> Array:
	var result: Array = []
	for message in messages:
		if bool(message.get("archived", false)):
			continue
		var invoice = invoice_by_id(str(message.get("invoice_id", message.get("id", ""))))
		if invoice != null and str(invoice.get("status", "unpaid")) == "paid":
			continue
		result.append(message)
	return result


func unread_count() -> int:
	var count := 0
	for message in active_messages():
		if not bool(message.get("read", false)):
			count += 1
	return count


func pay_invoice(id: String, argent_value: int, payment_day: int, payment_minute: float) -> Dictionary:
	var invoice = invoice_by_id(id)
	if invoice == null:
		return {"ok": false, "reason": "missing", "argent": argent_value}
	if str(invoice["status"]) == "paid":
		return {"ok": false, "reason": "already_paid", "argent": argent_value}
	var amount := int(invoice["payment_amount"])
	if argent_value < amount:
		return {"ok": false, "reason": "insufficient", "argent": argent_value, "amount": amount}
	invoice["status"] = "paid"
	invoice["paid_day"] = payment_day
	invoice["paid_minute"] = payment_minute
	var service := "Services publics" if str(invoice.get("resource", "global")) == "global" else str(RESOURCE_SENDERS.get(invoice.get("resource", ""), invoice.get("resource", "")))
	var history_sections = invoice.get("sections", {})
	if not history_sections is Dictionary:
		history_sections = {}
	var history_consumption = invoice.get("details", {})
	if invoice.get("consumption", null) is Dictionary:
		history_consumption = invoice["consumption"]
	payment_history.append({
		"invoice_id": id,
		"service": service,
		"amount": amount,
		"invoice_day": int(invoice["day"]),
		"invoice_minute": float(invoice.get("minute", BILLING_MINUTE)),
		"payment_day": payment_day,
		"payment_minute": payment_minute,
		"period": str(invoice.get("period", "Jour %d - 16:00" % int(invoice["day"]))),
		"sections": history_sections.duplicate(true),
		"consumption": history_consumption.duplicate(true),
		"commercial_goods_cost": float(invoice.get("commercial_goods_cost", 0.0))
	})
	var message = message_by_id(id)
	if message != null:
		message["paid"] = true
		message["archived"] = true
		message["read"] = true
	return {"ok": true, "argent": argent_value - amount, "amount": amount}


func migrate_legacy_money(_report: Dictionary) -> void:
	for invoice in invoices:
		if not invoice is Dictionary:
			continue
		if not invoice.has("sections") or not invoice["sections"] is Dictionary:
			invoice["sections"] = {}
		if not invoice.has("consumption") or not invoice["consumption"] is Dictionary:
			invoice["consumption"] = invoice.get("details", {}).duplicate(true) if invoice.get("details", null) is Dictionary else {}
		if not invoice.has("details") or not invoice["details"] is Dictionary:
			invoice["details"] = invoice["consumption"].duplicate(true)
		if not invoice.has("imported_consumption") or not invoice["imported_consumption"] is Dictionary:
			invoice["imported_consumption"] = {}
		if not invoice.has("billable_consumption") or not invoice["billable_consumption"] is Dictionary:
			invoice["billable_consumption"] = {}
		if not invoice.has("commercial_goods_cost"):
			invoice["commercial_goods_cost"] = 0.0
		if not invoice.has("other_daily_cost"):
			invoice["other_daily_cost"] = 0.0
		if not invoice.has("total") and invoice.has("payment_amount"):
			invoice["total"] = float(invoice["payment_amount"])
		if not invoice.has("payment_amount") and invoice.has("total"):
			invoice["payment_amount"] = Economy.payment_amount(invoice["total"])
		if not invoice.has("status"):
			invoice["status"] = "unpaid"


func to_dict() -> Dictionary:
	return {
		"day": day,
		"minute": minute,
		"last_billing_day": last_billing_day,
		"available": available.duplicate(true),
		"daily_consumption": daily_consumption.duplicate(true),
		"last_daily_consumption": last_daily_consumption.duplicate(true),
		"imported_available": imported_available.duplicate(true),
		"daily_imported_consumption": daily_imported_consumption.duplicate(true),
		"last_daily_imported_consumption": last_daily_imported_consumption.duplicate(true),
		"daily_municipal_consumption": daily_municipal_consumption.duplicate(true),
		"daily_municipal_imported_consumption": daily_municipal_imported_consumption.duplicate(true),
		"last_daily_municipal_consumption": last_daily_municipal_consumption.duplicate(true),
		"last_daily_municipal_imported_consumption": last_daily_municipal_imported_consumption.duplicate(true),
		"daily_commercial_goods_cost": daily_commercial_goods_cost,
		"last_daily_commercial_goods_cost": last_daily_commercial_goods_cost,
		"shortage": shortage.duplicate(true),
		"shortage_time": shortage_time.duplicate(true),
		"messages": messages.duplicate(true),
		"invoices": invoices.duplicate(true),
		"payment_history": payment_history.duplicate(true)
	}


func from_dict(data: Dictionary) -> void:
	reset()
	day = maxi(1, int(data.get("day", 1)))
	minute = clampf(float(data.get("minute", START_MINUTE)), 0.0, DAY_MINUTES - 0.001)
	last_billing_day = maxi(0, int(data.get("last_billing_day", 0)))
	available = _load_float_map(data.get("available", {}), _zero_map())
	daily_consumption = _load_float_map(data.get("daily_consumption", {}), _zero_map())
	last_daily_consumption = _load_float_map(data.get("last_daily_consumption", {}), _zero_map())
	imported_available = _load_float_map(data.get("imported_available", {}), _zero_map())
	daily_imported_consumption = _load_float_map(data.get("daily_imported_consumption", {}), _zero_map())
	last_daily_imported_consumption = _load_float_map(data.get("last_daily_imported_consumption", {}), _zero_map())
	daily_municipal_consumption = _load_float_map(data.get("daily_municipal_consumption", data.get("daily_consumption", {})), _zero_map())
	daily_municipal_imported_consumption = _load_float_map(data.get("daily_municipal_imported_consumption", data.get("daily_imported_consumption", {})), _zero_map())
	last_daily_municipal_consumption = _load_float_map(data.get("last_daily_municipal_consumption", data.get("last_daily_consumption", {})), _zero_map())
	last_daily_municipal_imported_consumption = _load_float_map(data.get("last_daily_municipal_imported_consumption", data.get("last_daily_imported_consumption", {})), _zero_map())
	daily_commercial_goods_cost = maxf(0.0, float(data.get("daily_commercial_goods_cost", 0.0)))
	last_daily_commercial_goods_cost = maxf(0.0, float(data.get("last_daily_commercial_goods_cost", 0.0)))
	shortage = _load_float_map(data.get("shortage", {}), _zero_map())
	shortage_time = _load_float_map(data.get("shortage_time", {}), _zero_map())
	messages = data.get("messages", []).duplicate(true)
	invoices = data.get("invoices", []).duplicate(true)
	payment_history = data.get("payment_history", []).duplicate(true)


func _load_float_map(source: Variant, fallback: Dictionary) -> Dictionary:
	var result := fallback.duplicate(true)
	if source is Dictionary:
		for key in result:
			result[key] = maxf(0.0, float(source.get(key, result[key])))
	return result
