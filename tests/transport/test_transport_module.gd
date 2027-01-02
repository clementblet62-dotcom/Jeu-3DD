extends SceneTree

const Content = preload("res://scripts/transport_content.gd")
const Graphics = preload("res://scripts/transport_graphics.gd")
const System = preload("res://scripts/transport_system.gd")

var failures: Array[String] = []


func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	for kind in ["bus_stop_pole", "bus_stop_shelter", "bus_depot"]:
		var model: Node3D = Graphics.make_building_model(kind, Content.BUILDING_DEFS[kind])
		check_value(model.get_child_count() > 5, "modèle 3D " + kind)
		model.free()
	for model_name in ["urban", "articulated", "electric"]:
		var bus_node: Node3D = Graphics.make_bus_model(model_name)
		check_value(bus_node.get_child_count() > 10, "véhicule 3D " + model_name)
		check_value(bus_node.has_meta("wheels"), "roues du bus " + model_name)
		bus_node.free()

	var system = System.new()
	var defs: Dictionary = {}
	for kind in Content.BUILDING_DEFS:
		defs[kind] = Content.BUILDING_DEFS[kind].duplicate(true)
	var buildings: Dictionary = {
		Vector2i(0, 0): {"type": "bus_stop_pole", "transport_id": "stop_a"},
		Vector2i(4, 0): {"type": "bus_stop_shelter", "transport_id": "stop_b"},
		Vector2i(8, 0): {"type": "bus_depot", "transport_id": "depot_a"}
	}
	system.sync_buildings(buildings, defs)
	check_value(system.stops.size() == 2, "deux arrêts synchronisés")
	check_value(system.depot_capacity() == 12, "capacité du dépôt")
	var purchase: Dictionary = system.add_bus("urban")
	check_value(bool(purchase.get("ok", false)), "achat d'un bus")
	var bus_id := str(purchase["bus"]["id"])
	var line: Dictionary = system.create_line()
	var line_id := str(line["id"])
	check_value(system.add_stop_to_line(line_id, "stop_a"), "ajout arrêt A")
	check_value(system.add_stop_to_line(line_id, "stop_b"), "ajout arrêt B")
	check_value(system.assign_bus(line_id, bus_id), "affectation du bus")

	var adjacency: Dictionary = {
		Vector2i(0, 0): [Vector2i(1, 0)],
		Vector2i(1, 0): [Vector2i(0, 0), Vector2i(2, 0)],
		Vector2i(2, 0): [Vector2i(1, 0)]
	}
	var stop_roads: Dictionary = {"stop_a": Vector2i(0, 0), "stop_b": Vector2i(2, 0)}
	var centers: Dictionary = {
		Vector2i(0, 0): Vector3(0, 0, 0), Vector2i(1, 0): Vector3(4, 0, 0),
		Vector2i(2, 0): Vector3(8, 0, 0)
	}
	var alerts: Array = system.build_routes(adjacency, stop_roads, centers)
	check_value(alerts.is_empty(), "itinéraire valide")
	check_value(bool(system.lines[line_id]["route_valid"]), "route valide calculée")
	check_value(is_equal_approx(float(system.lines[line_id]["route_distance"]), 16.0), "distance de rotation exacte")
	check_value(int(system.lines[line_id]["required_buses"]) >= 1, "bus recommandés par fréquence")

	system.update_demand(100, 0, 100.0)
	check_value(system.total_waiting() > 0, "demande de passagers")
	system.stops["stop_a"]["waiting"] = 5
	var exchange: Dictionary = system.board_and_alight(bus_id, "stop_a")
	check_value(int(exchange["boarded"]) > 0, "montée des passagers")
	system.buses[bus_id]["destinations"] = {"stop_b": 1}
	exchange = system.board_and_alight(bus_id, "stop_b")
	check_value(int(exchange["alighted"]) == 1, "descente des passagers")
	check_value(is_equal_approx(float(exchange["revenue"]), float(Content.TICK_FARE)), "recette du ticket")
	system.complete_rotation(bus_id, 16.0)
	check_value(int(system.buses[bus_id]["rotations"]) == 1, "rotation du bus")
	check_value(float(system.finance()["revenue"]) > 0.0, "finances du réseau")

	var saved: Dictionary = system.to_dict()
	var json_text := JSON.stringify(saved)
	var parsed = JSON.parse_string(json_text)
	check_value(parsed is Dictionary, "sérialisation JSON")
	var restored = System.new()
	restored.from_dict(parsed)
	check_value(restored.stops.size() == 2 and restored.buses.size() == 1, "restauration flotte et arrêts")
	check_value(restored.lines.has(line_id), "restauration ligne")

	var broken: Dictionary = adjacency.duplicate(true)
	broken.erase(Vector2i(1, 0))
	var broken_alerts: Array = restored.build_routes(broken, stop_roads, centers)
	check_value(not broken_alerts.is_empty(), "alerte route supprimée")
	check_value(not bool(restored.lines[line_id]["active"]), "suspension après route supprimée")

	if failures.is_empty():
		print("TRANSPORT_MODULE_TESTS_OK")
		quit(0)
	else:
		printerr("TRANSPORT_MODULE_TESTS_FAILED: %d" % failures.size())
		quit(1)
