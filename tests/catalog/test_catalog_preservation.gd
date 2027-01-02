extends SceneTree

const LEGACY_IDS := [
	"appart_banlieue_classique", "appart_banlieue_luxe", "appart_banlieue_moderne",
	"arbre_bambou", "arbre_bouleau", "arbre_cerisier", "arbre_chene", "arbre_if",
	"arbre_magnolia", "arbre_olivier", "arbre_palmier", "arbre_pin", "arbre_sapin",
	"assainissement", "bar", "boulangerie", "btp", "bureau", "centre_commercial",
	"college", "commerce", "commissariat", "eau", "ecole", "electricite",
	"fontaine_carre", "fontaine_cascade", "fontaine_luxe", "fontaine_moderne", "fontaine_ronde",
	"grand_appart_classique", "grand_appart_luxe", "grand_appart_moderne",
	"grande_maison_classique", "grande_maison_luxe", "grande_maison_moderne",
	"gratte_ciel_classique", "gratte_ciel_luxe", "gratte_ciel_moderne", "hopital", "parc",
	"parc_aventure", "parc_ecologique", "parc_fleuri", "parc_futuriste", "parc_japonais",
	"parc_medieval", "parc_romantique", "parc_sportif", "parc_zen",
	"petite_maison_luxe", "petite_maison_moderne", "pharmacie", "pompiers",
	"rocher_basalte", "rocher_calcaire", "rocher_granit", "rocher_porphyre", "rocher_schiste",
	"tech", "universite", "usine"
]

var failures: Array[String] = []


func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)


func collect_ids(value, result: Dictionary) -> void:
	if value is String:
		result[value] = true
	elif value is Array:
		for item in value:
			collect_ids(item, result)
	elif value is Dictionary:
		for item in value.values():
			collect_ids(item, result)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	check_value(LEGACY_IDS.size() == 62, "la classification contient bien 62 identifiants")
	check_value(game.DEFS.size() == 239, "le catalogue complet reste présent")
	var reachable := {}
	collect_ids(game.CATEGORIES, reachable)
	for id in LEGACY_IDS:
		check_value(game.DEFS.has(id), "identifiant legacy conservé : " + id)
		if game.DEFS.has(id):
			check_value(game.DEFS[id].has("name") and game.DEFS[id].has("cat"), "données legacy intactes : " + id)
		check_value(not reachable.has(id), "aucune réactivation automatique du menu : " + id)
	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("CATALOG_PRESERVATION_TESTS_OK")
		quit(0)
	else:
		printerr("CATALOG_PRESERVATION_TESTS_FAILED: %d" % failures.size())
		quit(1)
