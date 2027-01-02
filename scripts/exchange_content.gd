extends RefCounted

const Economy = preload("res://scripts/economy_config.gd")

const RESOURCES := ["electricity", "water", "gas"]
const SUPPLIER_NAME := "Valmont"
const SUPPLIER_DESCRIPTION := "Ville voisine fournissant électricité, eau et gaz."
const SUPPLIER_CAPACITY_PER_DAY := 10000.0
const AUTO_INTERVAL_GAME_MINUTES := 60.0
const AUTO_TARGET_DAYS := 1.0
const DEFAULT_QUANTITIES := {"electricity": 500.0, "water": 50.0, "gas": 50.0}
const MANUAL_QUANTITIES := {
	"electricity": [100.0, 500.0, 1000.0],
	"water": [10.0, 50.0, 100.0],
	"gas": [10.0, 50.0, 100.0]
}


static func unit_price(resource: String) -> float:
	return float(Economy.TARIFFS.get(resource, 0.0))


static func resource_label(resource: String) -> String:
	match resource:
		"electricity":
			return "Électricité"
		"water":
			return "Eau"
		"gas":
			return "Gaz"
	return resource
