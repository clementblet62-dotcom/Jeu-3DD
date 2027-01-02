extends RefCounted

const Content = preload("res://scripts/transport_content.gd")

var stops: Dictionary = {}
var depots: Dictionary = {}
var buses: Dictionary = {}
var lines: Dictionary = {}
var stats: Dictionary = {}
var next_stop_number := 1
var next_line_number := 1
var next_bus_number := 1
var demand_accumulator := 0.0


func _init() -> void:
	reset()


func reset() -> void:
	stops.clear()
	depots.clear()
	buses.clear()
	lines.clear()
	stats = {
		"ticket_revenue": 0.0, "passengers_today": 0, "distance_today": 0.0,
		"rotations_today": 0, "last_day": 1, "previous_day_result": 0.0
	}
	next_stop_number = 1
	next_line_number = 1
	next_bus_number = 1
	demand_accumulator = 0.0


func sync_buildings(buildings: Dictionary, defs: Dictionary) -> void:
	var seen_stops: Dictionary = {}
	var seen_depots: Dictionary = {}
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		var kind := str(b.get("type", ""))
		if not defs.has(kind):
			continue
		var def: Dictionary = defs[kind]
		if b.has("construction_complete") and not bool(b["construction_complete"]):
			continue
		var role := str(def.get("transport_role", ""))
		if role.is_empty():
			continue
		var id := str(b.get("transport_id", ""))
		if id.is_empty():
			id = "%s_%d_%d" % [role, cell.x, cell.y]
			while (role == "stop" and stops.has(id)) or (role == "depot" and depots.has(id)):
				id += "_"
		b["transport_id"] = id
		if role == "stop":
			seen_stops[id] = true
			if not stops.has(id):
				stops[id] = {
					"id": id, "number": next_stop_number, "waiting": 0,
					"daily_passengers": 0, "total_passengers": 0, "road_cell": Vector2i(-1, -1),
					"maintenance": float(def.get("maintenance", 0.0))
				}
				next_stop_number += 1
			var stop: Dictionary = stops[id]
			stop["kind"] = kind
			stop["name"] = str(def["name"])
			stop["cell"] = cell
			stop["maintenance"] = float(def.get("maintenance", 0.0))
		elif role == "depot":
			seen_depots[id] = true
			if not depots.has(id):
				depots[id] = {"id": id, "capacity": int(def.get("fleet_capacity", Content.DEPOT_FLEET_CAPACITY)), "maintenance": float(def.get("maintenance", 0.0))}
			var depot: Dictionary = depots[id]
			depot["kind"] = kind
			depot["name"] = str(def["name"])
			depot["cell"] = cell
			depot["capacity"] = int(def.get("fleet_capacity", Content.DEPOT_FLEET_CAPACITY))
			depot["maintenance"] = float(def.get("maintenance", 0.0))
	for id in stops.keys():
		if not seen_stops.has(id):
			stops.erase(id)
			for line in lines.values():
				line["stops"].erase(id)
				_invalidate_line(line)
	for id in depots.keys():
		if not seen_depots.has(id):
			depots.erase(id)
			for bus in buses.values():
				if str(bus.get("depot_id", "")) == id:
					bus["depot_id"] = ""


func stop_id_for_cell(cell: Vector2i) -> String:
	for id in stops:
		if stops[id]["cell"] == cell:
			return id
	return ""


func depot_capacity() -> int:
	var total := 0
	for depot in depots.values():
		total += int(depot.get("capacity", 0))
	return total


func fleet_count() -> int:
	return buses.size()


func available_bus_count() -> int:
	var count := 0
	for bus in buses.values():
		if str(bus.get("status", "depot")) == "depot":
			count += 1
	return count


func circulating_bus_count() -> int:
	var count := 0
	for bus in buses.values():
		if str(bus.get("status", "")) == "circulation":
			count += 1
	return count


func maintenance_bus_count() -> int:
	var count := 0
	for bus in buses.values():
		if str(bus.get("status", "")) == "maintenance":
			count += 1
	return count


