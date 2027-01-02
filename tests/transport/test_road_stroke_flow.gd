extends SceneTree

var main
var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func check_condition(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)


func find_start() -> Vector2i:
	for radius in range(0, 45):
		for dx in range(-radius, radius + 1):
			for dz in range(-radius, radius + 1):
				if maxi(absi(dx), absi(dz)) != radius:
					continue
				var candidate := Vector2i(250, 250) + Vector2i(dx, dz)
				var valid := true
				for index in range(10):
					if not main._road_stroke_cell_valid(candidate + Vector2i(index, 0)) or not main._road_stroke_cell_valid(candidate + Vector2i(4, index)):
						valid = false
						break
				if valid:
					return candidate
	return Vector2i(-1, -1)


func begin_flow(start: Vector2i, distance: float) -> void:
	main._clear_road_stroke()
	main.mode = "route"
	main.cam_dist = distance
	main.road_stroke_active = true
	main.road_stroke_touch = true
	var point: Vector3 = main.build_cell_center(start)
	main.road_stroke_last_point = point
	main.road_stroke_start_point = point
	main.road_stroke_lock_point = point
	main.road_stroke_lock_axis = "none"
	main.road_stroke_last_screen = Vector2.ZERO
	main.road_stroke_has_last_point = true
	main._add_road_stroke_cell(start)


func drag_to(cell: Vector2i, screen: Vector2, lateral: float = 0.0) -> void:
	var point: Vector3 = main.build_cell_center(cell)
	point.z += lateral
	var waypoints: Array = main._road_stroke_waypoints(screen, point)
	for waypoint in waypoints:
		for cell_in_segment in main._road_cells_between(main.road_stroke_last_point, waypoint):
			main._road_stroke_walk_cell(cell_in_segment)
		main.road_stroke_last_point = waypoint
		main.road_stroke_has_last_point = true


func _run() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.mode = "route"
	var start := find_start()
	check_condition(start.x >= 0, "zone de test constructible")
	if start.x < 0:
		quit(1)
		return

	begin_flow(start, 184.0)
	drag_to(start + Vector2i(1, 0), Vector2(20, 0))
	drag_to(start + Vector2i(2, 0), Vector2(40, 0))
	drag_to(start + Vector2i(3, 0), Vector2(60, 0))
	drag_to(start + Vector2i(4, 0), Vector2(80, 0))
	check_condition(main.road_stroke_path.size() == 5, "glissement avance sur cinq cases")
	drag_to(start + Vector2i(3, 0), Vector2(60, 0))
	check_condition(main.road_stroke_path.size() == 4, "glissement arrière raccourcit le chemin")
	check_condition(not main.road_stroke_ghosts.has(start + Vector2i(4, 0)), "glissement arrière supprime le dernier fantôme")
	drag_to(start + Vector2i(1, 0), Vector2(20, 0))
	check_condition(main.road_stroke_order.size() == 1, "glissement arrière retire les emprises suivantes")
	check_condition(main.road_stroke_ghosts.size() == 1, "glissement arrière ne laisse aucun fantôme résiduel")
	main._clear_road_stroke()

	begin_flow(start, 24.0)
	drag_to(start + Vector2i(2, 0), Vector2(30, 0))
	var corner := start + Vector2i(2, 0)
	drag_to(corner + Vector2i(0, 2), Vector2(60, 40))
	check_condition(main.road_stroke_lock_axis == "z", "glissement complet détecte le virage")
	var orthogonal := true
	for path_cell in main.road_stroke_path:
		if path_cell.y == start.y and path_cell.x >= start.x and path_cell.x <= corner.x:
			continue
		if path_cell.x == corner.x and path_cell.y >= start.y and path_cell.y <= corner.y + 2:
			continue
		orthogonal = false
	check_condition(orthogonal, "le glissement ne crée pas de cases diagonales au virage")
	main._clear_road_stroke()

	begin_flow(start, 600.0)
	drag_to(start + Vector2i(2, 0), Vector2(30, 0))
	drag_to(start + Vector2i(2, 0), Vector2(60, 40), 0.5)
	check_condition(main.road_stroke_lock_axis == "x", "zoom arrière tolère la dérive latérale")
	for path_cell in main.road_stroke_path:
		check_condition(path_cell.y == start.y, "zoom arrière conserve une rangée unique")
	main._clear_road_stroke()

	if failures.is_empty():
		print("ROAD_STROKE_FLOW_TESTS_OK")
		quit(0)
	else:
		printerr("ROAD_STROKE_FLOW_TESTS_FAILED: %d" % failures.size())
		quit(1)
