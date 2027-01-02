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
				for index in range(6):
					if not main._road_stroke_cell_valid(candidate + Vector2i(index, 0)):
						valid = false
						break
				if valid:
					return candidate
	return Vector2i(-1, -1)


func reset_path(start: Vector2i) -> void:
	main._clear_road_stroke()
	main.mode = "route"
	main.road_stroke_active = true
	main.road_stroke_touch = true
	main._add_road_stroke_cell(start)


func setup_direction(start: Vector3, distance: float, touch: bool = true) -> void:
	main.road_stroke_active = true
	main.road_stroke_touch = touch
	main.cam_dist = distance
	main.road_stroke_last_screen = Vector2(10, 10)
	main.road_stroke_start_point = start
	main.road_stroke_lock_point = start
	main.road_stroke_lock_axis = "none"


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

	reset_path(start)
	for index in range(1, 5):
		main._road_stroke_walk_cell(start + Vector2i(index, 0))
	check_condition(main.road_stroke_path.size() == 5, "le chemin conserve toutes les cases traversees")
	check_condition(main.road_stroke_order.size() == 3, "les emprises 2x2 ne se chevauchent pas")
	check_condition(main.road_stroke_ghosts.size() == 3, "pas de fantome double a l avancee")

	main._road_stroke_walk_cell(start + Vector2i(3, 0))
	check_condition(main.road_stroke_path.size() == 4, "retour sur une case intermediaire")
	check_condition(main.road_stroke_order.size() == 2, "la portion retiree quitte les constructions prevues")
	check_condition(not main.road_stroke_ghosts.has(start + Vector2i(4, 0)), "le fantome lointain est supprime")

	main._road_stroke_walk_cell(start + Vector2i(2, 0))
	check_condition(main.road_stroke_path.size() == 3, "raccourcissement de une emprise")
	check_condition(main.road_stroke_order.size() == 2, "l emprise de retour reste valide")
	check_condition(main.road_stroke_ghosts.has(start + Vector2i(2, 0)), "le fantome de retour est conserve")

	main._road_stroke_walk_cell(start + Vector2i(1, 0))
	check_condition(main.road_stroke_order.size() == 1, "une seule emprise reste valide")
	check_condition(not main.road_stroke_ghosts.has(start + Vector2i(2, 0)), "le fantome intermediaire est supprime")
	main._road_stroke_walk_cell(start)
	check_condition(main.road_stroke_path.size() == 1, "retour complet a l origine")
	check_condition(main.road_stroke_order.size() == 1, "l origine reste constructive")
	check_condition(main.road_stroke_ghosts.size() == 1, "aucun fantome residuel apres retour complet")

	main._road_stroke_walk_cell(start + Vector2i(1, 0))
	main._road_stroke_walk_cell(start + Vector2i(2, 0))
	check_condition(main.road_stroke_path.size() == 3, "nouvel avancee sans doublon")
	check_condition(main.road_stroke_order.size() == 2, "nouvelle emprise valide sans doublon")
	check_condition(main.road_stroke_ghosts.size() == 2, "fantomes uniques apres nouvelle avancee")
	main._clear_road_stroke()

	var origin := Vector3.ZERO
	setup_direction(origin, 600.0)
	var far_points: Array = main._road_stroke_waypoints(Vector2(100, 100), origin + Vector3(4, 0, 0.2))
	check_condition(main.road_stroke_lock_axis == "x", "verrouillage horizontal au zoom arriere")
	check_condition(far_points.size() == 1 and is_equal_approx(far_points[0].z, 0.0), "petite derive ignoree au zoom arriere")
	var far_jitter: Array = main._road_stroke_waypoints(Vector2(140, 100), origin + Vector3(6, 0, 0.5))
	check_condition(main.road_stroke_lock_axis == "x", "pas de virage accidentel au zoom arriere")
	check_condition(far_jitter.size() == 1 and is_equal_approx(far_jitter[0].z, 0.0), "ligne reste droite au zoom arriere")

	setup_direction(origin, 24.0)
	var close_points: Array = main._road_stroke_waypoints(Vector2(100, 100), origin + Vector3(1, 0, 0.1))
	check_condition(main.road_stroke_lock_axis == "x", "verrouillage initial a zoom rapproche")
	check_condition(close_points.size() == 1 and is_equal_approx(close_points[0].z, 0.0), "petite derive ignoree a zoom rapproche")
	var turn_points: Array = main._road_stroke_waypoints(Vector2(140, 100), origin + Vector3(2, 0, 0.5))
	check_condition(main.road_stroke_lock_axis == "z", "virage volontaire change le verrouillage")
	check_condition(turn_points.size() == 2, "virage decompose en deux segments orthogonaux")
	if turn_points.size() == 2:
		check_condition(is_equal_approx(turn_points[0].z, 0.0), "coin du virage sur l ancienne ligne")
		check_condition(is_equal_approx(turn_points[1].z, 0.5), "nouvelle direction après virage")

	setup_direction(origin, 184.0, false)
	var mouse_points: Array = main._road_stroke_waypoints(Vector2(20, 10), origin + Vector3(1, 0, 0.05))
	check_condition(main.road_stroke_lock_axis == "x", "souris conserve le verrouillage directionnel")
	check_condition(mouse_points.size() == 1, "souris conserve un tracé simple")

	main.cam_dist = 600.0
	var far_deadzone: float = main._road_stroke_deadzone()
	main.cam_dist = 24.0
	var close_deadzone: float = main._road_stroke_deadzone()
	check_condition(far_deadzone > close_deadzone, "deadzone adaptative au zoom")
	main._clear_road_stroke()

	if failures.is_empty():
		print("ROAD_STROKE_TESTS_OK")
		quit(0)
	else:
		printerr("ROAD_STROKE_TESTS_FAILED: %d" % failures.size())
		quit(1)