func total_passenger_capacity() -> int:
	var total := 0
	for bus in buses.values():
		total += int(bus.get("capacity", 0))
	return total


func add_bus(model: String) -> Dictionary:
	if depots.is_empty():
		return {"ok": false, "error": "Construis d'abord un dépôt central de bus."}
	if buses.size() >= depot_capacity():
		return {"ok": false, "error": "La capacité de stockage du dépôt est atteinte."}
	if not Content.BUS_MODELS.has(model):
		return {"ok": false, "error": "Modèle de bus inconnu."}
	var data: Dictionary = Content.bus_model(model)
	var id := "bus_%03d" % next_bus_number
	next_bus_number += 1
	var bus := {
		"id": id, "model": model, "name": str(data["name"]), "line_id": "",
		"status": "depot", "capacity": int(data["capacity"]), "passengers": 0,
		"destinations": {}, "rotations": 0, "distance": 0.0, "maintenance": 100.0,
		"depot_id": depots.keys()[0], "passengers_today": 0
	}
	buses[id] = bus
	return {"ok": true, "bus": bus}


func set_bus_maintenance(bus_id: String, active: bool) -> bool:
	if not buses.has(bus_id):
		return false
	var bus: Dictionary = buses[bus_id]
	if active:
		bus["status"] = "maintenance"
		bus["passengers"] = 0
		bus["destinations"].clear()
	elif str(bus.get("line_id", "")).is_empty():
		bus["status"] = "depot"
	else:
		bus["status"] = "circulation"
	return true


func create_line() -> Dictionary:
	var id := "line_%03d" % next_line_number
	var number := next_line_number
	next_line_number += 1
	var line := {
		"id": id, "number": number, "name": "Ligne %d" % number,
		"stops": [], "frequency": 10.0, "active": true, "bus_ids": [],
		"route": [], "route_stop_indices": {}, "route_valid": false,
		"route_distance": 0.0, "route_duration": 0.0, "required_buses": 0,
		"rotations": 0, "passengers": 0, "distance": 0.0,
		"alert": "Ajoute au moins deux arrêts.", "auto_suspended": false
	}
	lines[id] = line
	return line


func remove_line(line_id: String) -> void:
	if not lines.has(line_id):
		return
	for bus_id in lines[line_id].get("bus_ids", []):
		if buses.has(bus_id):
			buses[bus_id]["line_id"] = ""
			buses[bus_id]["status"] = "depot"
	lines.erase(line_id)


func add_stop_to_line(line_id: String, stop_id: String) -> bool:
	if not lines.has(line_id) or not stops.has(stop_id):
		return false
	var line: Dictionary = lines[line_id]
	if line["stops"].has(stop_id):
		return false
	line["stops"].append(stop_id)
	_invalidate_line(line)
	return true


func remove_stop_from_line(line_id: String, stop_id: String) -> bool:
	if not lines.has(line_id):
		return false
	var line: Dictionary = lines[line_id]
	if not line["stops"].has(stop_id):
		return false
	line["stops"].erase(stop_id)
	_invalidate_line(line)
	return true


func move_stop_in_line(line_id: String, stop_id: String, direction: int) -> bool:
	if not lines.has(line_id):
		return false
	var stops_order: Array = lines[line_id]["stops"]
	var index := stops_order.find(stop_id)
	var target := index + direction
	if index < 0 or target < 0 or target >= stops_order.size():
		return false
	var value = stops_order[index]
	stops_order[index] = stops_order[target]
	stops_order[target] = value
	_invalidate_line(lines[line_id])
	return true


func set_line_frequency(line_id: String, frequency: float) -> bool:
	if not lines.has(line_id):
		return false
	lines[line_id]["frequency"] = clampf(frequency, 5.0, 20.0)
	_invalidate_line(lines[line_id])
	return true


func set_line_active(line_id: String, active: bool) -> bool:
	if not lines.has(line_id):
		return false
	lines[line_id]["active"] = active
	lines[line_id]["auto_suspended"] = false
	if active:
		lines[line_id]["alert"] = "" if lines[line_id]["route_valid"] else "Itinéraire à recalculer."
	return true


