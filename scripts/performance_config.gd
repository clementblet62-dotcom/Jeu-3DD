extends RefCounted

const PROFILE_ORDER := ["economie", "balanced", "quality"]
const PROFILES := {
	"economie": {
		"label": "Économie de batterie", "fps": 30, "shadows": true,
		"shadow_distance": 70.0, "shadow_mode": 0, "visibility_distance": 180.0,
		"fog": false, "effects": false, "update_scale": 2.0
	},
	"balanced": {
		"label": "Équilibré", "fps": 30, "shadows": true,
		"shadow_distance": 200.0, "shadow_mode": 2, "visibility_distance": 400.0,
		"fog": true, "effects": true, "update_scale": 1.0
	},
	"quality": {
		"label": "Qualité", "fps": 60, "shadows": true,
		"shadow_distance": 300.0, "shadow_mode": 2, "visibility_distance": 700.0,
		"fog": true, "effects": true, "update_scale": 1.0
	}
}


static func get_profile(key: String) -> Dictionary:
	return PROFILES.get(key, PROFILES["balanced"]).duplicate(true)


static func default_fps(key: String, mobile: bool) -> int:
	if key == "balanced":
		return 30 if mobile else 60
	return int(get_profile(key)["fps"])
