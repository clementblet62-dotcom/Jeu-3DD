extends RefCounted

const Economy = preload("res://scripts/economy_config.gd")
const Utilities = preload("res://scripts/utility_services.gd")
const Construction = preload("res://scripts/construction_config.gd")
const Commercial = preload("res://scripts/commercial_config.gd")
const Population = preload("res://scripts/population_config.gd")


static func text_for_building(cell: Vector2i, b: Dictionary, buildings: Dictionary, defs: Dictionary, utilities, population: int, happiness: int, player_level: int, current_minute: float, category_name: String, report_override: Dictionary = {}, fiscal_system = null) -> String:
	var kind := str(b.get("type", ""))
	if not defs.has(kind):
		return ""
	var def: Dictionary = defs[kind]
	var report: Dictionary = report_override
	if report.is_empty():
		report = utilities.calculate_report(buildings, defs, population, player_level)
	var level := clampi(int(b.get("level", 1)), 1, 10)
	var residents := 0.0
	if str(def.get("cat", "")) == "habitation":
		residents = Utilities.housing_residents_for_cell(buildings, defs, cell, population)
	var commercial_result := {}
	if Commercial.is_commercial(def):
		commercial_result = Commercial.evaluate_building(kind, def, b, cell, buildings, defs, population, happiness, player_level, utilities, false, current_minute)
	var current_income := _current_income(def, b, population, residents, fiscal_system)
	if not commercial_result.is_empty():
		current_income = int(commercial_result["revenue"])
	var lines: Array[String] = []
	lines.append("Catégorie : %s" % category_name)
	lines.append("Emprise : %d × %d cases" % [int(def.get("size_x", def.get("size", 1))), int(def.get("size_z", def.get("size", 1)))])
	lines.append("Utilité : %s" % _utility_description(def, kind))
	var situation: Array[String] = []
	situation.append("État : %s" % _state_text(b, def, buildings, utilities, population, player_level, current_minute, report, residents))
	if not Construction.is_operational(b, current_minute):
		var remaining := Construction.remaining_minutes(b, current_minute)
		situation.append("Avancement : %.0f %% - Temps restant : %s" % [Construction.progress_ratio(b, current_minute) * 100.0, _format_seconds(remaining * 60.0)])
	elif float(def.get("time", 0.0)) > 0.0 and current_income > 0:
		var remaining_cycle := maxf(0.0, float(def["time"]) - float(b.get("progress", 0.0)))
		situation.append("Prochain revenu : dans %s" % _format_seconds(remaining_cycle))
	_append_section(lines, "SITUATION ACTUELLE", situation)
	var resources: Array[String] = []
	_append_resources(resources, cell, b, def, buildings, utilities, population, player_level, report, residents)
	_append_section(lines, "CAPACITÉS ET RESSOURCES", resources)
	var characteristics: Array[String] = []
	_append_characteristics(characteristics, b, def, buildings, utilities, population, happiness, player_level, report, residents, level, commercial_result)
	_append_section(lines, "CARACTÉRISTIQUES", characteristics)
	var economy: Array[String] = []
	_append_economy(economy, b, def, utilities, population, residents, commercial_result, fiscal_system)
	_append_section(lines, "ÉCONOMIE ET ENTRETIEN", economy)
	return "\n".join(lines)


static func _append_section(lines: Array[String], title: String, section: Array[String]) -> void:
	if section.is_empty():
		return
	if not lines.is_empty():
		lines.append("")
	lines.append(title)
	lines.append_array(section)


static func _utility_description(def: Dictionary, kind: String) -> String:
	if def.has("description"):
		return str(def["description"])
	if bool(def.get("population_tax", false)):
		return "Perçoit la taxe fiscale de la population et donne accès au tableau de bord municipal."
	if bool(def.get("collective_residence", false)):
		return "Accueille plusieurs appartements et répartit les habitants selon la capacité réelle."
	var category := str(def.get("cat", ""))
	if category == "habitation":
		return "Logement individuel ; les habitants consomment les ressources et génèrent les recettes fiscales prévues."
	if category in ["proximite", "commercial", "entreprise", "usine"]:
		return "Activité productive ; génère des revenus à chaque cycle selon son niveau et consomme les ressources définies."
	if bool(def.get("utility", false)):
		var group := str(def.get("group", ""))
		return "Infrastructure de %s ; sa production ou son approvisionnement alimente le réseau municipal." % Utilities.RESOURCE_NAMES.get(group, group)
	if category == "services_publics":
		var group := str(def.get("public_group", Utilities.category_for_building(kind, def)))
		return "Service public de %s ; sa capacité contribue à couvrir les besoins de la population." % Utilities.SERVICE_NAMES.get(group, group)
	if category in ["commodites", "service"]:
		return "Aménagement urbain ou paysager ; apporte une fonction décorative ou d'entretien selon ses données."
	if category == "voirie":
		return "Élément de voirie ; assure les raccords et la circulation du réseau."
	if category == "gouvernement":
		return "Bâtiment municipal ; centralise la consultation de la ville."
	return "Bâtiment urbain ; ses fonctions sont définies par ses caractéristiques réelles."


