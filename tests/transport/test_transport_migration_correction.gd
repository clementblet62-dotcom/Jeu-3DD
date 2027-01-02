extends SceneTree

var game
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)

func complete_building(cell: Vector2i) -> void:
	if not game.buildings.has(cell):
		return
	var b: Dictionary = game.buildings[cell]
	b["construction_complete"] = true
	b["construction_duration"] = 0.0
	b["construction_notified"] = true
	game._set_construction_site_visual(b, false)

func find_free(kind: String) -> Vector2i:
	var def: Dictionary = game.DEFS[kind]
	for radius in range(0, 100):
		for dx in range(-radius, radius + 1):
			for dz in range(-radius, radius + 1):
				if maxi(absi(dx), absi(dz)) != radius:
					continue
				var cell := Vector2i(250, 250) + Vector2i(dx, dz)
				if not game._load_cells_are_free(cell, def, 0, kind):
					continue
				if game.island.nature_near(game._building_center(cell, def, 0), game._building_radius(def)):
					continue
				return cell
	return Vector2i(-1, -1)

func find_road_start() -> Vector2i:
	var def: Dictionary = game.DEFS["route"]
	for radius in range(0, 100):
		for dx in range(-radius, radius + 1):
			for dz in range(-radius, radius + 1):
				if maxi(absi(dx), absi(dz)) != radius:
					continue
				var start := Vector2i(250, 250) + Vector2i(dx, dz)
				var valid := true
				for index in [0, 2, 4]:
					if not game._load_cells_are_free(start + Vector2i(index, 0), def, 0, "route"):
						valid = false
				if valid and not game.island.nature_near(game._building_center(start, def, 0), game._building_radius(def)):
					return start
	return Vector2i(-1, -1)

func find_stop_near(kind: String, road_cell: Vector2i) -> Vector2i:
	var def: Dictionary = game.DEFS[kind]
	for radius in range(1, 6):
		for dx in range(-radius, radius + 1):
			for dz in range(-radius, radius + 1):
				if maxi(absi(dx), absi(dz)) != radius:
					continue
				var cell := road_cell + Vector2i(dx, dz)
				if not game._load_cells_are_free(cell, def, 0, kind):
					continue
				if game._transport_stop_road_connection(cell, def, 0).is_empty():
					continue
				return cell
	return Vector2i(-1, -1)

func place(kind: String, cell: Vector2i) -> bool:
	game.mode = kind
	game.build_rotation = 0
	game.build_rotation_manual = false
	var result: bool = game._place_building_at_cell(cell, true, false)
	if result:
		complete_building(cell)
	return result

func shifted_cell(value: Variant, delta: int) -> Variant:
	if value is Array and value.size() >= 2:
		var x := int(value[0])
		var y := int(value[1])
		if x >= 0 and y >= 0:
			return [x + delta, y + delta]
	return value

func migrate_saved_map(parsed: Dictionary, old_size: int) -> Dictionary:
	var result: Dictionary = parsed.duplicate(true)
	var delta := int(round((old_size - 500) / 2.0))
	result["map_cells"] = old_size
	for entry in result.get("buildings", []):
		entry["x"] = int(entry.get("x", 0)) + delta
		entry["y"] = int(entry.get("y", 0)) + delta
	var transport: Dictionary = result.get("transport", {})
	for collection_name in ["stops", "depots"]:
		var collection: Dictionary = transport.get(collection_name, {})
		for id in collection:
			var item: Dictionary = collection[id]
			item["cell"] = shifted_cell(item.get("cell", null), delta)
			if collection_name == "stops":
				item["road_cell"] = shifted_cell(item.get("road_cell", null), delta)
	for id in transport.get("lines", {}):
		var line: Dictionary = transport["lines"][id]
		var route: Array = []
		for cell in line.get("route", []):
			route.append(shifted_cell(cell, delta))
		line["route"] = route
	return result

func write_save(parsed: Dictionary) -> void:
	var file := FileAccess.open(game.SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(parsed))
	file.close()

func read_save() -> Dictionary:
	var file := FileAccess.open(game.SAVE_PATH, FileAccess.READ)
	var parsed: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	return parsed

