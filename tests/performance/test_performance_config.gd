extends SceneTree

const PerformanceConfig = preload("res://scripts/performance_config.gd")
var game
var failures: Array[String] = []

func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	check_value(PerformanceConfig.default_fps("balanced", true) == 30, "mobile équilibré à 30 FPS")
	check_value(PerformanceConfig.default_fps("balanced", false) == 60, "PC équilibré à 60 FPS")
	check_value(PerformanceConfig.default_fps("economie", false) == 30, "économie à 30 FPS")
	check_value(PerformanceConfig.default_fps("quality", false) == 60, "qualité à 60 FPS")
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	check_value(game.performance_profile_option != null, "sélecteur de profil présent")
	check_value(game.performance_fps_option != null, "sélecteur FPS présent")
	game.performance_profile = "economie"
	game.performance_fps_mode = "auto"
	game._apply_performance_profile()
	check_value(Engine.max_fps == 30, "le profil économie limite à 30 FPS")
	check_value(is_equal_approx(game._performance_interval(1.0), 2.0), "les traitements secondaires sont espacés")
	check_value(is_equal_approx(game.performance_light.directional_shadow_max_distance, 70.0), "ombres économiques appliquées")
	game._set_application_active(false)
	check_value(not game.application_active, "la suspension arrière-plan est active")
	check_value(not RenderingServer.render_loop_enabled, "le rendu est suspendu en arrière-plan")
	game._set_application_active(true)
	check_value(game.application_active and RenderingServer.render_loop_enabled, "la reprise restaure le rendu")
	game.performance_profile = "economie"
	game.performance_fps_mode = "60"
	game.save_game()
	game.load_game()
	await process_frame
	check_value(game.performance_profile == "economie", "le profil est sauvegardé")
	check_value(game.performance_fps_mode == "60", "la limite FPS est sauvegardée")
	check_value(Engine.max_fps == 60, "la limite FPS restaurée est appliquée")
	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("PERFORMANCE_CONFIG_TESTS_OK")
		quit(0)
	else:
		printerr("PERFORMANCE_CONFIG_TESTS_FAILED: %d" % failures.size())
		quit(1)