func assign_bus(line_id: String, bus_id: String) -> bool:
	if not lines.has(line_id) or not buses.has(bus_id):
		return false
	var bus: Dictionary = buses[bus_id]
	if str(bus.get("status", "")) == "maintenance":
		return false
	var old_line := str(bus.get("line_id", ""))
	if lines.has(old_line):
		lines[old_line]["bus_ids"].erase(bus_id)
	var line: Dictionary = lines[line_id]
	if not line["bus_ids"].has(bus_id):
		line["bus_ids"].append(bus_id)
	bus["line_id"] = line_id
	bus["status"] = "circulation" if bool(line.get("route_valid", false)) else "depot"
	return true


func unassign_bus(bus_id: String) -> bool:
	if not buses.has(bus_id):
		return false
	var bus: Dictionary = buses[bus_id]
	var line_id := str(bus.get("line_id", ""))
	if lines.has(line_id):
		lines[line_id]["bus_ids"].erase(bus_id)
	bus["line_id"] = ""
	bus["status"] = "depot"
	bus["passengers"] = 0
	bus["destinations"].clear()
	return true


func _invalidate_line(line: Dictionary) -> void:
	line["route_valid"] = false
	line["route"] = []
	line["route_stop_indices"] = {}
	line["route_distance"] = 0.0
	line["route_duration"] = 0.0
	line["required_buses"] = 0
	line["alert"] = "Itinéraire à recalculer."


static func find_path(start: Vector2i, end: Vector2i, adjacency: Dictionary) -> Array:
	if not adjacency.has(start) or not adjacency.has(end):
		return []
	if start == end:
		return [start]
	var queue: Array = [start]
	var came_from: Dictionary = {start: null}
	var cursor := 0
	while cursor < queue.size():
		var current: Vector2i = queue[cursor]
		cursor += 1
		if current == end:
			break
		for neighbor in adjacency.get(current, []):
			if not came_from.has(neighbor):
				came_from[neighbor] = current
				queue.append(neighbor)
	if not came_from.has(end):
		return []
	var reversed_path: Array = [end]
	var current: Vector2i = end
	while current != start:
		current = came_from[current]
		reversed_path.append(current)
	reversed_path.reverse()
	return reversed_path


static func _path_distance(path: Array, centers: Dictionary) -> float:
	var distance := 0.0
	for index in range(path.size() - 1):
		var from_cell: Vector2i = path[index]
		var to_cell: Vector2i = path[index + 1]
		if centers.has(from_cell) and centers.has(to_cell):
			var delta: Vector3 = centers[to_cell] - centers[from_cell]
			delta.y = 0.0
			distance += maxf(0.1, delta.length())
		else:
			distance += 4.0
	return distance


