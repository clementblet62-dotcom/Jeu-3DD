extends SceneTree

var game
var failures: Array[String] = []


func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)


func _initialize() -> void:
	call_deferred("_run")


func register_building(kind: String, cell: Vector2i, pending: int) -> void:
	var def: Dictionary = game.DEFS[kind]
	var node: Node3D = game.make_building(kind)
	var center: Vector3 = game._building_center(cell, def, 0)
	node.position = Vector3(center.x, game.island.terrain_height_at(center.x, center.z), center.z)
	game.add_child(node)
	var b := {
		"type": kind, "node": node, "coin": null, "progress": 0.0, "pending": pending,
		"pending_goods_cost": 0.0, "pending_private_expenses": 0.0,
		"pending_fiscal_tax": 0, "pending_fiscal_category": "", "revenue_owner": "municipal",
		"level": 1, "rotation": 0, "auto_rotation": true, "bridge": false,
		"construction_start": game._current_game_minute(), "construction_duration": 0.0,
		"construction_complete": true, "construction_notified": true
	}
	game.buildings[cell] = b
	for c in game._building_cells(cell, def, 0):
		game.occupied[c] = true
		game.cell_to_primary[c] = cell
	if pending > 0:
		game._ensure_coin(b)
		if b["coin"] != null:
			b["coin"].visible = true


func tracked_nodes() -> Array:
	var result: Array = []
	for b in game.buildings.values():
		result.append(b.get("node", null))
		result.append(b.get("coin", null))
	return result


func check_released(nodes: Array, label: String) -> void:
	for node in nodes:
		if node != null:
			check_value(not is_instance_valid(node), label)


func check_loaded_data(cell: Vector2i, expected_children: int, label: String) -> void:
	check_value(game.buildings.size() == 2, label + ": deux bâtiments conservés")
	check_value(game.buildings.has(cell), label + ": cellule conservée")
	if game.buildings.has(cell):
		var b: Dictionary = game.buildings[cell]
		check_value(str(b["type"]) == "epicerie" and int(b["level"]) == 1, label + ": type et niveau conservés")
		check_value(int(b["pending"]) == 123, label + ": revenu en attente conservé")
		check_value(b["node"] != null and is_instance_valid(b["node"]), label + ": nouveau nœud valide")
		check_value(b["coin"] != null and is_instance_valid(b["coin"]), label + ": nouvelle icône valide")
	check_value(game.get_child_count() == expected_children, label + ": nombre d'enfants stable")


func _run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.level = 100
	game.argent = 100000000
	var shop_cell := Vector2i(220, 200)
	register_building("epicerie", shop_cell, 123)
	register_building("epicerie", Vector2i(240, 200), 0)
	game.save_game()
	check_value(game.last_save_error.is_empty(), "sauvegarde initiale")
	var old_nodes := tracked_nodes()
	game.load_game()
	await process_frame
	await process_frame
	check_released(old_nodes, "premier rechargement : anciens nœuds libérés")
	check_loaded_data(shop_cell, game.get_child_count(), "premier rechargement")
	var expected_children: int = game.get_child_count()
	for iteration in range(3):
		old_nodes = tracked_nodes()
		game.load_game()
		await process_frame
		await process_frame
		check_released(old_nodes, "rechargement %d : anciens nœuds libérés" % iteration)
		check_loaded_data(shop_cell, expected_children, "rechargement %d" % iteration)
	var current_node: Node3D = game.buildings[shop_cell]["node"]
	var preview: Node3D = game.make_building("epicerie")
	game.add_child(preview)
	game.moving_original = current_node
	game.moving_ghost = preview
	game.moving_from_cell = shop_cell
	old_nodes = tracked_nodes()
	game.load_game()
	await process_frame
	await process_frame
	check_value(game.moving_original == null and game.moving_ghost == null, "références de déplacement nettoyées")
	check_released(old_nodes, "rechargement pendant déplacement : anciens nœuds libérés")
	check_loaded_data(shop_cell, expected_children, "rechargement pendant déplacement")
	game.queue_free()
	await process_frame
	await process_frame
	if failures.is_empty():
		print("NODE_LIFECYCLE_TESTS_OK")
		quit(0)
	else:
		printerr("NODE_LIFECYCLE_TESTS_FAILED: %d" % failures.size())
		quit(1)
