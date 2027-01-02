extends SceneTree

const SaveManager = preload("res://scripts/save_manager.gd")
const TEST_PATH := "user://save-security-test.json"

var manager
var game
var failures: Array[String] = []


func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)


func _initialize() -> void:
	call_deferred("_run")


func remove_path(path: String) -> void:
	if FileAccess.file_exists(path) or DirAccess.dir_exists_absolute(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func cleanup(path: String) -> void:
	for suffix in ["", ".tmp", ".bak"]:
		remove_path(path + suffix)


func write_raw(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		check_value(false, "préparation du fichier " + path)
		return
	file.store_string(text)
	file.close()


func read_raw(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return ""
	var text := file.get_as_text()
	file.close()
	return text


func _run() -> void:
	cleanup(TEST_PATH)
	manager = SaveManager.new()
	var legacy := {"save_version": 1, "argent": 1234, "map_cells": 125, "rivers": []}
	check_value(manager.write_json(TEST_PATH, legacy), "écriture initiale valide")
	var result: Dictionary = manager.read_json(TEST_PATH)
	check_value(bool(result["ok"]), "sauvegarde valide relue")
	check_value(int(result["data"].get("argent", 0)) == 1234, "contenu initial conservé")
	check_value(int(result["data"].get("save_version", 0)) == 1, "ancienne version lisible")
	check_value(not FileAccess.file_exists(TEST_PATH + ".tmp"), "fichier temporaire absent après validation")
	var current := {"save_version": 2, "argent": 5678, "map_cells": 500, "rivers": []}
	check_value(manager.write_json(TEST_PATH, current), "remplacement valide")
	result = manager.read_json(TEST_PATH)
	check_value(bool(result["ok"]) and int(result["data"].get("argent", 0)) == 5678, "nouveau contenu après remplacement")
	write_raw(TEST_PATH, "{json corrompu")
	result = manager.read_json(TEST_PATH)
	check_value(not bool(result["ok"]) and str(result["error"]).contains("JSON"), "JSON corrompu détecté")
	cleanup(TEST_PATH)
	result = manager.read_json(TEST_PATH)
	check_value(not bool(result["exists"]) and not bool(result["ok"]), "fichier absent géré")
	check_value(DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_PATH)) == OK, "dossier de test pour erreur de lecture")
	result = manager.read_json(TEST_PATH)
	check_value(bool(result["exists"]) and not bool(result["ok"]) and not str(result["error"]).is_empty(), "erreur de lecture signalée")
	remove_path(TEST_PATH)
	write_raw(TEST_PATH, JSON.stringify(legacy))
	result = manager.read_json(TEST_PATH)
	check_value(bool(result["ok"]) and int(result["data"].get("save_version", 0)) == 1, "ancienne sauvegarde conservée lisible")
	var old_text := read_raw(TEST_PATH)
	var temp_path := TEST_PATH + ".tmp"
	remove_path(temp_path)
	check_value(DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(temp_path)) == OK, "blocage temporaire pour échec d'écriture")
	var replacement := {"save_version": 2, "argent": 9999, "map_cells": 500, "rivers": []}
	check_value(not manager.write_json(TEST_PATH, replacement), "échec d'écriture détecté")
	check_value(not manager.last_error.is_empty(), "erreur d'écriture exposée")
	check_value(read_raw(TEST_PATH) == old_text, "ancienne sauvegarde conservée après échec")
	remove_path(temp_path)
	check_value(manager.write_json(TEST_PATH, replacement), "écriture possible après suppression du blocage")
	result = manager.read_json(TEST_PATH)
	check_value(bool(result["ok"]) and int(result["data"].get("argent", 0)) == 9999, "nouvelle sauvegarde valide après échec")
	cleanup(TEST_PATH)
	cleanup("user://sauvegarde.json")
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.argent = 4242
	write_raw(game.SAVE_PATH, "{json corrompu")
	game.load_game()
	check_value(not game.last_load_error.is_empty() and game.last_load_error.contains("JSON"), "JSON corrompu signalé par le jeu")
	check_value(game.argent == 4242, "état courant conservé après JSON invalide")
	game.save_game()
	check_value(game.last_save_error.is_empty(), "sauvegarde du jeu valide après erreur")
	var file := FileAccess.open(game.SAVE_PATH, FileAccess.READ)
	var parsed: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	parsed["save_version"] = 1
	write_raw(game.SAVE_PATH, JSON.stringify(parsed))
	game.argent = 1
	game.load_game()
	check_value(game.last_load_error.is_empty(), "ancienne version chargée sans erreur")
	check_value(game.argent == 4242, "solde de l'ancienne version conservé")
	cleanup(game.SAVE_PATH)
	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("SAVE_MANAGER_TESTS_OK")
		quit(0)
	else:
		printerr("SAVE_MANAGER_TESTS_FAILED: %d" % failures.size())
		quit(1)
