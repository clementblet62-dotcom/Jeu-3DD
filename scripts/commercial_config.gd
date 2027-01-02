extends RefCounted

const Economy = preload("res://scripts/economy_config.gd")
const Construction = preload("res://scripts/construction_config.gd")
const Utilities = preload("res://scripts/utility_services.gd")

const REFERENCE_POPULATION := 100.0
const COMMERCIAL_CATEGORIES := ["proximite", "commercial", "entreprise", "usine"]
const BASE_PROFILES := {
	"proximite": {
		"customers": 40.0, "basket": 200.0, "goods_ratio": 0.55, "radius": 35.0,
		"open_hours": 12.0, "attractiveness": 1.0, "resource_multiplier": 1.0,
		"gas_multiplier": 1.0, "wage_multiplier": 1.0, "maintenance_multiplier": 1.0,
		"operating_multiplier": 1.0
	},
	"commercial": {
		"customers": 150.0, "basket": 260.0, "goods_ratio": 0.58, "radius": 70.0,
		"open_hours": 16.0, "attractiveness": 1.0, "resource_multiplier": 1.5,
		"gas_multiplier": 1.0, "wage_multiplier": 1.15, "maintenance_multiplier": 1.1,
		"operating_multiplier": 1.1
	},
	"entreprise": {
		"customers": 28.0, "basket": 650.0, "goods_ratio": 0.35, "radius": 60.0,
		"open_hours": 10.0, "attractiveness": 1.0, "resource_multiplier": 1.8,
		"gas_multiplier": 1.0, "wage_multiplier": 1.25, "maintenance_multiplier": 1.1,
		"operating_multiplier": 1.15
	},
	"usine": {
		"customers": 42.0, "basket": 1200.0, "goods_ratio": 0.65, "radius": 80.0,
		"open_hours": 20.0, "attractiveness": 1.0, "resource_multiplier": 2.4,
		"gas_multiplier": 1.2, "wage_multiplier": 1.2, "maintenance_multiplier": 1.25,
		"operating_multiplier": 1.2
	}
}
const PROFILE_OVERRIDES := {
	"epicerie": {"customers": 45.0, "basket": 180.0, "goods_ratio": 0.62, "wage_multiplier": 0.85},
	"boucherie": {"customers": 28.0, "basket": 320.0, "goods_ratio": 0.68, "wage_multiplier": 1.05},
	"poissonnerie": {"customers": 24.0, "basket": 380.0, "goods_ratio": 0.70, "wage_multiplier": 1.05},
	"fleuriste": {"customers": 18.0, "basket": 260.0, "goods_ratio": 0.55, "wage_multiplier": 0.90},
	"primeur": {"customers": 32.0, "basket": 220.0, "goods_ratio": 0.60, "wage_multiplier": 0.90},
	"cafe": {"customers": 70.0, "basket": 90.0, "goods_ratio": 0.35, "open_hours": 14.0, "wage_multiplier": 1.20},
	"restaurant": {"customers": 38.0, "basket": 420.0, "goods_ratio": 0.42, "open_hours": 12.0, "wage_multiplier": 1.45},
	"commerce": {"customers": 40.0, "basket": 200.0, "goods_ratio": 0.55},
	"boulangerie": {"customers": 55.0, "basket": 110.0, "goods_ratio": 0.45, "open_hours": 10.0, "wage_multiplier": 0.95},
	"bar": {"customers": 60.0, "basket": 140.0, "goods_ratio": 0.38, "open_hours": 14.0, "wage_multiplier": 1.20},
	"pharmacie": {"customers": 20.0, "basket": 350.0, "goods_ratio": 0.45, "wage_multiplier": 1.10},
	"centre_commercial": {"customers": 180.0, "basket": 260.0, "goods_ratio": 0.58, "radius": 70.0, "open_hours": 16.0},
	"bureau": {"customers": 35.0, "basket": 500.0, "goods_ratio": 0.25, "wage_multiplier": 1.30},
	"btp": {"customers": 18.0, "basket": 900.0, "goods_ratio": 0.55, "wage_multiplier": 1.20},
	"tech": {"customers": 25.0, "basket": 750.0, "goods_ratio": 0.30, "wage_multiplier": 1.35},
	"usine": {"customers": 42.0, "basket": 1200.0, "goods_ratio": 0.65},
	"bar_plage": {"customers": 80.0, "basket": 130.0, "goods_ratio": 0.35, "attractiveness": 1.20, "open_hours": 14.0},
	"magasin_surf": {"customers": 25.0, "basket": 300.0, "goods_ratio": 0.50, "attractiveness": 1.15},
	"glacier_snacks": {"customers": 90.0, "basket": 80.0, "goods_ratio": 0.30, "attractiveness": 1.25, "open_hours": 10.0},
	"restaurant_fruits_mer": {"customers": 35.0, "basket": 450.0, "goods_ratio": 0.48, "attractiveness": 1.20, "open_hours": 12.0},
	"location_nautique": {"customers": 20.0, "basket": 500.0, "goods_ratio": 0.35, "attractiveness": 1.25, "open_hours": 10.0}
}


