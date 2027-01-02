extends RefCounted

const Content = preload("res://scripts/exchange_content.gd")

var contracts: Dictionary = {}
var history: Array = []
var next_purchase_id := 1
var supplier_day := 1
var supplier_used_today := 0.0
var automatic_accumulator := 0.0


func _init() -> void:
	reset()


func reset() -> void:
	contracts.clear()
	for resource in Content.RESOURCES:
		contracts[resource] = {
			"enabled": false, "automatic": false,
			"quantity": float(Content.DEFAULT_QUANTITIES[resource])
		}
	history.clear()
	next_purchase_id = 1
	supplier_day = 1
	supplier_used_today = 0.0
	automatic_accumulator = 0.0


func set_enabled(resource: String, enabled: bool) -> void:
	if contracts.has(resource):
		contracts[resource]["enabled"] = enabled


func set_automatic(resource: String, automatic: bool) -> void:
	if contracts.has(resource):
		contracts[resource]["automatic"] = automatic


func set_quantity(resource: String, quantity: float) -> void:
	if contracts.has(resource):
		contracts[resource]["quantity"] = maxf(0.0, quantity)


func supplier_remaining(day: int) -> float:
	if supplier_day != day:
		supplier_day = day
		supplier_used_today = 0.0
	return maxf(0.0, Content.SUPPLIER_CAPACITY_PER_DAY - supplier_used_today)


func auto_quantity(resource: String, report: Dictionary, available: float, storage: float, gas_allowed: bool = true) -> float:
	if not contracts.has(resource) or not bool(contracts[resource]["enabled"]) or not bool(contracts[resource]["automatic"]):
		return 0.0
	if resource == "gas" and not gas_allowed:
		return 0.0
	var consumption_map: Dictionary = report.get("consumption", {})
	var production_map: Dictionary = report.get("production", {})
	var supply_map: Dictionary = report.get("supply", {})
	var consumption := float(consumption_map.get(resource, 0.0))
	if consumption <= 0.0:
		return 0.0
	var local_supply := float(production_map.get(resource, 0.0)) + float(supply_map.get(resource, 0.0))
	var distribution := float(report.get("distribution", {}).get(resource, 0.0))
	if resource != "electricity" and distribution > 0.0:
		local_supply = minf(local_supply, distribution)
	var deficit_rate := maxf(0.0, consumption - local_supply)
	if deficit_rate <= 0.0:
		return 0.0
	var target := deficit_rate * Content.AUTO_TARGET_DAYS
	var quantity := maxf(0.0, target - maxf(0.0, available))
	return minf(quantity, maxf(0.0, storage - maxf(0.0, available)))


func advance_automatic(delta_minutes: float) -> bool:
	var any_automatic := false
	for resource in Content.RESOURCES:
		if bool(contracts[resource]["enabled"]) and bool(contracts[resource]["automatic"]):
			any_automatic = true
			break
	if not any_automatic:
		automatic_accumulator = 0.0
		return false
	automatic_accumulator += maxf(0.0, delta_minutes)
	if automatic_accumulator < Content.AUTO_INTERVAL_GAME_MINUTES:
		return false
	automatic_accumulator = 0.0
	return true


func purchase(resource: String, quantity: float, argent: int, storage_available: float, supplier_available: float, day: int, minute: float, mode: String) -> Dictionary:
	if not contracts.has(resource):
		return {"ok": false, "error": "Ressource inconnue", "argent": argent}
	if not bool(contracts[resource]["enabled"]):
		return {"ok": false, "error": "Activez d'abord les achats de cette ressource", "argent": argent}
	var price := Content.unit_price(resource)
	if price <= 0.0:
		return {"ok": false, "error": "Tarif indisponible", "argent": argent}
	var requested := maxf(0.0, quantity)
	var affordable := floori(float(argent) / price)
	var actual := minf(requested, minf(maxf(0.0, storage_available), maxf(0.0, supplier_available)))
	actual = minf(actual, float(affordable))
	if actual <= 0.0:
		return {"ok": false, "error": "Solde, stockage ou capacité fournisseur insuffisant", "argent": argent}
	var total := int(ceil(actual * price))
	if total > argent:
		return {"ok": false, "error": "Solde insuffisant", "argent": argent}
	if supplier_day != day:
		supplier_day = day
		supplier_used_today = 0.0
	supplier_used_today += actual
	var entry := {
		"id": "exchange_%d" % next_purchase_id,
		"day": day, "minute": minute, "resource": resource,
		"quantity": actual, "unit_price": price, "total": total, "mode": mode
	}
	next_purchase_id += 1
	history.append(entry)
	return {
		"ok": true, "quantity": actual, "cost": total, "argent": argent - total,
		"purchase": entry, "adjusted": actual < requested
	}


func daily_cost(day: int, resource: String = "") -> float:
	var total := 0.0
	for entry in history:
		if int(entry.get("day", 0)) != day:
			continue
		if not resource.is_empty() and str(entry.get("resource", "")) != resource:
			continue
		total += float(entry.get("total", 0.0))
	return total


func to_dict() -> Dictionary:
	return {
		"contracts": contracts.duplicate(true), "history": history.duplicate(true),
		"next_purchase_id": next_purchase_id, "supplier_day": supplier_day,
		"supplier_used_today": supplier_used_today, "automatic_accumulator": automatic_accumulator
	}


func from_dict(data: Dictionary) -> void:
	reset()
	var saved_contracts: Dictionary = data.get("contracts", {})
	for resource in Content.RESOURCES:
		var saved: Dictionary = saved_contracts.get(resource, {})
		contracts[resource]["enabled"] = bool(saved.get("enabled", false))
		contracts[resource]["automatic"] = bool(saved.get("automatic", false))
		contracts[resource]["quantity"] = maxf(0.0, float(saved.get("quantity", Content.DEFAULT_QUANTITIES[resource])))
	history = data.get("history", []).duplicate(true)
	next_purchase_id = maxi(1, int(data.get("next_purchase_id", 1)))
	supplier_day = maxi(1, int(data.get("supplier_day", 1)))
	supplier_used_today = maxf(0.0, float(data.get("supplier_used_today", 0.0)))
	automatic_accumulator = maxf(0.0, float(data.get("automatic_accumulator", 0.0)))
