extends RefCounted

const RESOURCE_KEYS := ["electricity", "water", "gas"]
const RESOURCE_NAMES := {"electricity": "Électricité", "water": "Eau", "gas": "Gaz"}
const RESOURCE_UNITS := {"electricity": "kWh", "water": "m³", "gas": "m³"}
const RESOURCE_SENDERS := {"electricity": "Fournisseur d'électricité", "water": "Service des eaux", "gas": "Fournisseur de gaz"}
const TARIFFS := {"electricity": 0.12, "water": 0.08, "gas": 0.10}
const FIXED_INVOICE_FEE := 0.50
const UTILITY_GROUPS := {"electricity": "Électricité", "water": "Eau", "gas": "Gaz"}
const UTILITY_DEFS := {
	"eolienne": {"name": "Éolienne", "group": "electricity", "size_x": 1, "size_z": 1, "cost": 80, "xp": 10, "unlock": 1, "production": 40.0, "supply": 0.0, "storage": 20.0, "distribution": 0.0, "maintenance": 1.0, "efficiency": 0.80, "animated": true},
	"centrale_electrique": {"name": "Centrale électrique", "group": "electricity", "size_x": 5, "size_z": 5, "cost": 350, "xp": 30, "unlock": 5, "production": 180.0, "supply": 0.0, "storage": 80.0, "distribution": 0.0, "maintenance": 8.0, "efficiency": 0.95, "animated": false},
	"champ_solaire": {"name": "Champ de panneaux solaires", "group": "electricity", "size_x": 7, "size_z": 7, "cost": 500, "xp": 40, "unlock": 10, "production": 140.0, "supply": 0.0, "storage": 60.0, "distribution": 0.0, "maintenance": 4.0, "efficiency": 0.75, "animated": false},
	"usine_nucleaire": {"name": "Usine nucléaire", "group": "electricity", "size_x": 10, "size_z": 12, "cost": 1200, "xp": 70, "unlock": 20, "production": 650.0, "supply": 0.0, "storage": 250.0, "distribution": 0.0, "maintenance": 20.0, "efficiency": 0.98, "animated": false},
	"chateau_eau": {"name": "Château d'eau", "group": "water", "size_x": 1, "size_z": 1, "cost": 70, "xp": 8, "unlock": 1, "production": 0.0, "supply": 20.0, "storage": 80.0, "distribution": 60.0, "maintenance": 1.0, "efficiency": 0.90, "animated": false, "use": {"electricity": 0.5}},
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


func _zero_map() -> Dictionary:
	return {"electricity": 0.0, "water": 0.0, "gas": 0.0}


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
		"maintenance": _zero_map(),
		"infrastructures": [],
		"gas_active": gas_active(level_value),
		"population": population_value
	}
	for resource in RESOURCE_KEYS:
		report["production"][resource] = float(BASE_PRODUCTION[resource])
		report["supply"][resource] = float(BASE_SUPPLY[resource])
		report["storage"][resource] = float(BASE_STORAGE[resource])
	var housing: Array = []
	var total_housing_capacity := 0
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		var kind: String = b["type"]
		if not defs.has(kind):
			continue
		var def: Dictionary = defs[kind]
		var building_level := clampi(int(b.get("level", 1)), 1, 10)
		if kind == "electricite":
			report["production"]["electricity"] += 60.0
			report["maintenance"]["electricity"] += 2.0
			report["infrastructures"].append({"kind": kind, "name": def["name"], "resource": "electricity", "production": 60.0, "supply": 0.0, "storage": 0.0, "maintenance": 2.0, "efficiency": 0.90, "level": building_level})
		if kind == "eau":
			report["supply"]["water"] += 50.0
			report["storage"]["water"] += 50.0
			report["distribution"]["water"] += 50.0
			report["maintenance"]["water"] += 2.0
			report["infrastructures"].append({"kind": kind, "name": def["name"], "resource": "water", "production": 0.0, "supply": 50.0, "storage": 50.0, "maintenance": 2.0, "efficiency": 0.90, "level": building_level})
		if def.get("utility", false):
			var group: String = def["group"]
			report["production"][group] += float(def.get("production", 0.0))
			report["supply"][group] += float(def.get("supply", 0.0))
			report["storage"][group] += float(def.get("storage", 0.0))
			report["distribution"][group] += float(def.get("distribution", 0.0))
			report["maintenance"][group] += float(def.get("maintenance", 0.0))
			var use: Dictionary = def.get("use", {})
			for resource in use:
				report["consumption"][resource] += float(use[resource])
			report["infrastructures"].append({
				"kind": kind,
				"name": def["name"],
				"resource": group,
				"production": float(def.get("production", 0.0)),
				"supply": float(def.get("supply", 0.0)),
				"storage": float(def.get("storage", 0.0)),
				"maintenance": float(def.get("maintenance", 0.0)),
				"efficiency": float(def.get("efficiency", 1.0)),
				"level": building_level
			})
		elif def["cat"] == "habitation":
			var capacity := 10 + (building_level - 1) * 2
			housing.append({"level": building_level, "capacity": capacity})
			total_housing_capacity += capacity
		elif def["cat"] == "proximite" or def["cat"] == "commercial" or def["cat"] == "entreprise" or def["cat"] == "usine":
			_add_commercial_consumption(report["consumption"], building_level, def["cat"] == "usine" or def["cat"] == "entreprise", report["gas_active"])
		elif def["cat"] == "services_publics":
			report["consumption"]["electricity"] += 1.0 + 0.20 * building_level
			report["consumption"]["water"] += 0.50 + 0.10 * building_level
			if report["gas_active"]:
				report["consumption"]["gas"] += 0.20 + 0.05 * building_level
	if not housing.is_empty():
		for item in housing:
			var residents := float(population_value) * float(item["capacity"]) / float(total_housing_capacity)
			_add_housing_consumption(report["consumption"], float(item["level"]), residents, report["gas_active"])
	elif population_value > 0:
		_add_housing_consumption(report["consumption"], 1, float(population_value), report["gas_active"])
	for resource in RESOURCE_KEYS:
		if resource != "electricity" and float(report["distribution"][resource]) <= 0.0:
			report["distribution"][resource] = float(report["production"][resource]) + float(report["supply"][resource])
	return report


