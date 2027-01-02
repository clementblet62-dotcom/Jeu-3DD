extends SceneTree

var game
var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)


func inspect_buttons(node: Node) -> void:
	for child in node.get_children():
		if child is Button and child.visible:
			check_value(child.icon != null, "icône manquante sur « %s »" % child.text)
			check_value(child.text != "Explorer", "bouton Explorer encore présent")
		inspect_buttons(child)


func _run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game._toggle_menu(true)
	check_value(game.menu_panel.visible, "ouverture du menu")
	check_value(game.category_band != null and game.category_band.visible, "bande de catégories")
	var band_style: StyleBoxFlat = game.category_band.get_theme_stylebox("panel")
	check_value(is_equal_approx(band_style.bg_color.r, 1.0) and is_equal_approx(band_style.bg_color.g, 1.0) and is_equal_approx(band_style.bg_color.b, 1.0), "bande blanche")
	var frame_style: StyleBoxFlat = game.menu_panel.get_theme_stylebox("panel")
	check_value(frame_style.bg_color.r < 0.2, "cadre extérieur noir")
	check_value(not game.category_buttons.is_empty(), "catégories présentes")
	for key in game.category_buttons:
		var button: Button = game.category_buttons[key]
		check_value(button.icon != null, "icône catégorie " + str(key))
	inspect_buttons(game.menu_panel)
	game._select_category("service")
	inspect_buttons(game.menu_panel)
	game._show_residence_groups()
	inspect_buttons(game.menu_panel)
	game._select_residence_group("small")
	inspect_buttons(game.menu_panel)
	game._show_urban_groups()
	inspect_buttons(game.menu_panel)
	game._select_urban_group("transport")
	inspect_buttons(game.menu_panel)
	game._show_coastal_groups()
	inspect_buttons(game.menu_panel)
	game._select_coastal_group("maison")
	inspect_buttons(game.menu_panel)
	game._show_public_service_groups()
	inspect_buttons(game.menu_panel)
	game._select_public_service_group("pompiers")
	inspect_buttons(game.menu_panel)
	game._show_utility_groups()
	inspect_buttons(game.menu_panel)
	game._select_utility_group("electricity")
	inspect_buttons(game.menu_panel)
	game._select_category("voirie")
	var selected: Button = game.category_buttons["voirie"]
	var selected_style: StyleBoxFlat = selected.get_theme_stylebox("normal")
	check_value(selected_style.border_width_left == 4, "indicateur de catégorie sélectionnée")
	game._toggle_menu(false)
	check_value(not game.menu_panel.visible, "fermeture du menu")
	if failures.is_empty():
		print("MENU_REDESIGN_TESTS_OK")
		quit(0)
	else:
		printerr("MENU_REDESIGN_TESTS_FAILED: %d" % failures.size())
		quit(1)
