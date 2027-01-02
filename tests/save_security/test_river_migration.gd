extends SceneTree

var game
var failures: Array[String] = []


func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)


func _initialize() -> void:
	call_deferred("_run")


func cell_keys(values: Array) -> Array:
	var keys: Array = []
	for value in values:
		var cell := Vector2i.ZERO
		if typeof(value) == TYPE_VECTOR2I:
			cell = value
		elif value is Array and value.size() >= 2:
			cell = Vector2i(int(value[0]), int(value[1]))
		else:
			continue
		keys.append("%d:%d" % [cell.x, cell.y])
	keys.sort()
	return keys


func find_river_cell() -> Vector2i:
	var def: Dictionary = game.DEFS["riviere"]
	for radius in range(0, 100):
		for dx in range(-radius, radius + 1):
			for dz in range(-radius, radius + 1):
				if maxi(absi(dx), absi(dz)) != radius:
					continue
				var cell := Vector2i(250, 250) + Vector2i(dx, dz)
				if not game._load_cells_are_free(cell, def, 0, "riviere"):
					continue
				var valid := true
				for c in game._building_cells(cell, def, 0):
					var point: Vector3 = game.build_cell_center(c)
					if not game.island.is_constructible_at(point.x, point.z) or game.island.is_river_at(point.x, point.z) or game.island.is_mountain_at(point.x, point.z):
						valid = false
						break
				if valid and not game.island.nature_near(game._building_center(cell, def, 0), game._building_radius(def)):
					return cell
	return Vector2i(-1, -1)


func write_raw(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		check_value(false, "écriture du fichier de test")
		return
	file.store_string(text)
	file.close()


func remove_path(path: String) -> void:
	if FileAccess.file_exists(path) or DirAccess.dir_exists_absolute(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func cleanup_save() -> void:
	for suffix in ["", ".tmp", ".bak"]:
		remove_path(game.SAVE_PATH + suffix)


func check_restored_river(expected_primary: Vector2i, expected_keys: Array, expected_nature: Dictionary, label: String) -> void:
	check_value(game.rivers.size() == 1, label + ": une seule rivière")
	check_value(game.rivers.has(expected_primary), label + ": coordonnée principale compatible")
	if game.rivers.has(expected_primary):
		check_value(cell_keys(game.rivers[expected_primary]["cells"]) == expected_keys, label + ": cases conservées")
	check_value(game.river_cells.size() == expected_keys.size(), label + ": aucune case dupliquée")
	check_value(game.island.manual_river_originals.size() == expected_keys.size(), label + ": rivière manuelle réelle restaurée")
	check_value(JSON.stringify(game.island.get_nature_state()) == JSON.stringify(expected_nature), label + ": état naturel conservé")


func _run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	cleanup_save()
	var river_cell := find_river_cell()
	if river_cell.x < 0:
		check_value(false, "emplacement disponible pour la rivière")
		game.queue_free()
		quit(1)
		return
	game.build_rotation = 0
	if not game._place_river_at_cell(river_cell):
		check_value(false, "placement de la rivière manuelle")
		game.queue_free()
		quit(1)
		return
	for index in game.island.trees.size():
		if bool(game.island.trees[index]["alive"]):
			game.island.trees[index]["alive"] = false
			break
	var expected_nature: Dictionary = game.island.get_nature_state().duplicate(true)
	game.save_game()
	check_value(game.last_save_error.is_empty(), "sauvegarde avec rivière manuelle")
	var read_result: Dictionary = game.save_manager.read_json(game.SAVE_PATH)
	check_value(bool(read_result["ok"]), "sauvegarde avec rivière relue")
	if not bool(read_result["ok"]) or read_result["data"].get("rivers", []).size() != 1:
		check_value(false, "une rivière dans la sauvegarde")
		cleanup_save()
		game.queue_free()
		quit(1)
		return
	var saved: Dictionary = read_result["data"]
	var saved_entry: Dictionary = saved["rivers"][0]
	var expected_primary := Vector2i(int(saved_entry.get("x", 0)), int(saved_entry.get("y", 0)))
	var expected_keys := cell_keys(saved_entry.get("cells", []))
	game.load_game()
	await process_frame
	check_restored_river(expected_primary, expected_keys, expected_nature, "rechargement à carte identique")
	var delta := int(round((500 - 125) / 2.0))
	var migrated: Dictionary = saved.duplicate(true)
	migrated["map_cells"] = 125
	migrated["map_version"] = 1
	migrated["save_version"] = 1
	for entry in migrated.get("buildings", []):
		entry["x"] = int(entry.get("x", 0)) - delta
		entry["y"] = int(entry.get("y", 0)) - delta
	for entry in migrated.get("rivers", []):
		entry["x"] = int(entry.get("x", 0)) - delta
		entry["y"] = int(entry.get("y", 0)) - delta
		for pair in entry.get("cells", []):
			if pair is Array and pair.size() >= 2:
				pair[0] = int(pair[0]) - delta
				pair[1] = int(pair[1]) - delta
	migrated["rivers"].append(migrated["rivers"][0].duplicate(true))
	write_raw(game.SAVE_PATH, JSON.stringify(migrated))
	game.load_game()
	await process_frame
	check_restored_river(expected_primary, expected_keys, expected_nature, "migration avec doublon")
	game.load_game()
	await process_frame
	check_restored_river(expected_primary, expected_keys, expected_nature, "second rechargement idempotent")
	cleanup_save()
	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("RIVER_MIGRATION_TESTS_OK")
		quit(0)
	else:
		printerr("RIVER_MIGRATION_TESTS_FAILED: %d" % failures.size())
		quit(1)