func build_routes(adjacency: Dictionary, stop_road_cells: Dictionary, road_centers: Dictionary = {}) -> Array:
	var alerts: Array = []
	for stop_id in stops:
		if stop_road_cells.has(stop_id):
			stops[stop_id]["road_cell"] = stop_road_cells[stop_id]
	for line_id in lines:
		var line: Dictionary = lines[line_id]
		line["route"] = []
		line["route_stop_indices"] = {}
		line["route_valid"] = false
		line["route_distance"] = 0.0
		line["route_duration"] = 0.0
		line["required_buses"] = 0
		line["alert"] = ""
		var order: Array = line["stops"]
		if order.size() < 2:
			line["alert"] = "Ajoute au moins deux arrêts."
			continue
		var route: Array = []
		var valid := true
		for index in range(order.size()):
			var from_id := str(order[index])
			var to_id := str(order[(index + 1) % order.size()])
			if not stop_road_cells.has(from_id) or not stop_road_cells.has(to_id):
				valid = false
				break
			var from_cell: Vector2i = stop_road_cells[from_id]
			var to_cell: Vector2i = stop_road_cells[to_id]
			var path := find_path(from_cell, to_cell, adjacency)
			if path.is_empty():
				valid = false
				break
			if index == 0:
				route.append(path[0])
			for path_index in range(1, path.size()):
				route.append(path[path_index])
		if valid and route.size() > 1 and route[0] == route[-1]:
			route.pop_back()
		if valid and route.is_empty():
			valid = false
		if valid:
			var indices: Dictionary = {}
			for stop_id in order:
				var road_cell: Vector2i = stop_road_cells[stop_id]
				var route_index := route.find(road_cell)
				if route_index < 0:
					valid = false
					break
				indices[stop_id] = route_index
			if valid:
				for index in range(route.size()):
					var next_index := (index + 1) % route.size()
					if not adjacency.get(route[index], []).has(route[next_index]):
						valid = false
						break
			if valid:
				var full_distance := 0.0
				for route_index in range(route.size()):
					var from_cell: Vector2i = route[route_index]
					var to_cell: Vector2i = route[(route_index + 1) % route.size()]
					if road_centers.has(from_cell) and road_centers.has(to_cell):
						var delta: Vector3 = road_centers[to_cell] - road_centers[from_cell]
						delta.y = 0.0
						full_distance += maxf(0.1, delta.length())
					else:
						full_distance += 4.0
				line["route"] = route
				line["route_stop_indices"] = indices
				line["route_valid"] = true
				line["route_distance"] = full_distance
				line["route_duration"] = full_distance + order.size() * 0.5
				line["required_buses"] = maxi(1, ceili(float(line["route_duration"]) / maxf(1.0, float(line["frequency"]))))
				if bool(line.get("auto_suspended", false)):
					line["active"] = true
					line["auto_suspended"] = false
		if not valid:
			line["alert"] = "Itinéraire impossible : vérifie les routes et les arrêts."
			if bool(line.get("active", false)):
				line["active"] = false
				line["auto_suspended"] = true
				alerts.append(line_id)
	return alerts


func active_stop_ids() -> Dictionary:
	var result: Dictionary = {}
	for line in lines.values():
		if not bool(line.get("active", false)) or not bool(line.get("route_valid", false)):
			continue
		for stop_id in line["stops"]:
			result[stop_id] = true
	return result


func update_demand(population_value: int, activity_count: int, delta_minutes: float) -> void:
	if population_value <= 0 or delta_minutes <= 0.0:
		return
	var active_stops := active_stop_ids()
	if active_stops.is_empty():
		return
	var activity_factor := clampf(0.5 + float(activity_count) * 0.05, 0.5, 1.5)
	demand_accumulator += delta_minutes * float(population_value) * Content.DEMAND_PER_POPULATION_MINUTE * activity_factor
	var guard := 0
	while demand_accumulator >= 1.0 and guard < 100:
		if total_waiting() + total_onboard() >= population_value:
			demand_accumulator = 0.0
			break
		var selected := ""
		var lowest := 1000000
		for stop_id in active_stops:
			var waiting := int(stops[stop_id].get("waiting", 0))
			if waiting < lowest:
				lowest = waiting
				selected = stop_id
		if selected.is_empty():
			break
		stops[selected]["waiting"] = int(stops[selected].get("waiting", 0)) + 1
		demand_accumulator -= 1.0
		guard += 1


func total_waiting() -> int:
	var total := 0
	for stop in stops.values():
		total += int(stop.get("waiting", 0))
	return total


func total_onboard() -> int:
	var total := 0
	for bus in buses.values():
		total += int(bus.get("passengers", 0))
	return total