static func is_commercial(def: Dictionary) -> bool:
	return bool(def.get("commercial", false)) or str(def.get("cat", "")) in COMMERCIAL_CATEGORIES


static func profile_for(kind: String, def: Dictionary) -> Dictionary:
	var category := str(def.get("cat", "proximite"))
	var profile: Dictionary = BASE_PROFILES.get(category, BASE_PROFILES["proximite"]).duplicate(true)
	var override: Dictionary = PROFILE_OVERRIDES.get(kind, {})
	for key in override:
		profile[key] = override[key]
	return profile


static func reference_income(kind: String, def: Dictionary) -> int:
	var use := Utilities.building_consumption(kind, def, 1, 0.0, false)
	var result := evaluate(kind, def, 1, REFERENCE_POPULATION, REFERENCE_POPULATION, 100.0, 1.0, 0, use, {})
	return int(result["revenue"])


static func evaluate(kind: String, def: Dictionary, building_level: int, population: float, nearby_population: float, happiness: float, accessibility: float, competition: int, resource_use: Dictionary, imported_shares: Dictionary = {}, recorded_supply: bool = false, supplied_use: Dictionary = {}, supplied_imported: Dictionary = {}, private_account: bool = false) -> Dictionary:
	var profile := profile_for(kind, def)
	var level := clampi(building_level, 1, 10)
	var cycle_minutes := maxf(1.0, float(def.get("time", 0.0)) * Construction.GAME_MINUTES_PER_REAL_SECOND)
	var cycle_fraction := cycle_minutes / 1440.0
	var demand := maxf(0.0, nearby_population) + maxf(0.0, population) * 0.15
	var customers := 0.0
	if demand > 0.01:
		var population_factor := clampf(sqrt(demand / REFERENCE_POPULATION), 0.0, 4.0)
		var happiness_factor := 0.55 + 0.45 * clampf(happiness / 100.0, 0.0, 1.0)
		var accessibility_factor := 0.55 + 0.45 * clampf(accessibility, 0.0, 1.0)
		var competition_factor := 1.0 / (1.0 + 0.20 * maxf(0, competition))
		var level_factor := 1.0 + 0.10 * float(level - 1)
		var schedule_factor := clampf(cycle_minutes / 60.0 / maxf(1.0, float(profile["open_hours"])), 0.25, 1.0)
		customers = float(profile["customers"]) * population_factor * happiness_factor * accessibility_factor * competition_factor * level_factor * schedule_factor * float(profile["attractiveness"])
	var revenue := int(round(customers * float(profile["basket"])))
	var goods_cost := float(revenue) * float(profile["goods_ratio"])
	var fixed_costs := Utilities.cost_for_building(kind, def)
	var fixed_daily := float(fixed_costs.get("total", 0.0))
	var fixed_cycle := fixed_daily * cycle_fraction
	var resource_daily := 0.0
	var local_resource_daily := 0.0
	var imported_resource_daily := 0.0
	var resource_costs := {}
	for resource in Utilities.RESOURCE_KEYS:
		var demand_quantity := maxf(0.0, float(resource_use.get(resource, 0.0)))
		var cycle_quantity := demand_quantity * cycle_fraction
		var imported_quantity := 0.0
		if recorded_supply:
			cycle_quantity = maxf(0.0, float(supplied_use.get(resource, 0.0)))
			imported_quantity = clampf(float(supplied_imported.get(resource, 0.0)), 0.0, cycle_quantity)
		else:
			var imported_share := clampf(float(imported_shares.get(resource, 0.0)), 0.0, 1.0)
			imported_quantity = cycle_quantity * imported_share
		var local_quantity := maxf(0.0, cycle_quantity - imported_quantity)
		var daily_quantity := cycle_quantity / cycle_fraction
		var daily_imported := imported_quantity / cycle_fraction
		var daily_local := local_quantity / cycle_fraction
		var tariff := float(Economy.TARIFFS.get(resource, 0.0))
		var total := daily_quantity * tariff
		var local := daily_local * tariff
		var imported := daily_imported * tariff
		resource_costs[resource] = {
			"quantity": daily_quantity, "total": total, "local": local, "imported": imported,
			"imported_share": imported_quantity / cycle_quantity if cycle_quantity > 0.0 else 0.0,
			"cycle_quantity": cycle_quantity, "cycle_total": total * cycle_fraction,
			"cycle_local": local * cycle_fraction, "cycle_imported": imported * cycle_fraction
		}
		resource_daily += total
		local_resource_daily += local
		imported_resource_daily += imported
	var resource_cycle := resource_daily * cycle_fraction
	var local_resource_cycle := local_resource_daily * cycle_fraction
	var imported_resource_cycle := imported_resource_daily * cycle_fraction
	var chargeable_resource_cycle := local_resource_cycle if private_account else resource_cycle
	var gross_margin_cycle := float(revenue) - goods_cost
	var operating_margin_cycle := gross_margin_cycle - fixed_cycle - chargeable_resource_cycle
	var net_cycle := operating_margin_cycle
	var cycle_hours := cycle_minutes / 60.0
	var construction_price := maxf(0.0, float(def.get("cost", 0)))
	var gross_hourly := float(revenue) / cycle_hours
	var net_hourly := net_cycle / cycle_hours
	return {
		"profile": profile, "level": level, "cycle_minutes": cycle_minutes,
		"customers": customers, "revenue": revenue, "goods_ratio": float(profile["goods_ratio"]),
		"goods_cost": goods_cost, "fixed_costs": fixed_costs, "fixed_daily": fixed_daily,
		"fixed_cycle": fixed_cycle, "resource_costs": resource_costs,
		"gross_margin_cycle": gross_margin_cycle, "operating_margin_cycle": operating_margin_cycle,
		"gross_margin_rate": gross_margin_cycle / float(revenue) if revenue > 0 else 0.0,
		"resource_daily": resource_daily, "resource_cycle": resource_cycle,
		"local_resource_daily": local_resource_daily, "imported_resource_daily": imported_resource_daily,
		"local_resource_cycle": local_resource_cycle, "imported_resource_cycle": imported_resource_cycle,
		"chargeable_resource_cycle": chargeable_resource_cycle, "recorded_supply": recorded_supply,
		"private_account": private_account,
		"net_cycle": net_cycle, "daily_revenue": float(revenue) * 1440.0 / cycle_minutes,
		"daily_net": net_cycle * 1440.0 / cycle_minutes, "gross_hourly": gross_hourly,
		"net_hourly": net_hourly,
		"payback_hours_gross": construction_price / gross_hourly if gross_hourly > 0.001 else -1.0,
		"payback_hours_net": construction_price / net_hourly if net_hourly > 0.001 else -1.0
	}


