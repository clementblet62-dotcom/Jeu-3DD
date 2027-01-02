extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.argent = 123456
	game.save_game()
	var file := FileAccess.open(game.SAVE_PATH, FileAccess.READ)
	var parsed: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	parsed["save_version"] = 1
	parsed["argent"] = 123456
	file = FileAccess.open(game.SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(parsed))
	file.close()
	game.argent = 999
	game.load_game()
	await process_frame
	if game.argent == 123456:
		print("LEGACY_BALANCE_TEST_OK")
		game.queue_free()
		await process_frame
		quit(0)
	else:
		printerr("FAIL: ancien solde recalculé: %d" % game.argent)
		game.queue_free()
		await process_frame
		quit(1)