func _add_housing_consumption(consumption: Dictionary, building_level: int, residents: float, gas_needed: bool) -> void:
	var factor := 1.0 + 0.08 * float(building_level - 1)
	consumption["electricity"] += residents * 0.35 * factor
	consumption["water"] += residents * 0.25 * factor
	if gas_needed:
		consumption["gas"] += residents * 0.12 * factor


func _add_commercial_consumption(consumption: Dictionary, building_level: int, industrial: bool, gas_needed: bool) -> void:
	var multiplier := 2.0 if industrial else 1.0
	consumption["electricity"] += (2.0 + float(building_level)) * multiplier
	consumption["water"] += (1.0 + 0.50 * float(building_level)) * multiplier
	if gas_needed:
		consumption["gas"] += (0.50 + 0.25 * float(building_level)) * multiplier


func effective_supply(report: Dictionary, resource: String) -> float:
	var supply := float(report["production"][resource]) + float(report["supply"][resource])
	if resource != "electricity":
		var distribution := float(report["distribution"][resource])
		if distribution > 0.0:
			supply = minf(supply, distribution)
	return maxf(0.0, supply)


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
			var created := _generate_billing(report, day, daily_consumption)
			last_billing_day = day
			last_daily_consumption = daily_consumption.duplicate(true)
			daily_consumption = _zero_map()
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
		var demand := float(report["consumption"][resource])
		var supply := effective_supply(report, resource)
		var before := float(available[resource])
		var buffer := before / maxf(fraction, 0.000001)
		var delivered := minf(demand, supply + buffer)
		daily_consumption[resource] += delivered * fraction
		var after := before + (supply - delivered) * fraction
		var storage := maxf(0.0, float(report["storage"][resource]))
		available[resource] = clampf(after, 0.0, storage)
		if demand > 0.01:
			shortage[resource] = clampf((demand - delivered) / demand, 0.0, 1.0)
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
		var consumption: Dictionary = daily_consumption if due_day == day else last_daily_consumption
		created.append_array(_generate_billing(report, due_day, consumption))
		last_billing_day = due_day
		last_daily_consumption = consumption.duplicate(true)
		if due_day == day:
			daily_consumption = _zero_map()
	return created