static func nearby_population(buildings: Dictionary, defs: Dictionary, target_cell: Vector2i, population: int, radius: float, current_minute: float = 0.0) -> float:
	if target_cell.x < 0 or target_cell.y < 0:
		return maxf(0.0, float(population)) * 0.20
	var entries: Array = []
	var total_capacity := 0
	var has_residential := false
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		var kind := str(b.get("type", ""))
		if not defs.has(kind) or str(defs[kind].get("cat", "")) != "habitation":
			continue
		has_residential = true
		if not Construction.is_operational(b, current_minute):
			continue
		var def: Dictionary = defs[kind]
		var level := clampi(int(b.get("level", 1)), 1, 10)
		var capacity := int(def.get("capacity", 10 + (level - 1) * 2)) if def.get("collective_residence", false) else 10 + (level - 1) * 2
		total_capacity += capacity
		entries.append({"cell": cell, "capacity": capacity})
	if total_capacity <= 0:
		if has_residential:
			return 0.0
		return maxf(0.0, float(population)) * 0.20
	var nearby := 0.0
	for entry in entries:
		var delta := Vector2(entry["cell"] - target_cell)
		var distance := delta.length()
		if distance > radius:
			continue
		var falloff := clampf(1.0 - distance / maxf(1.0, radius + 1.0), 0.15, 1.0)
		nearby += float(population) * float(entry["capacity"]) / float(total_capacity) * falloff
	return nearby