func board_and_alight(bus_id: String, stop_id: String) -> Dictionary:
	if not buses.has(bus_id) or not stops.has(stop_id):
		return {"alighted": 0, "boarded": 0, "revenue": 0.0}
	var bus: Dictionary = buses[bus_id]
	var line_id := str(bus.get("line_id", ""))
	if not lines.has(line_id) or not lines[line_id]["stops"].has(stop_id):
		return {"alighted": 0, "boarded": 0, "revenue": 0.0}
	var line: Dictionary = lines[line_id]
	var destinations: Dictionary = bus["destinations"]
	var alighted := int(destinations.get(stop_id, 0))
	destinations.erase(stop_id)
	bus["passengers"] = maxi(0, int(bus["passengers"]) - alighted)
	var available := maxi(0, int(bus["capacity"]) - int(bus["passengers"]))
	var boarded := mini(available, int(stops[stop_id].get("waiting", 0)))
	var candidates: Array = []
	for candidate in line["stops"]:
		if candidate != stop_id:
			candidates.append(candidate)
	var boarding_destinations: Array = []
	if candidates.is_empty():
		boarded = 0
	for index in range(boarded):
		if candidates.is_empty():
			break
		var destination := str(candidates[(index + int(bus.get("rotations", 0))) % candidates.size()])
		destinations[destination] = int(destinations.get(destination, 0)) + 1
		boarding_destinations.append(destination)
		bus["passengers"] = int(bus["passengers"]) + 1
		stops[stop_id]["waiting"] = maxi(0, int(stops[stop_id].get("waiting", 0)) - 1)
	var revenue := float(alighted * Content.TICK_FARE)
	stats["ticket_revenue"] = float(stats.get("ticket_revenue", 0.0)) + revenue
	stats["passengers_today"] = int(stats.get("passengers_today", 0)) + alighted
	line["passengers"] = int(line.get("passengers", 0)) + alighted
	stops[stop_id]["daily_passengers"] = int(stops[stop_id].get("daily_passengers", 0)) + alighted
	stops[stop_id]["total_passengers"] = int(stops[stop_id].get("total_passengers", 0)) + alighted
	bus["passengers_today"] = int(bus.get("passengers_today", 0)) + alighted
	return {"alighted": alighted, "boarded": boarded, "revenue": revenue, "destinations": boarding_destinations}


func complete_rotation(bus_id: String, distance: float) -> void:
	if not buses.has(bus_id):
		return
	var bus: Dictionary = buses[bus_id]
	var line_id := str(bus.get("line_id", ""))
	bus["rotations"] = int(bus.get("rotations", 0)) + 1
	bus["distance"] = float(bus.get("distance", 0.0)) + distance
	stats["rotations_today"] = int(stats.get("rotations_today", 0)) + 1
	stats["distance_today"] = float(stats.get("distance_today", 0.0)) + distance
	if lines.has(line_id):
		lines[line_id]["rotations"] = int(lines[line_id].get("rotations", 0)) + 1
		lines[line_id]["distance"] = float(lines[line_id].get("distance", 0.0)) + distance


func coverage(population_value: int, stop_population: Dictionary) -> Dictionary:
	var active_stops := active_stop_ids()
	var covered := 0.0
	var capacity_factor := 1.0
	if not buses.is_empty():
		capacity_factor = clampf(float(total_passenger_capacity()) / maxf(1.0, float(population_value) * 0.35), 0.25, 1.5)
	for stop_id in active_stops:
		var nearby := float(stop_population.get(stop_id, 0))
		covered += minf(nearby, 18.0 * capacity_factor)
	var ratio := clampf(covered / maxf(1.0, float(population_value)), 0.0, 1.0)
	return {
		"covered": covered, "uncovered": maxf(0.0, float(population_value) - covered),
		"ratio": ratio, "active_stops": active_stops.size()
	}


func recommendation(population_value: int, activity_count: int) -> Dictionary:
	var demand := float(population_value) * 0.35 + float(activity_count) * 5.0
	var average_capacity := 45.0
	var recommended := ceili(demand / maxf(1.0, average_capacity * 4.0))
	var available := available_bus_count()
	return {
		"available": available, "recommended": recommended,
		"missing": maxi(0, recommended - available),
		"capacity": total_passenger_capacity(), "demand": demand
	}


func finance() -> Dictionary:
	var operating := 0.0
	var maintenance := 0.0
	var personnel := 0.0
	var energy := 0.0
	for bus in buses.values():
		var model: Dictionary = Content.bus_model(str(bus.get("model", "urban")))
		operating += float(model["operating_cost"])
		maintenance += float(model["maintenance_cost"])
		personnel += float(model["personnel_cost"])
		if str(bus.get("status", "")) == "circulation":
			energy += float(model["energy_cost"])
	for stop in stops.values():
		maintenance += float(stop.get("maintenance", 0.0))
	for depot in depots.values():
		maintenance += float(depot.get("maintenance", 0.0))
		operating += 180.0
	var revenue := float(stats.get("ticket_revenue", 0.0))
	var total := operating + maintenance + personnel + energy
	return {
		"revenue": revenue, "operating": operating, "maintenance": maintenance,
		"personnel": personnel, "energy": energy, "total_cost": total,
		"result": revenue - total
	}


