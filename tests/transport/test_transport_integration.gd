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


func _run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.level = 100
	game.argent = 100000000

	var depot_cell := find_free("bus_depot")
	check_value(depot_cell.x >= 0, "emplacement dépôt")
	if depot_cell.x >= 0:
		check_value(place("bus_depot", depot_cell), "construction dépôt")
	var road_start := find_road_start()
	check_value(road_start.x >= 0, "emplacement routes")
	var road_cells: Array = []
	if road_start.x >= 0:
		for index in [0, 2, 4]:
			var road_cell := road_start + Vector2i(index, 0)
			check_value(place("route", road_cell), "construction route %d" % index)
			road_cells.append(road_cell)
	var stop_a := Vector2i(-1, -1)
	var stop_b := Vector2i(-1, -1)
	if road_cells.size() == 3:
		stop_a = find_stop_near("bus_stop_pole", road_cells[0])
		stop_b = find_stop_near("bus_stop_shelter", road_cells[2])
	check_value(stop_a.x >= 0, "emplacement arrêt poteau")
	check_value(stop_b.x >= 0, "emplacement abribus")
	if stop_a.x >= 0:
		check_value(place("bus_stop_pole", stop_a), "construction arrêt poteau")
	if stop_b.x >= 0:
		check_value(place("bus_stop_shelter", stop_b), "construction abribus")
	game._transport_sync(true)
	check_value(game.transport_system.stops.size() == 2, "deux arrêts dans le réseau")
	check_value(game.transport_system.depots.size() == 1, "dépôt dans le réseau")

	if stop_a.x >= 0 and stop_b.x >= 0 and road_cells.size() == 3:
		game._transport_buy_bus("urban")
		check_value(game.transport_system.buses.size() == 1, "achat bus via interface")
		var bus_id := str(game.transport_system.buses.keys()[0])
		var line: Dictionary = game.transport_system.create_line()
		var line_id := str(line["id"])
		var stop_a_id: String = game.transport_system.stop_id_for_cell(stop_a)
		var stop_b_id: String = game.transport_system.stop_id_for_cell(stop_b)
		game.transport_system.add_stop_to_line(line_id, stop_a_id)
		game.transport_system.add_stop_to_line(line_id, stop_b_id)
		game.transport_system.assign_bus(line_id, bus_id)
		game._transport_changed()
		check_value(bool(game.transport_system.lines[line_id]["route_valid"]), "itinéraire ligne valide")
		if not bool(game.transport_system.lines[line_id]["route_valid"]):
			print("DEBUG graph=", game._transport_road_graph())
		var agent: Dictionary = game._transport_bus_agent(bus_id)
		check_value(not agent.is_empty(), "bus présent dans le trafic")
		if not agent.is_empty():
			agent["stop_timer"] = 0.0
			agent["speed"] = float(agent["cruise_speed"])
			var old_progress := float(agent["progress"])
			var old_index := int(agent["route_index"])
			game._update_bus(agent, 0.20)
			check_value(float(agent["progress"]) > old_progress or int(agent["route_index"]) != old_index, "circulation réelle du bus")
			game.transport_system.stops[stop_a_id]["waiting"] = 3
			var stop_index := int(game.transport_system.lines[line_id]["route_stop_indices"][stop_a_id])
			game._transport_bus_stop_at_index(agent, stop_index)
			check_value(int(game.transport_system.buses[bus_id]["passengers"]) > 0, "passagers à bord")
			game.transport_system.buses[bus_id]["destinations"] = {stop_b_id: 1}
			var money_before: int = game.argent
			var other_index := int(game.transport_system.lines[line_id]["route_stop_indices"][stop_b_id])
			game._transport_bus_stop_at_index(agent, other_index)
			check_value(game.argent > money_before, "ticket crédité au solde")
		game._open_bus_info(bus_id)
		check_value(game.build_info_panel.visible and game.build_info_details.text.contains("Capacité maximale"), "fiche bus blanche")
		game._close_build_info()
		game._open_placed_info(stop_a)
		check_value(game.build_info_panel.visible and game.build_info_details.text.contains("Lignes"), "fiche arrêt blanche")
		game._close_build_info()
		game._show_transport_panel()
		check_value(game.transport_panel.visible, "panneau TRANSPORTS")
		game._set_transport_tab("fleet")
		game._set_transport_tab("lines")
		game._set_transport_tab("demand")
		game._set_transport_tab("finance")
		game._hide_transport_panel()
		game.population = 100
		var pedestrian := {
			"pos": game._transport_stop_position(stop_a_id), "dir": Vector3.RIGHT,
			"speed": 1.0, "cruise_speed": 1.0, "is_car": false, "free_roam": true,
			"node": game._make_traffic_node(false, 0), "variant": 0, "state": "walk",
			"wait_timer": 0.0, "fall_timer": 0.0, "safe_timer": 0.0, "anim_time": 0.0,
			"remove": false, "destination": Vector3.ZERO, "has_destination": false
		}
		game.add_child(pedestrian["node"])
		game.traffic_agents.append(pedestrian)
		game.transport_system.stops[stop_a_id]["waiting"] = 3
		game._transport_sync_passenger_visuals()
		check_value(str(pedestrian.get("transport_stop_id", "")) == stop_a_id, "piéton affecté à l'arrêt")
		pedestrian["pos"] = game._transport_stop_position(stop_a_id)
		game._update_pedestrian(pedestrian, 0.1)
		check_value(str(pedestrian["state"]) == "bus_wait", "piéton en attente visuel")
		var bus_agent: Dictionary = game._transport_bus_agent(bus_id)
		var stop_index := int(game.transport_system.lines[line_id]["route_stop_indices"][stop_a_id])
		game._transport_bus_stop_at_index(bus_agent, stop_index)
		check_value(str(pedestrian["state"]) == "on_bus" and not pedestrian["node"].visible, "piéton masqué pendant le trajet")
		game.transport_system.buses[bus_id]["destinations"] = {stop_b_id: 1}
		var other_index := int(game.transport_system.lines[line_id]["route_stop_indices"][stop_b_id])
		game._transport_bus_stop_at_index(bus_agent, other_index)
		check_value(str(pedestrian["state"]) == "walk" and pedestrian["node"].visible, "piéton de retour visible à destination")
		game.save_game()
		game.load_game()
		await process_frame
		check_value(game.transport_system.buses.size() == 1, "flotte restaurée")
		check_value(game.transport_system.lines.size() == 1, "ligne restaurée")
		check_value(game.transport_system.stops.size() == 2, "arrêts restaurés")
		check_value(not game._transport_bus_agent(bus_id).is_empty(), "bus restauré dans le trafic")
		game._sell_building(road_cells[1])
		check_value(not bool(game.transport_system.lines[line_id]["active"]), "ligne suspendue après suppression route")

	if failures.is_empty():
		print("TRANSPORT_INTEGRATION_TESTS_OK")
		quit(0)
	else:
		printerr("TRANSPORT_INTEGRATION_TESTS_FAILED: %d" % failures.size())
		quit(1)