func transport_json() -> String:
	return JSON.stringify(game.transport_system.to_dict())

func _run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.level = 100
	game.argent = 100000000

	var depot_cell := find_free("bus_depot")
	check_value(depot_cell.x >= 0 and place("bus_depot", depot_cell), "construction dépôt")
	var road_start := find_road_start()
	check_value(road_start.x >= 0, "emplacement routes")
	var road_cells: Array = []
	for index in [0, 2, 4]:
		var road_cell := road_start + Vector2i(index, 0)
		check_value(place("route", road_cell), "construction route %d" % index)
		road_cells.append(road_cell)
	var stop_a := find_stop_near("bus_stop_pole", road_cells[0])
	var stop_b := find_stop_near("bus_stop_shelter", road_cells[2])
	check_value(stop_a.x >= 0 and place("bus_stop_pole", stop_a), "construction arrêt poteau")
	check_value(stop_b.x >= 0 and place("bus_stop_shelter", stop_b), "construction abribus")
	game._transport_sync(true)
	check_value(game.transport_system.stops.size() == 2 and game.transport_system.depots.size() == 1, "réseau initial complet")
	game._transport_buy_bus("urban")
	var bus_id := str(game.transport_system.buses.keys()[0])
	var line: Dictionary = game.transport_system.create_line()
	var line_id := str(line["id"])
	var stop_a_id: String = game.transport_system.stop_id_for_cell(stop_a)
	var stop_b_id: String = game.transport_system.stop_id_for_cell(stop_b)
	game.transport_system.add_stop_to_line(line_id, stop_a_id)
	game.transport_system.add_stop_to_line(line_id, stop_b_id)
	game.transport_system.assign_bus(line_id, bus_id)
	game.transport_system.set_line_frequency(line_id, 15.0)
	game.transport_system.stats["ticket_revenue"] = 1234.5
	game.transport_system.stats["passengers_today"] = 7
	game.transport_system.lines[line_id]["rotations"] = 4
	game.transport_system.lines[line_id]["passengers"] = 9
	game.transport_system.buses[bus_id]["passengers"] = 3
	game.transport_system.buses[bus_id]["destinations"] = {stop_b_id: 2}
	game.transport_system.stops[stop_a_id]["waiting"] = 5
	game.transport_system.stops[stop_a_id]["total_passengers"] = 11
	game._transport_changed()
	check_value(bool(game.transport_system.lines[line_id]["route_valid"]), "itinéraire initial valide")
	var expected_stop_a_cell: Vector2i = game.transport_system.stops[stop_a_id]["cell"]
	var expected_stop_b_cell: Vector2i = game.transport_system.stops[stop_b_id]["cell"]
	var expected_depot_cell: Vector2i = game.transport_system.depots.values()[0]["cell"]
	var expected_stop_order: Array = game.transport_system.lines[line_id]["stops"].duplicate()
	var expected_route: Array = game.transport_system.lines[line_id]["route"].duplicate()
	game.save_game()
	var valid_parsed := read_save()
	var migrated := migrate_saved_map(valid_parsed, 125)
	for entry in migrated["buildings"]:
		entry.erase("transport_id")
	write_save(migrated)
	game.load_game()
	await process_frame
	check_value(game.transport_system.stops.size() == 2, "deux arrêts après migration, sans doublon")
	check_value(game.transport_system.depots.size() == 1, "dépôt après migration")
	check_value(game.transport_system.buses.size() == 1 and game.transport_system.buses.has(bus_id), "bus et identifiant conservés")
	check_value(game.transport_system.lines.size() == 1 and game.transport_system.lines.has(line_id), "ligne et identifiant conservés")
	check_value(game.transport_system.stops.has(stop_a_id) and game.transport_system.stops.has(stop_b_id), "identifiants arrêts récupérés sans transport_id")
	check_value(game.transport_system.stops[stop_a_id]["cell"] == expected_stop_a_cell and game.transport_system.stops[stop_b_id]["cell"] == expected_stop_b_cell, "coordonnées arrêts migrées")
	check_value(game.transport_system.depots.values()[0]["cell"] == expected_depot_cell, "coordonnée dépôt migrée")
	check_value(game.transport_system.lines[line_id]["stops"] == expected_stop_order, "ordre des arrêts conservé")
	check_value(is_equal_approx(float(game.transport_system.lines[line_id]["frequency"]), 15.0), "fréquence conservée")
	check_value(is_equal_approx(float(game.transport_system.stats["ticket_revenue"]), 1234.5) and int(game.transport_system.stats["passengers_today"]) == 7, "statistiques financières conservées")
	check_value(int(game.transport_system.lines[line_id]["rotations"]) == 4 and int(game.transport_system.lines[line_id]["passengers"]) == 9, "statistiques ligne conservées")
	check_value(str(game.transport_system.buses[bus_id]["model"]) == "urban" and str(game.transport_system.buses[bus_id]["line_id"]) == line_id, "type et affectation bus conservés")
	check_value(int(game.transport_system.buses[bus_id]["passengers"]) == 3 and int(game.transport_system.buses[bus_id]["destinations"][stop_b_id]) == 2, "passagers et destinations conservés")
	check_value(int(game.transport_system.stops[stop_a_id]["waiting"]) == 5 and int(game.transport_system.stops[stop_a_id]["total_passengers"]) == 11, "données passagers arrêt conservées")
	check_value(bool(game.transport_system.lines[line_id]["route_valid"]) and game.transport_system.lines[line_id]["route"] == expected_route, "itinéraire recalculé après migration")
	for cell in game.buildings:
		var b: Dictionary = game.buildings[cell]
		if not str(game.DEFS[b["type"]].get("transport_role", "")).is_empty():
			check_value(not str(b.get("transport_id", "")).is_empty(), "identifiant bâtiment transport récupéré")
	var first_load_json := transport_json()
	game.load_game()
	await process_frame
	check_value(transport_json() == first_load_json, "migrations successives idempotentes")
	check_value(game.transport_system.stops.size() == 2 and game.transport_system.lines[line_id]["stops"].size() == 2, "aucun doublon après second chargement")

	var outside := valid_parsed.duplicate(true)
	outside = migrate_saved_map(outside, 750)
	var forced_stop_entry: Dictionary = {}
	for entry in outside["buildings"]:
		if str(entry.get("type", "")) == "bus_stop_pole":
			forced_stop_entry = entry
			break
	check_value(not forced_stop_entry.is_empty(), "arrêt ciblé pour repositionnement")
	if not forced_stop_entry.is_empty():
		forced_stop_entry["x"] = 120
		forced_stop_entry["y"] = 120
	write_save(outside)
	game.load_game()
	await process_frame
	check_value(game.transport_system.lines.has(line_id), "ligne conservée après repositionnement hors carte")
	check_value(game.transport_system.stops.size() == 2 and game.transport_system.stops.has(stop_a_id) and game.transport_system.stops.has(stop_b_id), "arrêts conservés après repositionnement")
	check_value(game.transport_system.lines[line_id]["stops"].has(stop_a_id) and game.transport_system.lines[line_id]["stops"].has(stop_b_id), "liaisons ligne conservées après repositionnement")
	var relocated_cell := Vector2i(-1, -1)
	for cell in game.buildings:
		var b: Dictionary = game.buildings[cell]
		if str(b.get("transport_id", "")) == stop_a_id:
			relocated_cell = cell
			break
	check_value(relocated_cell.x >= 0, "bâtiment transport repositionné dans la carte")
	if relocated_cell.x >= 0:
		check_value(game.transport_system.stops[stop_a_id]["cell"] == relocated_cell, "arrêt synchronisé avec bâtiment repositionné")
	var outside_first_json := transport_json()
	game.load_game()
	await process_frame
	check_value(transport_json() == outside_first_json, "repositionnement idempotent")
	check_value(game.transport_system.stops.size() == 2 and game.transport_system.lines[line_id]["stops"].size() == 2, "aucun doublon après repositionnement répété")
	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("TRANSPORT_MIGRATION_CORRECTION_TESTS_OK")
		quit(0)
	else:
		printerr("TRANSPORT_MIGRATION_CORRECTION_TESTS_FAILED: %d" % failures.size())
		quit(1)
