extends RefCounted

const Construction = preload("res://scripts/construction_config.gd")

const SAVE_VERSION := 2
const CURRENCY_NAME := "W"
const STARTING_BALANCE := 1000000
const POP_TAX_PER_HABITANT := 500
const TARIFFS := {"electricity": 0.35, "water": 4.50, "gas": 3.50}
const FIXED_INVOICE_FEE := 500.0
const STARTING_LEVEL := 1

const PRICES := {
	"petite_maison_classique": 300000,
	"maison_familiale": 300000,
	"maison_contemporaine": 400000,
	"maison_campagne": 350000,
	"maison_bourgeoise": 450000,
	"maison_mediterraneenne": 400000,
	"petite_maison_moderne": 400000,
	"petite_maison_luxe": 500000,
	"grande_maison_classique": 350000,
	"grande_maison_moderne": 400000,
	"grande_maison_luxe": 500000,
	"appart_banlieue_classique": 500000,
	"appart_banlieue_moderne": 650000,
	"appart_banlieue_luxe": 750000,
	"grand_appart_classique": 750000,
	"grand_appart_moderne": 900000,
	"grand_appart_luxe": 1000000,
	"gratte_ciel_classique": 1200000,
	"gratte_ciel_moderne": 1500000,
	"gratte_ciel_luxe": 2000000,
	"eolienne": 3250000,
	"centrale_electrique": 250000000,
	"champ_solaire": 32000000,
	"usine_nucleaire": 5200000000,
	"chateau_eau": 250000,
	"reservoir_eau": 8000000,
	"station_compression_gaz": 15000000,
	"terminal_gazier": 100000000,
	"caserne_pompiers": 1500000,
	"centre_secours_principal": 5000000,
	"commissariat_police": 1800000,
	"hotel_de_police": 6000000,
	"clinique": 8000000,
	"hopital_central": 60000000,
	"ecole_primaire": 5000000,
	"college_public": 15000000,
	"lycee_moderne": 25000000,
	"epicerie": 200000,
	"fleuriste": 220000,
	"primeur": 240000,
	"boulangerie": 250000,
	"poissonnerie": 280000,
	"boucherie": 300000,
	"cafe": 350000,
	"bar": 400000,
	"restaurant": 700000,
	"pharmacie": 900000,
	"commerce": 250000,
	"centre_commercial": 1500000,
	"bureau": 500000,
	"btp": 800000,
	"tech": 1200000,
	"usine": 2000000,
	"mairie": 0,
	"centre_echanges": 0,
	"ecole": 5000000,
	"college": 15000000,
	"universite": 25000000,
	"commissariat": 1800000,
	"pompiers": 1500000,
	"eau": 250000,
	"electricite": 250000000,
	"assainissement": 8000000,
	"parc": 35000
}

const HOUSING_BASE_PRICES := {
	"petite_maison": 300000,
	"grande_maison": 350000,
	"appart_banlieue": 500000,
	"grand_appart": 750000,
	"gratte_ciel": 1200000
}
const HOUSING_STYLE_COST_MULTIPLIERS := {"classique": 1.0, "moderne": 1.3, "luxe": 1.8}

const INCOMES := {
	"petite_maison": 3600,
	"grande_maison": 6400,
	"appart_banlieue": 13000,
	"grand_appart": 24000,
	"gratte_ciel": 48000,
	"proximite": 12000,
	"commercial": 60000,
	"entreprise": 35000,
	"usine": 180000
}

const COMMERCIAL_PAYBACK_HOURS := {
	"proximite": 60.0,
	"commercial": 96.0,
	"entreprise": 120.0,
	"usine": 180.0
}
const LARGE_SHOP_PAYBACK_HOURS := 96.0


static func price_for(kind: String, fallback: int = 0) -> int:
	return int(PRICES.get(kind, fallback))


static func housing_price_for(hcat: String, style: String, fallback: int = 0) -> int:
	var direct_key := "%s_%s" % [hcat, style]
	if PRICES.has(direct_key):
		return int(PRICES[direct_key])
	var base_price := int(HOUSING_BASE_PRICES.get(hcat, fallback))
	var style_multiplier := float(HOUSING_STYLE_COST_MULTIPLIERS.get(style, 1.0))
	return int(round(float(base_price) * style_multiplier))