static func _state_text(b: Dictionary, def: Dictionary, buildings: Dictionary, utilities, population: int, player_level: int, current_minute: float, report: Dictionary, residents: float) -> String:
	if not Construction.is_operational(b, current_minute):
		return "EN CONSTRUCTION"
	var category := str(def.get("cat", ""))
	if category == "habitation":
		if residents <= 0.01:
			return "EN ATTENTE D'HABITANTS"
		return "OCCUPÉ"
	if Commercial.is_commercial(def) and str(b.get("revenue_owner", "private")) != "municipal" and float(b.get("pending_private_expenses", 0.0)) > 0.0:
		return "COMPTE PRIVÉ À RÉGULER"
	if int(b.get("pending", 0)) > 0:
		return "REVENUS À COLLECTER"
	var service_category := Utilities.category_for_building(str(b.get("type", "")), def)
	var coverage_map: Dictionary = report.get("coverage", {})
	var coverage: Dictionary = coverage_map.get(service_category, {})
	if not coverage.is_empty() and bool(coverage.get("active", false)) and float(coverage.get("deficit", 0.0)) > 0.01:
		return "CAPACITÉ LIMITÉE"
	return "ACTIF"


static func _append_resources(lines: Array[String], cell: Vector2i, b: Dictionary, def: Dictionary, buildings: Dictionary, utilities, population: int, player_level: int, report: Dictionary, residents: float) -> void:
	var kind := str(b.get("type", ""))
	var level := clampi(int(b.get("level", 1)), 1, 10)
	if bool(def.get("utility", false)):
		var group := str(def.get("group", ""))
		var unit := str(Utilities.RESOURCE_UNITS.get(group, ""))
		if float(def.get("production", 0.0)) > 0.0:
			lines.append("Production maximale : %.2f %s/jour" % [float(def["production"]), unit])
		if float(def.get("supply", 0.0)) > 0.0:
			lines.append("Approvisionnement : %.2f %s/jour" % [float(def["supply"]), unit])
		if float(def.get("distribution", 0.0)) > 0.0:
			lines.append("Distribution : %.2f %s/jour" % [float(def["distribution"]), unit])
		if float(def.get("storage", 0.0)) > 0.0:
			lines.append("Capacité de stockage de cet objet : %.2f %s" % [float(def["storage"]), unit])
		var current_available := float(utilities.available.get(group, 0.0))
		lines.append("Quantité municipale disponible : %.2f %s" % [current_available, unit])
		var imported_available := float(utilities.imported_available.get(group, 0.0))
		if imported_available > 0.01:
			lines.append("Dont stock importé : %.2f %s (déjà payé)" % [imported_available, unit])
		var storage_map: Dictionary = report.get("storage", {})
		var storage_capacity := float(storage_map.get(group, 0.0))
		lines.append("Capacité de stockage municipale : %.2f %s" % [storage_capacity, unit])
		if storage_capacity > 0.0:
			lines.append("Remplissage municipal : %.0f %%" % (clampf(current_available / storage_capacity * 100.0, 0.0, 100.0)))
		if float(def.get("efficiency", 1.0)) > 0.0:
			lines.append("Efficacité : %.0f %%" % (float(def["efficiency"]) * 100.0))
	var use: Dictionary = Utilities.building_consumption(kind, def, level, residents, player_level >= Utilities.GAS_LEVEL)
	if not use.is_empty():
		lines.append("Consommation de cet objet :")
		for resource in Utilities.RESOURCE_KEYS:
			if use.has(resource):
				lines.append("• %s : %.2f %s/jour" % [Utilities.RESOURCE_NAMES[resource], float(use[resource]), Utilities.RESOURCE_UNITS[resource]])
	var service_category := Utilities.category_for_building(kind, def)
	var coverage_map: Dictionary = report.get("coverage", {})
	var coverage: Dictionary = coverage_map.get(service_category, {})
	if not coverage.is_empty() and bool(coverage.get("active", false)) and service_category in Utilities.RESOURCE_KEYS:
		var unit := str(coverage.get("unit", Utilities.SERVICE_UNITS.get(service_category, "")))
		lines.append("Réseau municipal : %.2f / %.2f %s/jour" % [float(coverage.get("capacity", 0.0)), float(coverage.get("need", 0.0)), unit])
		lines.append("Déficit du réseau : %.2f %s/jour" % [float(coverage.get("deficit", 0.0)), unit])


