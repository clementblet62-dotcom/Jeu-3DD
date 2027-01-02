extends RefCounted

const Economy = preload("res://scripts/economy_config.gd")
const Commercial = preload("res://scripts/commercial_config.gd")

const CATEGORIES := ["residential", "commercial", "industrial"]
const LABELS := {"residential": "Résidentielle", "commercial": "Commerciale", "industrial": "Industrielle"}
const DEFAULT_RATES := {"residential": 100.0, "commercial": 0.0, "industrial": 0.0}
const MIN_RATES := {"residential": 0.0, "commercial": 0.0, "industrial": 0.0}
const MAX_RATES := {"residential": 200.0, "commercial": 50.0, "industrial": 50.0}
const RATE_STEP := 5.0
const RESIDENTIAL_HAPPINESS_STEP := 0.04
const COMMERCIAL_HAPPINESS_STEP := 0.08
const INDUSTRIAL_HAPPINESS_STEP := 0.04

var rates: Dictionary = {}
var collected: Dictionary = {}


func _init() -> void:
	reset()


func reset() -> void:
	rates = DEFAULT_RATES.duplicate(true)
	collected = {}
	for category in CATEGORIES:
		collected[category] = 0


static func category_for_def(def: Dictionary) -> String:
	if str(def.get("cat", "")) == "usine":
		return "industrial"
	if Commercial.is_commercial(def):
		return "commercial"
	return ""


func is_category(category: String) -> bool:
	return CATEGORIES.has(category)


func normalize_rate(category: String, value: Variant) -> float:
	if not is_category(category):
		return 0.0
	return clampf(float(value), float(MIN_RATES[category]), float(MAX_RATES[category]))


func set_rate(category: String, value: Variant) -> bool:
	if not is_category(category):
		return false
	rates[category] = normalize_rate(category, value)
	return true


func rate(category: String) -> float:
	return float(rates.get(category, DEFAULT_RATES.get(category, 0.0)))


func tax_for(category: String, base: Variant, rate_override: Variant = null) -> int:
	if not is_category(category):
		return 0
	var selected_rate := rate(category) if rate_override == null else normalize_rate(category, rate_override)
	return int(round(maxf(0.0, float(base)) * selected_rate / 100.0))


func residential_tax(population_value: Variant, rate_override: Variant = null) -> int:
	var base := maxf(0.0, float(population_value)) * float(Economy.POP_TAX_PER_HABITANT)
	return tax_for("residential", base, rate_override)


func record_collection(category: String, amount: Variant) -> void:
	if not is_category(category):
		return
	collected[category] = maxi(0, int(collected.get(category, 0)) + maxi(0, int(amount)))


func collected_total() -> int:
	var total := 0
	for category in CATEGORIES:
		total += int(collected.get(category, 0))
	return total


func happiness_modifier() -> float:
	var residential := (100.0 - rate("residential")) * RESIDENTIAL_HAPPINESS_STEP
	var commercial := -rate("commercial") * COMMERCIAL_HAPPINESS_STEP
	var industrial := -rate("industrial") * INDUSTRIAL_HAPPINESS_STEP
	return clampf(residential + commercial + industrial, -10.0, 4.0)


func to_dict() -> Dictionary:
	return {"rates": rates.duplicate(true), "collected": collected.duplicate(true)}


func from_dict(data: Dictionary) -> void:
	reset()
	var saved_rates = data.get("rates", {})
	if saved_rates is Dictionary:
		for category in CATEGORIES:
			if saved_rates.has(category):
				set_rate(category, saved_rates[category])
	var saved_collected = data.get("collected", {})
	if saved_collected is Dictionary:
		for category in CATEGORIES:
			collected[category] = maxi(0, int(saved_collected.get(category, 0)))