static func income_for(def: Dictionary, kind: String = "") -> int:
	var category := str(def.get("cat", ""))
	var base := int(INCOMES.get(category, 0))
	if def.has("hcat"):
		base = int(INCOMES.get(str(def["hcat"]), base))
	var style_multiplier := 1.0
	match str(def.get("style", "classique")):
		"moderne": style_multiplier = 1.2
		"luxe": style_multiplier = 1.5
	var base_income := int(round(float(base) * style_multiplier))
	if not (category in ["proximite", "commercial", "entreprise", "usine"]):
		return base_income
	var cycle_seconds := maxf(0.0, float(def.get("time", 0.0)))
	var construction_price := int(def.get("cost", 0))
	if cycle_seconds <= 0.0 or construction_price <= 0:
		return base_income
	var target_payback := float(COMMERCIAL_PAYBACK_HOURS.get(category, 120.0))
	if category == "proximite" and construction_price >= 500000:
		target_payback = LARGE_SHOP_PAYBACK_HOURS
	if bool(def.get("coastal", false)):
		target_payback = maxf(target_payback, LARGE_SHOP_PAYBACK_HOURS)
	var breakdown := cost_breakdown(kind, construction_price)
	var daily_cost := float(breakdown["operating"]) + float(breakdown["maintenance"]) + float(breakdown["personnel"]) + float(breakdown["equipment"])
	var cycle_minutes := cycle_seconds * Construction.GAME_MINUTES_PER_REAL_SECOND
	var hourly_net_needed := float(construction_price) / target_payback
	var hourly_gross_needed := hourly_net_needed + daily_cost / 24.0
	return maxi(1, int(round(hourly_gross_needed * cycle_minutes / 60.0)))


static func cost_breakdown(kind: String, construction_price: int) -> Dictionary:
	var ratio := 0.0012 if construction_price < 1000000 else 0.0008
	var total := maxf(25.0, float(construction_price) * ratio)
	if kind in ["usine_nucleaire", "centrale_electrique", "hopital_central", "terminal_gazier"]:
		total = maxf(total, 25000.0)
	var personnel := total * 0.35
	var equipment := total * 0.15
	var maintenance := total * 0.25
	var operating := total - personnel - equipment - maintenance
	return {
		"operating": snappedf(operating, 0.01),
		"maintenance": snappedf(maintenance, 0.01),
		"personnel": snappedf(personnel, 0.01),
		"equipment": snappedf(equipment, 0.01)
	}


static func upgrade_cost(def: Dictionary, current_level: int) -> int:
	if str(def.get("cat", "")) == "gouvernement" and int(def.get("cost", 1)) == 0:
		return 0
	return maxi(1000, int(round(float(def.get("cost", 1000)) * 0.08 * float(maxi(1, current_level)))))


static func format_money(amount: Variant, decimals: int = 0) -> String:
	var value := absf(float(amount))
	var negative := float(amount) < 0.0
	var text := ""
	if value >= 1000000000.0:
		var billions := value / 1000000000.0
		var billion_decimals := decimals if decimals > 0 else (0 if is_equal_approx(billions, round(billions)) else 1)
		text = String.num(billions, billion_decimals) + " Md W"
	elif value >= 1000000.0:
		var millions := value / 1000000.0
		var million_decimals := decimals if decimals > 0 else (0 if is_equal_approx(millions, round(millions)) else 1)
		text = String.num(millions, million_decimals) + " M W"
	else:
		text = _group_int(int(round(value))) + " W"
	text = text.replace(".", ",")
	return ("-" if negative else "") + text


static func format_exact(amount: Variant) -> String:
	var value := float(amount)
	var negative := value < 0.0
	var whole := int(floor(absf(value)))
	var fraction: float = absf(value) - floor(absf(value))
	var cents := int(round(fraction * 100.0))
	if cents >= 100:
		whole += 1
		cents = 0
	var text := _group_int(whole)
	if cents > 0:
		text += ",%02d" % cents
	text += " W"
	return ("-" if negative else "") + text


static func _group_int(value: int) -> String:
	var digits := str(absi(value))
	var result := ""
	var count := 0
	for index in range(digits.length() - 1, -1, -1):
		result = digits[index] + result
		count += 1
		if count % 3 == 0 and index > 0:
			result = " " + result
	return ("-" if value < 0 else "") + result


static func payment_amount(total: Variant) -> int:
	return int(ceil(maxf(0.0, float(total))))


static func migrate_legacy_balance(buildings: Dictionary, defs: Dictionary, pending_recalculated: bool) -> int:
	var result := STARTING_BALANCE
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		var kind := str(b.get("type", ""))
		if not defs.has(kind):
			continue
		var def: Dictionary = defs[kind]
		var value := int(def.get("cost", 0))
		result += int(round(float(value) * 0.5))
		if pending_recalculated:
			result += int(b.get("pending", 0))
	return result