func _generate_billing(report: Dictionary, billing_day: int, consumption: Dictionary) -> Array:
	var created: Array = []
	var active: Array = []
	for resource in RESOURCE_KEYS:
		if resource == "gas" and not bool(report["gas_active"]):
			continue
		if float(consumption[resource]) > 0.01 or float(report["maintenance"][resource]) > 0.01:
			active.append(resource)
	if active.is_empty():
		return created
	var maintenance_total := 0.0
	for resource in RESOURCE_KEYS:
		maintenance_total += float(report["maintenance"][resource])
	var maintenance_share := maintenance_total / float(active.size())
	for resource in active:
		var id := "%d_%s" % [billing_day, resource]
		if invoice_by_id(id) != null:
			continue
		var used := maxf(0.0, float(consumption[resource]))
		var resource_cost := used * float(TARIFFS[resource])
		var total := maxf(0.0, resource_cost + maintenance_share + FIXED_INVOICE_FEE)
		var invoice := {
			"id": id,
			"kind": "invoice",
			"day": billing_day,
			"minute": BILLING_MINUTE,
			"resource": resource,
			"sender": RESOURCE_SENDERS[resource],
			"subject": "Facture %s - Jour %d" % [RESOURCE_NAMES[resource], billing_day],
			"consumption": used,
			"details": consumption.duplicate(true),
			"unit_price": float(TARIFFS[resource]),
			"resource_cost": resource_cost,
			"maintenance": maintenance_share,
			"maintenance_total": maintenance_total,
			"total": total,
			"payment_amount": int(ceil(total)),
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
			"preview": "Consommation : %.2f %s - Total : %.2f $" % [used, RESOURCE_UNITS[resource], total],
			"read": false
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


func unread_count() -> int:
	var count := 0
	for message in messages:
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
	var message = message_by_id(id)
	if message != null:
		message["paid"] = true
	return {"ok": true, "argent": argent_value - amount, "amount": amount}


func to_dict() -> Dictionary:
	return {
		"day": day,
		"minute": minute,
		"last_billing_day": last_billing_day,
		"available": available.duplicate(true),
		"daily_consumption": daily_consumption.duplicate(true),
		"last_daily_consumption": last_daily_consumption.duplicate(true),
		"shortage": shortage.duplicate(true),
		"shortage_time": shortage_time.duplicate(true),
		"messages": messages.duplicate(true),
		"invoices": invoices.duplicate(true)
	}


func from_dict(data: Dictionary) -> void:
	reset()
	day = maxi(1, int(data.get("day", 1)))
	minute = clampf(float(data.get("minute", START_MINUTE)), 0.0, DAY_MINUTES - 0.001)
	last_billing_day = maxi(0, int(data.get("last_billing_day", 0)))
	available = _load_float_map(data.get("available", {}), _zero_map())
	daily_consumption = _load_float_map(data.get("daily_consumption", {}), _zero_map())
	last_daily_consumption = _load_float_map(data.get("last_daily_consumption", {}), _zero_map())
	shortage = _load_float_map(data.get("shortage", {}), _zero_map())
	shortage_time = _load_float_map(data.get("shortage_time", {}), _zero_map())
	messages = data.get("messages", []).duplicate(true)
	invoices = data.get("invoices", []).duplicate(true)


func _load_float_map(source: Variant, fallback: Dictionary) -> Dictionary:
	var result := fallback.duplicate(true)
	if source is Dictionary:
		for key in result:
			result[key] = maxf(0.0, float(source.get(key, result[key])))
	return result
