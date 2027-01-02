extends SceneTree

var game
var failures: Array[String] = []


func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)


func add_visibility_node(cell: Vector2i, position_value: Vector3) -> Node3D:
	var node := Node3D.new()
	node.position = position_value
	game.add_child(node)
	game.buildings[cell] = {"node": node}
	game._mark_buildings_changed()
	return node


func add_move_building(cell: Vector2i) -> Dictionary:
	var kind := "epicerie"
	var def: Dictionary = game.DEFS[kind]
	var node: Node3D = game.make_building(kind, 1)
	var center: Vector3 = game._building_center(cell, def, 0)
	node.position = Vector3(center.x, game.island.terrain_height_at(center.x, center.z), center.z)
	game._apply_building_scale(node, kind, def, 1, 0)
	game.add_child(node)
	var b := {
		"type": kind, "node": node, "level": 1, "rotation": 0, "coin": null,
		"progress": 0.0, "pending": 0, "construction_start": 0.0,
		"construction_duration": 0.0, "construction_complete": true,
		"construction_notified": true, "bridge": false
	}
	game.buildings[cell] = b
	game._mark_buildings_changed()
	return b


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.buildings.clear()
	game._mark_buildings_changed()
	game.performance_profile = "balanced"
	game.cam_dist = 184.0
	game.camera.global_position = Vector3(0, 100, 100)
	var near_node: Node3D = add_visibility_node(Vector2i(0, 0), Vector3(0, 1, 0))
	var far_node: Node3D = add_visibility_node(Vector2i(1, 0), Vector3(1000, 1, 1000))
	game._update_visibility()
	check_value(near_node.visible, "le bâtiment proche est visible")
	check_value(not far_node.visible, "le bâtiment distant est masqué")
	var rebuilds: int = game.visibility_rebuild_count
	game._update_visibility()
	check_value(game.visibility_rebuild_count == rebuilds, "une caméra et des bâtiments inchangés réutilisent le cache")

	game.camera.global_position = Vector3(1000, 100, 1000)
	game._update_visibility()
	check_value(game.visibility_rebuild_count > rebuilds, "le déplacement de la caméra invalide le calcul")
	check_value(far_node.visible and not near_node.visible, "la visibilité suit le nouveau point de vue")

	game.camera.global_position = Vector3(0, 100, 100)
	game._update_visibility()
	far_node.position = Vector3(0, 1, 0)
	game._mark_buildings_changed()
	game._update_visibility()
	check_value(far_node.visible, "un bâtiment déplacé est réévalué")

	var move_cell := Vector2i(250, 250)
	var move_building: Dictionary = add_move_building(move_cell)
	game._update_visibility()
	game._begin_item_move(move_cell)
	check_value(not game.visibility_cache_valid, "le début d’un déplacement invalide le cache")
	game._cancel_item_move()
	check_value(not game.visibility_cache_valid, "l’annulation d’un déplacement invalide le cache")
	game._update_visibility()
	check_value(is_instance_valid(move_building["node"]) and move_building["node"].visible, "le bâtiment restauré redevient visible")

	game._release_building_nodes()
	check_value(not game.visibility_cache_valid, "la reconstruction des nœuds invalide le cache")
	game.queue_free()
	await process_frame
	await process_frame
	if failures.is_empty():
		print("VISIBILITY_CACHE_TESTS_OK")
		quit(0)
	else:
		printerr("VISIBILITY_CACHE_TESTS_FAILED: %d" % failures.size())
		quit(1)
