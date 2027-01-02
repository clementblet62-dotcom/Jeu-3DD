extends RefCounted

const MAX_CONSTRUCTION_MINUTES := 180.0
const GAME_MINUTES_PER_REAL_SECOND := 2.0
const MIN_POPULATION_PROTECTED_RATIO := 0.40

const EXPLICIT_MINUTES := {
	"eolienne": 10.0,
	"chateau_eau": 10.0,
	"centrale_electrique": 55.0,
	"reservoir_eau": 38.0,
	"champ_solaire": 75.0,
	"station_compression_gaz": 38.0,
	"terminal_gazier": 105.0,
	"usine_nucleaire": 180.0,
	"caserne_pompiers": 35.0,
	"centre_secours_principal": 75.0,
	"commissariat_police": 35.0,
	"hotel_de_police": 75.0,
	"clinique": 35.0,
	"hopital_central": 75.0,
	"ecole_primaire": 35.0,
	"college_public": 60.0,
	"lycee_moderne": 75.0,
	"mairie": 60.0,
	"usine": 120.0,
	"centre_commercial": 45.0,
	"restaurant": 30.0,
	"bar": 25.0,
	"cafe": 20.0,
	"parc": 35.0
}


static func duration_for_def(kind: String, def: Dictionary) -> float:
	if kind == "centre_echanges":
		return 0.0
	if def.has("construction_minutes"):
		return clampf(float(def["construction_minutes"]), 1.0, MAX_CONSTRUCTION_MINUTES)
	if EXPLICIT_MINUTES.has(kind):
		return float(EXPLICIT_MINUTES[kind])
	var category := str(def.get("cat", ""))
	var size_x := maxi(1, int(def.get("size_x", def.get("size", 1))))
	var size_z := maxi(1, int(def.get("size_z", def.get("size", 1))))
	var area := float(size_x * size_z)
	var floors := maxi(1, int(def.get("floors", 1)))
	var minutes := 2.0
	if def.get("content_model", false):
		var group := str(def.get("urban_group", ""))
		if group == "arbres" or group == "haies":
			minutes = 3.0
		elif group == "fleurs" or group == "mobilier":
			minutes = 2.0
		elif group == "petits_espaces" or group == "fontaines":
			minutes = 6.0
		elif group == "parcs_quartier":
			minutes = 35.0
		elif group == "grands_parcs" or group == "places":
			minutes = 50.0
		else:
			minutes = clampf(2.0 + area * 0.35, 2.0, 60.0)
	elif def.get("collective_residence", false):
		minutes = clampf(18.0 + floors * 4.0 + area * 0.35, 20.0, 100.0)
	elif category == "habitation":
		minutes = clampf(8.0 + area * 0.35, 8.0, 15.0)
	elif category in ["proximite", "commercial"]:
		minutes = clampf(10.0 + area * 0.45, 10.0, 35.0)
	elif category in ["entreprise", "usine"]:
		minutes = clampf(25.0 + area * 0.55, 25.0, 120.0)
	elif def.get("public_service", false) or def.get("utility", false):
		minutes = clampf(20.0 + area * 0.65, 20.0, 120.0)
	else:
		minutes = clampf(2.0 + area * 0.35 + floors * 2.0, 1.0, 180.0)
	return clampf(minutes, 1.0, MAX_CONSTRUCTION_MINUTES)


static func absolute_minute(day_value: int, minute_value: float) -> float:
	return float(maxi(1, day_value) - 1) * 1440.0 + minute_value


static func remaining_minutes(building: Dictionary, current_absolute_minute: float) -> float:
	if not building.has("construction_duration"):
		return 0.0
	var duration := float(building["construction_duration"])
	if duration <= 0.0 or bool(building.get("construction_complete", false)):
		return 0.0
	var start := float(building.get("construction_start", current_absolute_minute))
	var elapsed := maxf(0.0, current_absolute_minute - start)
	return maxf(0.0, duration - elapsed)


static func is_operational(building: Dictionary, current_absolute_minute: float) -> bool:
	return remaining_minutes(building, current_absolute_minute) <= 0.001


static func progress_ratio(building: Dictionary, current_absolute_minute: float) -> float:
	if not building.has("construction_duration") or float(building["construction_duration"]) <= 0.0:
		return 1.0
	return clampf(1.0 - remaining_minutes(building, current_absolute_minute) / float(building["construction_duration"]), 0.0, 1.0)


static func format_minutes(minutes_value: float) -> String:
	var total := maxi(0, int(ceil(minutes_value)))
	var hours := total / 60
	var minutes := total % 60
	if hours > 0:
		return "%d h %02d min" % [hours, minutes]
	return "%d min" % minutes


static func profitability(def: Dictionary, daily_cost: float) -> Dictionary:
	var cycle_seconds := maxf(0.001, float(def.get("time", 0.0)))
	var income := maxf(0.0, float(def.get("income", 0)))
	var cycle_minutes := cycle_seconds * GAME_MINUTES_PER_REAL_SECOND
	var hourly_gross := income * 60.0 / maxf(1.0, cycle_minutes) if income > 0.0 else 0.0
	var hourly_net := hourly_gross - maxf(0.0, daily_cost) / 24.0
	var net_cycle := income - maxf(0.0, daily_cost) * cycle_minutes / 1440.0
	var construction_price := maxf(0.0, float(def.get("cost", 0)))
	return {
		"cycle_minutes": cycle_minutes,
		"income": income,
		"hourly_gross": hourly_gross,
		"hourly_net": hourly_net,
		"net_cycle": net_cycle,
		"daily_cost": daily_cost,
		"payback_hours_gross": construction_price / hourly_gross if hourly_gross > 0.001 else -1.0,
		"payback_hours_net": construction_price / hourly_net if hourly_net > 0.001 else -1.0
	}
