extends RefCounted

const BASE_HOUSING_CAPACITY := 10
const HOUSING_CAPACITY_PER_LEVEL := 2
const MAX_HOUSING_LEVEL := 10

const BASE_ARRIVALS_PER_GAME_MINUTE := 1.0 / 30.0
const MAX_ARRIVALS_PER_GAME_MINUTE := 2.0 / 30.0
const FREE_PLACES_REFERENCE := 100.0
const MAX_ARRIVALS_PER_UPDATE := 8
const MAX_ACCUMULATED_ARRIVALS := 8.0
const SLOWED_HAPPINESS_MULTIPLIER := 0.35


static func individual_housing_capacity(building_level: int) -> int:
	var level := clampi(building_level, 1, MAX_HOUSING_LEVEL)
	return BASE_HOUSING_CAPACITY + (level - 1) * HOUSING_CAPACITY_PER_LEVEL


static func residential_capacity_for_display(def: Dictionary, building_level: int) -> int:
	if bool(def.get("collective_residence", false)):
		return int(def.get("capacity", individual_housing_capacity(building_level)))
	return individual_housing_capacity(building_level)


static func growth_rate(free_places: int, happiness: int, service_coverage: float, residential_buildings: int, population: int) -> float:
	if free_places <= 0 or happiness < 60:
		return 0.0
	var service_factor := clampf(service_coverage, 0.0, 1.0)
	if service_factor <= 0.0:
		return 0.0
	var happiness_factor := 1.0 if happiness >= 80 else SLOWED_HAPPINESS_MULTIPLIER
	var free_factor := clampf(sqrt(float(free_places) / FREE_PLACES_REFERENCE), 0.5, 1.5)
	var development_factor := 1.0 + minf(float(residential_buildings), 20.0) * 0.02
	var population_factor := 1.0 + minf(float(population), 1000.0) * 0.0002
	var rate := BASE_ARRIVALS_PER_GAME_MINUTE * happiness_factor * service_factor * free_factor * development_factor * population_factor
	return minf(rate, MAX_ARRIVALS_PER_GAME_MINUTE)


static func growth_state(free_places: int, happiness: int, service_coverage: float) -> Dictionary:
	if happiness < 60:
		return {"state": "DÉPARTS", "reason": "Bonheur inférieur à 60 %"}
	if free_places <= 0:
		return {"state": "BLOQUÉE", "reason": "Aucun logement résidentiel disponible"}
	if service_coverage <= 0.01:
		return {"state": "RALENTIE", "reason": "Services publics insuffisants"}
	if happiness < 80:
		return {"state": "RALENTIE", "reason": "Bonheur entre 60 et 79 %"}
	return {"state": "ACTIVE", "reason": "Conditions favorables"}


static func calculate_growth(accumulator: float, elapsed_minutes: float, free_places: int, happiness: int, service_coverage: float, residential_buildings: int, population: int) -> Dictionary:
	var rate := growth_rate(free_places, happiness, service_coverage, residential_buildings, population)
	var state := growth_state(free_places, happiness, service_coverage)
	var raw_progress := maxf(0.0, accumulator) + maxf(0.0, elapsed_minutes) * rate
	if happiness < 60 or free_places <= 0:
		raw_progress = 0.0
	raw_progress = minf(raw_progress, MAX_ACCUMULATED_ARRIVALS + 0.999)
	var arrivals := 0
	if rate > 0.0 and free_places > 0:
		arrivals = mini(mini(int(floor(raw_progress)), free_places), MAX_ARRIVALS_PER_UPDATE)
	var progress := raw_progress - float(arrivals)
	if arrivals >= free_places:
		progress = 0.0
	var next_arrival := -1.0
	if rate > 0.0 and free_places > 0:
		next_arrival = maxf(0.0, (1.0 - progress) / rate)
	return {
		"arrivals": arrivals,
		"progress": progress,
		"rate": rate,
		"next_arrival_minutes": next_arrival,
		"state": state["state"],
		"reason": state["reason"]
	}
