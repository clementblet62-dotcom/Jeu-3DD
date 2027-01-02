extends SceneTree

var failures: Array[String] = []


func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	check_value(game.tutorial_active, "tutoriel actif sur une nouvelle partie")
	game._tutorial_skip()
	check_value(not game.tutorial_active, "PASSER termine le tutoriel")
	check_value(not game.tutorial_panel.visible, "PASSER masque le panneau")
	var skipped_step: int = game.tutorial_step
	game._tutorial_skip()
	check_value(game.tutorial_step == skipped_step, "PASSER inactif ne change plus l’étape")
	game._restart_tutorial()
	check_value(game.tutorial_active and game.tutorial_panel.visible, "redémarrage du tutoriel")
	check_value(game.tutorial_step == 0, "redémarrage à la première étape")
	game._tutorial_next()
	check_value(game.tutorial_step == 1, "navigation suivante conservée")
	game._tutorial_skip()
	check_value(not game.tutorial_active and not game.tutorial_panel.visible, "PASSER après navigation")
	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("TUTORIAL_SKIP_TESTS_OK")
		quit(0)
	else:
		printerr("TUTORIAL_SKIP_TESTS_FAILED: %d" % failures.size())
		quit(1)
