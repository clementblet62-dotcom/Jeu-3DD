extends SceneTree

var game
var failures: Array[String] = []


func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	var stack: VBoxContainer = game.notification_stack
	game._update_objective_label()
	check_value(game.obj_label.visible and game.obj_label.text.contains("Objectif"), "objective visible pendant une quête active")
	var initial_notifications := stack.get_child_count()
	game._message("Message normal")
	check_value(not game.message_label.visible, "message masqué avec pile active")
	check_value(stack.get_child_count() > initial_notifications, "message ajouté à la pile active")
	game._set_selected("Sélection normale")
	check_value(not game.selected_label.visible, "sélection masquée avec pile active")
	check_value(not game.info_label.visible and game.info_label.text.is_empty(), "libellé info inutilisé resté masqué")
	for obj in game.objectives:
		obj["done"] = true
	game._update_objective_label()
	check_value(not game.obj_label.visible and game.obj_label.text.is_empty(), "objectif terminé masqué sans libellé persistant")
	game.objectives[0]["done"] = false
	game._update_objective_label()
	stack.visible = false
	game.notification_stack = null
	game._message("Message de repli")
	check_value(game.message_label.visible and game.message_label.text == "Message de repli", "message visible sans pile")
	check_value(not game.selected_label.visible and not game.notification_label.visible, "un seul libellé de repli visible")
	game._set_selected("Sélection de repli")
	check_value(game.selected_label.visible and game.selected_label.text == "Sélection de repli", "sélection visible sans pile")
	check_value(not game.message_label.visible and not game.notification_label.visible, "nouvelle sélection remplace le repli précédent")
	game._push_notification("Notification directe")
	check_value(game.message_label.visible and game.message_label.text == "Notification directe", "notification directe utilise le repli message")
	check_value(not game.selected_label.visible, "notification directe ne superpose pas la sélection")
	var coin := Sprite3D.new()
	coin.visible = true
	game.add_child(coin)
	var pending_cell := Vector2i(1, 1)
	game.buildings[pending_cell] = {
		"type": "epicerie", "pending": 25, "coin": coin, "revenue_owner": "municipal",
		"pending_private_expenses": 0.0, "pending_fiscal_tax": 0
	}
	game.notification_shown_count = -1
	game.notification_shown_total = -1
	game.notification_shown_private_total = 0.0
	game._update_notification()
	check_value(game.notification_label.visible and game.notification_label.text.contains("régulariser"), "notification de revenus visible sans pile")
	check_value(not game.message_label.visible and not game.selected_label.visible, "notification de revenus sans superposition")
	game.buildings[pending_cell]["pending"] = 0
	coin.visible = false
	game._update_notification()
	check_value(not game.notification_label.visible and game.notification_label.text.is_empty(), "notification de revenus masquée sans contenu")
	game._message("")
	check_value(not game.message_label.visible and game.message_label.text.is_empty(), "message vide masqué")
	for touch in [false, true]:
		game.last_input_touch = touch
		game._message("Repli tactile" if touch else "Repli souris")
		check_value(game.message_label.visible and not game.selected_label.visible, "transition de repli souris/tactile")
	game.notification_stack = stack
	stack.visible = true
	game._message("Message normal restauré")
	check_value(not game.message_label.visible, "pile restaurée masque les replis")
	game.buildings.erase(pending_cell)
	coin.queue_free()
	game.queue_free()
	await process_frame
	await process_frame
	if failures.is_empty():
		print("FALLBACK_LABELS_TESTS_OK")
		quit(0)
	else:
		printerr("FALLBACK_LABELS_TESTS_FAILED: %d" % failures.size())
		quit(1)