static func _append_characteristics(lines: Array[String], b: Dictionary, def: Dictionary, buildings: Dictionary, utilities, population: int, happiness: int, player_level: int, report: Dictionary, residents: float, level: int, commercial_result: Dictionary = {}) -> void:
	var kind := str(b.get("type", ""))
	var category := str(def.get("cat", ""))
	if category == "habitation":
		var maximum := Population.residential_capacity_for_display(def, level)
		if bool(def.get("collective_residence", false)):
			lines.append("Architecture : %d étages - %d appartements" % [int(def.get("floors", 0)), int(def.get("apartments", 0))])
		lines.append("Capacité maximale : %d habitants" % maximum)
		lines.append("Habitants installés : %.0f / %d (%.0f %%)" % [residents, maximum, residents / float(maxi(1, maximum)) * 100.0])
		lines.append("Bonheur municipal : %d %%" % happiness)
	elif category in ["proximite", "commercial", "entreprise", "usine"] or def.get("commercial", false):
		if float(def.get("time", 0.0)) > 0.0:
			lines.append("Cycle de production : %s de jeu" % Construction.format_minutes(float(def["time"]) * Construction.GAME_MINUTES_PER_REAL_SECOND))
			if not commercial_result.is_empty():
				lines.append("Clients estimés : %.1f / cycle" % float(commercial_result["customers"]))
				lines.append("Recette de référence : %s / cycle" % Economy.format_money(int(commercial_result["revenue"])))
		if bool(def.get("random", false)):
			lines.append("Recette variable selon la fréquentation et le cycle")
	var service_category := Utilities.category_for_building(kind, def)
	if service_category in ["pompiers", "police", "sante", "education"]:
		var own_coverage := Utilities.coverage_for_kind(kind)
		if own_coverage > 0.0:
			lines.append("Capacité de ce bâtiment : %.2f unités" % own_coverage)
		var coverage_map: Dictionary = report.get("coverage", {})
		var coverage: Dictionary = coverage_map.get(service_category, {})
		if not coverage.is_empty() and bool(coverage.get("active", false)):
			var covered_population := mini(population, int(floor(float(coverage.get("capacity", 0.0)) * 100.0)))
			lines.append("Population couverte : %d - non couverte : %d" % [covered_population, maxi(0, population - covered_population)])
			lines.append("Couverture municipale : %.0f %%" % (float(coverage.get("ratio", 0.0)) * 100.0))
			lines.append("Déficit de service : %.2f unités" % float(coverage.get("deficit", 0.0)))
	elif category in ["commodites", "service"]:
		lines.append("Aménagement sans revenu commercial direct")
	elif category == "voirie":
		lines.append("Raccordement au réseau de voirie")
		if bool(b.get("bridge", false)):
			lines.append("Pont routier au-dessus de la rivière")
	elif category == "gouvernement":
		lines.append("Population : %d - Bonheur : %d %%" % [population, happiness])
		lines.append("Charges journalières municipales : %s" % Economy.format_exact(float(report.get("total_daily_cost", 0.0))))