static func competition_count(buildings: Dictionary, defs: Dictionary, target_cell: Vector2i, radius: float, current_minute: float = 0.0) -> int:
	var count := 0
	for cell in buildings:
		if cell == target_cell:
			continue
		var b: Dictionary = buildings[cell]
		var kind := str(b.get("type", ""))
		if not defs.has(kind) or not is_commercial(defs[kind]):
			continue
		if not Construction.is_operational(b, current_minute):
			continue
		if Vector2(cell - target_cell).length() <= radius:
			count += 1
	return count


static func accessibility(buildings: Dictionary, defs: Dictionary, target_cell: Vector2i, current_minute: float = 0.0) -> float:
	if target_cell.x < 0 or target_cell.y < 0:
		return 0.75
	for dz in range(-2, 3):
		for dx in range(-2, 3):
			var candidate := target_cell + Vector2i(dx, dz)
			if not buildings.has(candidate):
				continue
			var b: Dictionary = buildings[candidate]
			var kind := str(b.get("type", ""))
			if not defs.has(kind):
				continue
			var def: Dictionary = defs[kind]
			if not Construction.is_operational(b, current_minute):
				continue
			if str(def.get("cat", "")) == "voirie" and not bool(def.get("river_tool", false)):
				return 1.0
	return 0.35


static func imported_shares(utilities) -> Dictionary:
	var result := {}
	for resource in Utilities.RESOURCE_KEYS:
		var consumed := float(utilities.daily_consumption.get(resource, 0.0))
		var imported := float(utilities.daily_imported_consumption.get(resource, 0.0))
		result[resource] = clampf(imported / consumed, 0.0, 1.0) if consumed > 0.01 else 0.0
	return result


static func evaluate_building(kind: String, def: Dictionary, b: Dictionary, cell: Vector2i, buildings: Dictionary, defs: Dictionary, population: int, happiness: int, player_level: int, utilities, recorded_supply: bool = false, current_minute: float = 0.0) -> Dictionary:
	var level := clampi(int(b.get("level", 1)), 1, 10)
	var use := Utilities.building_consumption(kind, def, level, 0.0, player_level >= Utilities.GAS_LEVEL)
	var profile := profile_for(kind, def)
	var radius := float(profile["radius"])
	var nearby := nearby_population(buildings, defs, cell, population, radius, current_minute)
	var competition := competition_count(buildings, defs, cell, radius, current_minute)
	var access := accessibility(buildings, defs, cell, current_minute)
	var has_supply_ledger := bool(b.get("resource_supply_recorded", false))
	if not has_supply_ledger:
		for resource in Utilities.RESOURCE_KEYS:
			if float(b.get("resource_supplied", {}).get(resource, 0.0)) > 0.0 or float(b.get("resource_imported_supplied", {}).get(resource, 0.0)) > 0.0:
				has_supply_ledger = true
	var use_recorded_supply := recorded_supply and has_supply_ledger
	var private_account := str(b.get("revenue_owner", "private")) != "municipal"
	return evaluate(kind, def, level, float(population), nearby, float(happiness), access, competition, use, imported_shares(utilities), use_recorded_supply, b.get("resource_supplied", {}), b.get("resource_imported_supplied", {}), private_account)