func advance_day(day: int) -> void:
	var finance_today := finance()
	stats["previous_day_result"] = float(finance_today["result"])
	if int(stats.get("last_day", 1)) != day:
		stats["ticket_revenue"] = 0.0
		stats["passengers_today"] = 0
		stats["distance_today"] = 0.0
		stats["rotations_today"] = 0
		for stop in stops.values():
			stop["daily_passengers"] = 0
		for bus in buses.values():
			bus["passengers_today"] = 0
		stats["last_day"] = day


func _cell_to_json(cell: Vector2i) -> Array:
	return [cell.x, cell.y]


func _cell_from_json(value: Variant, fallback: Vector2i = Vector2i(-1, -1)) -> Vector2i:
	if value is Array and value.size() >= 2:
		return Vector2i(int(value[0]), int(value[1]))
	return fallback


func to_dict() -> Dictionary:
	var stop_data: Dictionary = {}
	for id in stops:
		var item: Dictionary = stops[id].duplicate(true)
		item["cell"] = _cell_to_json(item["cell"])
		item["road_cell"] = _cell_to_json(item.get("road_cell", Vector2i(-1, -1)))
		stop_data[id] = item
	var depot_data: Dictionary = {}
	for id in depots:
		var item: Dictionary = depots[id].duplicate(true)
		item["cell"] = _cell_to_json(item["cell"])
		depot_data[id] = item
	var line_data: Dictionary = {}
	for id in lines:
		var item: Dictionary = lines[id].duplicate(true)
		var route_json: Array = []
		for cell in item.get("route", []):
			route_json.append(_cell_to_json(cell))
		item["route"] = route_json
		line_data[id] = item
	return {
		"stops": stop_data, "depots": depot_data, "buses": buses.duplicate(true),
		"lines": line_data, "stats": stats.duplicate(true),
		"next_stop_number": next_stop_number, "next_line_number": next_line_number,
		"next_bus_number": next_bus_number, "demand_accumulator": demand_accumulator
	}


func _offset_cell(cell: Vector2i, offset: Vector2i) -> Vector2i:
	if cell.x < 0 or cell.y < 0:
		return cell
	return cell + offset


func from_dict(data: Dictionary, cell_offset: Vector2i = Vector2i.ZERO) -> void:
	reset()
	for id in data.get("stops", {}):
		var item: Dictionary = data["stops"][id].duplicate(true)
		item["cell"] = _offset_cell(_cell_from_json(item.get("cell", null)), cell_offset)
		item["road_cell"] = _offset_cell(_cell_from_json(item.get("road_cell", null)), cell_offset)
		stops[id] = item
	for id in data.get("depots", {}):
		var item: Dictionary = data["depots"][id].duplicate(true)
		item["cell"] = _offset_cell(_cell_from_json(item.get("cell", null)), cell_offset)
		depots[id] = item
	for id in data.get("buses", {}):
		buses[id] = data["buses"][id].duplicate(true)
	for id in data.get("lines", {}):
		var item: Dictionary = data["lines"][id].duplicate(true)
		var route: Array = []
		for cell in item.get("route", []):
			route.append(_offset_cell(_cell_from_json(cell), cell_offset))
		item["route"] = route
		lines[id] = item
	for key in data.get("stats", {}):
		stats[key] = data["stats"][key]
	next_stop_number = int(data.get("next_stop_number", next_stop_number))
	next_line_number = int(data.get("next_line_number", next_line_number))
	next_bus_number = int(data.get("next_bus_number", next_bus_number))
	demand_accumulator = float(data.get("demand_accumulator", 0.0))