static func _append_economy(lines: Array[String], b: Dictionary, def: Dictionary, utilities, population: int, residents: float, commercial_result: Dictionary = {}, fiscal_system = null) -> void:
	var kind := str(b.get("type", ""))
	var cost: Dictionary = Utilities.cost_for_building(kind, def)
	var private_commercial: bool = Commercial.is_commercial(def) and str(b.get("revenue_owner", "private")) != "municipal"
	var chargeable_resource_daily := float(commercial_result.get("local_resource_daily", 0.0)) if private_commercial else float(commercial_result.get("resource_daily", 0.0))
	if not commercial_result.is_empty():
		lines.append("Compte : %s" % ("PRIVÉ - hors trésorerie municipale" if private_commercial else "MUNICIPAL"))
		lines.append("Charges journalières : %s/jour" % Economy.format_exact(float(commercial_result["fixed_daily"]) + chargeable_resource_daily))
		lines.append("Salaires : %s - Fonctionnement : %s" % [Economy.format_exact(float(cost["personnel"])), Economy.format_exact(float(cost["operating"]))])
		lines.append("Entretien : %s - Équipements : %s" % [Economy.format_exact(float(cost["maintenance"])), Economy.format_exact(float(cost["equipment"]))])
		lines.append("Clients estimés : %.1f / cycle" % float(commercial_result["customers"]))
		lines.append("Chiffre d'affaires : %s / cycle" % Economy.format_exact(float(commercial_result["revenue"])))
		lines.append("Recette %s : %s / cycle" % ["de référence" if bool(def.get("random", false)) else "actuelle", Economy.format_money(int(commercial_result["revenue"]))])
		lines.append("Coût des marchandises : %s / cycle" % Economy.format_exact(float(commercial_result["goods_cost"])))
		lines.append("Marge brute : %s / cycle (%.1f %%)" % [Economy.format_exact(float(commercial_result["gross_margin_cycle"])), float(commercial_result["gross_margin_rate"]) * 100.0])
		lines.append("Marge d'exploitation : %s / cycle" % Economy.format_exact(float(commercial_result["operating_margin_cycle"])))
		lines.append("Charges de ressources : %s/jour" % Economy.format_exact(float(commercial_result["resource_daily"])))
		if private_commercial:
			lines.append("Dont ressources locales facturées : %s/jour" % Economy.format_exact(float(commercial_result["local_resource_daily"])))
			lines.append("Dont importations déjà payées, exclues du net privé : %s/jour" % Economy.format_exact(float(commercial_result["imported_resource_daily"])))
		else:
			lines.append("Dont importations dans le traitement municipal legacy : %s/jour" % Economy.format_exact(float(commercial_result["imported_resource_daily"])))
		for resource in Utilities.RESOURCE_KEYS:
			var resource_cost: Dictionary = commercial_result["resource_costs"][resource]
			if float(resource_cost["quantity"]) <= 0.0:
				continue
			lines.append("• %s : %s%s" % [Utilities.RESOURCE_NAMES[resource], Economy.format_exact(float(resource_cost["total"])), " dont importé déjà payé" if float(resource_cost["imported"]) > 0.01 else ""])
		lines.append("Bénéfice net estimé %s (avant impôt) : %s / cycle" % ["privé" if private_commercial else "municipal", Economy.format_exact(float(commercial_result["net_cycle"]))])
		lines.append("Bénéfice net par jour (avant impôt) : %s" % Economy.format_exact(float(commercial_result["daily_net"])))
	else:
		if float(cost.get("total", 0.0)) > 0.0:
			lines.append("Charges journalières : %s/jour" % Economy.format_exact(float(cost["total"])))
			lines.append("Fonctionnement : %s - Entretien : %s" % [Economy.format_exact(float(cost["operating"])), Economy.format_exact(float(cost["maintenance"]))])
			lines.append("Personnel : %s - Équipements : %s" % [Economy.format_exact(float(cost["personnel"])), Economy.format_exact(float(cost["equipment"]))])
		var income := _current_income(def, b, population, residents, fiscal_system)
		if income > 0 and float(def.get("time", 0.0)) > 0.0:
			lines.append("Recette actuelle : %s / cycle" % Economy.format_money(income))
			var cycle_minutes := float(def["time"]) * Construction.GAME_MINUTES_PER_REAL_SECOND
			var net_cycle := float(income) - float(cost.get("total", 0.0)) * cycle_minutes / 1440.0
			lines.append("Bénéfice net estimé : %s / cycle" % Economy.format_exact(net_cycle))
	var pending := int(b.get("pending", 0))
	var pending_expenses := float(b.get("pending_private_expenses", 0.0))
	if pending > 0 or (private_commercial and pending_expenses > 0.0):
		if private_commercial:
			lines.append("Revenu privé brut en attente : %s" % Economy.format_money(pending))
			lines.append("Dépenses privées en attente : %s" % Economy.format_exact(pending_expenses))
		elif str(def.get("cat", "")) == "habitation":
			lines.append("Recettes fiscales en attente : %s" % Economy.format_money(pending))
		else:
			lines.append("Revenus municipaux en attente de collecte : %s" % Economy.format_money(pending))


static func _current_income(def: Dictionary, b: Dictionary, population: int, residents: float, fiscal_system = null) -> int:
	if bool(def.get("population_tax", false)):
		if fiscal_system != null:
			return fiscal_system.residential_tax(population)
		return population * Economy.POP_TAX_PER_HABITANT
	if bool(def.get("collective_residence", false)):
		return int(residents * Economy.POP_TAX_PER_HABITANT)
	return int(def.get("income", 0)) * clampi(int(b.get("level", 1)), 1, 10)


static func _format_seconds(seconds_value: float) -> String:
	var total := maxi(0, int(ceil(seconds_value)))
	if total >= 60:
		return "%d min %02d s" % [total / 60, total % 60]
	return "%d s" % total
