extends SceneTree
var failures: Array[String] = []

func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)

func register_building(game, kind: String, cell: Vector2i, complete: bool = true) -> void:
	var def: Dictionary = game.DEFS[kind]
	var node: Node3D = game.make_building(kind)
	var center: Vector3 = game._building_center(cell, def, 0)
	node.position = Vector3(center.x, game.island.terrain_height_at(center.x, center.z), center.z)
	game.add_child(node)
	var duration := 0.0 if complete else float(def.get("construction_minutes", 10.0))
	game.buildings[cell] = {
		"type": kind, "node": node, "progress": 0.0, "pending": 0, "coin": null,
		"level": 1, "rotation": 0, "construction_start": game._current_game_minute(),
		"construction_duration": duration, "construction_complete": complete,
		"construction_notified": complete, "bridge": false
	}
	for c in game._building_cells(cell, def, 0):
		game.occupied[c] = true
		game.cell_to_primary[c] = cell

func check_installed_fiche(game, cell: Vector2i, label: String) -> void:
	game._open_placed_info(cell)
	check_value(game.build_info_panel.visible, "fenêtre visible " + label)
	check_value(not game.build_info_details.text.is_empty(), "contenu présent " + label)
	check_value(not game.build_info_details.text.contains("Coût :"), "pas de prix d'achat " + label)
	check_value(not game.build_info_details.text.contains("XP à la construction"), "pas de XP d'achat " + label)
	check_value(not game.build_info_details.text.contains("Disponible au niveau"), "pas de condition de déblocage " + label)
	check_value(game.build_info_action_button.text != "PLACER", "pas de bouton placer " + label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.level = 100
	game.population = 100
	game.bonheur = 80
	game.argent = 100000000
	game._show_build_info("epicerie")
	check_value(game.build_info_panel.visible and game.build_info_action_button.text == "PLACER", "préconstruction conserve PLACER")
	check_value(game.build_info_details.text.contains("Coût :"), "préconstruction conserve le prix")
	game._close_build_info()
	check_value(not game.build_info_panel.visible and game.menu_panel.visible, "retour préconstruction au menu")
	var entries := [
		["petite_maison_classique", Vector2i(200, 200)],
		["residence_traditionnelle", Vector2i(220, 200)],
		["epicerie", Vector2i(240, 200)],
		["eolienne", Vector2i(260, 200)],
		["chateau_eau", Vector2i(280, 200)],
		["caserne_pompiers", Vector2i(300, 200)],
		["urban_000", Vector2i(320, 200)],
		["peche_petit", Vector2i(340, 200)],
		["mairie", Vector2i(200, 230)],
		["route", Vector2i(240, 230)]
	]
	for entry in entries:
		register_building(game, str(entry[0]), entry[1])
	for entry in entries:
		check_installed_fiche(game, entry[1], str(entry[0]))
	game._open_placed_info(Vector2i(200, 200))
	check_value(game.build_info_details.text.contains("Capacité maximale"), "capacité maison")
	check_value(game.build_info_details.text.contains("Habitants installés"), "occupation maison")
	check_value(game.build_info_details.text.contains("Consommation"), "consommation maison")
	game._open_placed_info(Vector2i(220, 200))
	check_value(game.build_info_details.text.contains("appartements"), "appartements résidence")
	game._open_placed_info(Vector2i(240, 200))
	check_value(game.build_info_details.text.contains("Recette actuelle"), "recette commerce")
	check_value(game.build_info_details.text.contains("Charges journalières"), "charges commerce")
	check_value(game.build_info_details.text.contains("Bénéfice net estimé"), "net commerce")
	game._open_placed_info(Vector2i(260, 200))
	check_value(game.build_info_details.text.contains("Production"), "production éolienne")
	check_value(game.build_info_details.text.contains("Efficacité"), "efficacité éolienne")
	game._open_placed_info(Vector2i(280, 200))
	check_value(game.build_info_details.text.contains("Approvisionnement"), "approvisionnement château eau")
	check_value(game.build_info_details.text.contains("Capacité de stockage"), "stockage château eau")
	game._open_placed_info(Vector2i(300, 200))
	check_value(game.build_info_details.text.contains("Capacité de ce bâtiment"), "capacité caserne")
	check_value(game.build_info_details.text.contains("Population couverte"), "couverture caserne")
	game._open_placed_info(Vector2i(320, 200))
	check_value(game.build_info_details.text.contains("Aménagement") or game.build_info_details.text.contains("Charges"), "aménagement urbain")
	game._open_placed_info(Vector2i(340, 200))
	check_value(game.build_info_details.text.contains("Capacité maximale"), "résidence côtière")
	game._open_placed_info(Vector2i(200, 230))
	check_value(game.build_info_details.text.contains("Population"), "synthèse mairie")
	check_value(game.build_info_action_button.text == "TABLEAU DE BORD", "action tableau de bord")
	game._on_build_info_action_pressed()
	check_value(game.info_panel.visible and not game.build_info_panel.visible, "tableau de bord conservé")
	game._close_info()
	game._open_placed_info(Vector2i(240, 200))
	game._on_build_info_action_pressed()
	check_value(game.info_panel.visible and not game.build_info_panel.visible, "gestion commerce conservée")
	game._close_info()
	game._open_placed_info(Vector2i(240, 230))
	check_value(game.build_info_details.text.contains("Raccordement"), "fiche route")
	check_value(game.build_info_action_button.text == "MODIFIER LA VOIRIE", "action voirie")
	game._on_build_info_action_pressed()
	check_value(game.road_edit_mode and not game.build_info_panel.visible, "édition voirie conservée")
	game._exit_road_edit_mode()
	register_building(game, "petite_maison_classique", Vector2i(260, 230), false)
	game._open_placed_info(Vector2i(260, 230))
	check_value(game.build_info_details.text.contains("EN CONSTRUCTION"), "état chantier")
	check_value(game.build_info_details.text.contains("Avancement"), "progression chantier")
	game.buildings[Vector2i(260, 230)]["construction_complete"] = true
	game._refresh_placed_info()
	check_value(not game.build_info_details.text.contains("EN CONSTRUCTION"), "fin chantier actualisée")
	game._close_build_info()
	for cell in game.buildings.keys():
		var b: Dictionary = game.buildings[cell]
		if b.get("node", null) != null and is_instance_valid(b["node"]):
			b["node"].queue_free()
		if b.get("coin", null) != null and is_instance_valid(b["coin"]):
			b["coin"].queue_free()
	game.buildings.clear()
	game.occupied.clear()
	game.cell_to_primary.clear()
	register_building(game, "petite_maison_classique", Vector2i(250, 250))
	var double_cell := Vector2i(250, 250)
	var center: Vector3 = game._building_center(double_cell, game.DEFS["petite_maison_classique"], 0)
	game.pivot.position = Vector3(center.x, 0, center.z)
	game._update_camera()
	game.mode = "explorer"
	game.last_tap_cell = Vector2i(-1, -1)
	game.last_tap_time = 0.0
	await process_frame
	var screen_pos: Vector2 = game.camera.unproject_position(game.buildings[double_cell]["node"].global_position + Vector3(0, 1.0, 0))
	game.handle_tap(screen_pos)
	game.handle_tap(screen_pos)
	check_value(game.build_info_panel.visible, "double-clic ouvre la fiche blanche")
	check_value(game.build_info_placed_cell == double_cell, "double-clic identifie le bon objet")
	game.save_game()
	game.load_game()
	await process_frame
	check_value(game.buildings.has(double_cell), "bâtiment conservé après sauvegarde")
	game._open_placed_info(double_cell)
	check_value(game.build_info_panel.visible and not game.build_info_details.text.is_empty(), "fiche après rechargement")
	var river_cell := Vector2i(270, 250)
	game.rivers[river_cell] = {"cells": [river_cell, river_cell + Vector2i(1, 0), river_cell + Vector2i(0, 1), river_cell + Vector2i(1, 1)], "node": null, "rotation": 0}
	game._open_placed_info(river_cell)
	check_value(game.build_info_panel.visible, "fiche rivière visible")
	check_value(game.build_info_details.text.contains("Rivière tracée : 4 cases"), "cases rivière réelles")
	check_value(not game.build_info_action_button.visible, "rivière sans action achat")
	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("BUILDING_INFO_WINDOWS_TESTS_OK")
	quit(0 if failures.is_empty() else 1)
