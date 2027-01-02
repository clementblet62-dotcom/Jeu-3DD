extends RefCounted

const URBAN_GROUPS := [["transport", "Transports en commun"]]

const BUILDING_DEFS := {
	"bus_stop_pole": {
		"name": "Arrêt de bus classique – Poteau",
		"size_x": 1, "size_z": 1, "cost": 18000, "xp": 8, "unlock": 4,
		"construction_minutes": 8.0, "maintenance": 20.0, "transport_role": "stop"
	},
	"bus_stop_shelter": {
		"name": "Arrêt de bus avec abribus",
		"size_x": 2, "size_z": 2, "cost": 35000, "xp": 12, "unlock": 6,
		"construction_minutes": 14.0, "maintenance": 35.0, "transport_role": "stop"
	},
	"bus_depot": {
		"name": "Dépôt central de bus",
		"size_x": 10, "size_z": 12, "cost": 900000, "xp": 35, "unlock": 10,
		"construction_minutes": 120.0, "maintenance": 180.0, "transport_role": "depot",
		"fleet_capacity": 12
	}
}

const BUS_MODELS := {
	"urban": {
		"name": "Bus urbain classique", "cost": 150000, "capacity": 40,
		"speed": 2.2, "energy": "diesel", "operating_cost": 90.0,
		"maintenance_cost": 45.0, "personnel_cost": 70.0, "energy_cost": 55.0
	},
	"articulated": {
		"name": "Bus urbain articulé", "cost": 240000, "capacity": 55,
		"speed": 2.0, "energy": "diesel", "operating_cost": 130.0,
		"maintenance_cost": 65.0, "personnel_cost": 95.0, "energy_cost": 80.0
	},
	"electric": {
		"name": "Bus électrique moderne", "cost": 210000, "capacity": 45,
		"speed": 2.3, "energy": "electric", "operating_cost": 75.0,
		"maintenance_cost": 40.0, "personnel_cost": 70.0, "energy_cost": 35.0
	}
}

const FREQUENCIES := [5.0, 10.0, 15.0, 20.0]
const TICK_FARE := 400
const DEPOT_FLEET_CAPACITY := 12
const STOP_POPULATION_RADIUS := 8
const DEMAND_PER_POPULATION_MINUTE := 0.002
const BUS_STOP_DWELL_SECONDS := 3.0
const GAME_MINUTES_PER_REAL_SECOND := 2.0
const ELECTRIC_BUS_DAILY_KWH := 8.0
const KM_PER_WORLD_UNIT := 0.001


static func def_rows() -> Array:
	var result: Array = []
	for key in BUILDING_DEFS:
		var row: Dictionary = BUILDING_DEFS[key].duplicate(true)
		row["key"] = key
		result.append(row)
	return result


static func bus_model(model: String) -> Dictionary:
	return BUS_MODELS.get(model, BUS_MODELS["urban"]).duplicate(true)
