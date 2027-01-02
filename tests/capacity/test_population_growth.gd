extends SceneTree

const Population = preload("res://scripts/population_config.gd")
var failures: Array[String] = []

func check_value(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)

func _initialize() -> void:
	var optimal := Population.calculate_growth(0.0, 30.0, 780, 100, 1.0, 20, 0)
	check_value(int(optimal["arrivals"]) >= 1, "une ville avec 780 places libres doit attirer des habitants")
	check_value(float(optimal["rate"]) > 0.0, "taux optimal positif")

	var first := Population.calculate_growth(0.0, 15.0, 100, 100, 1.0, 1, 0)
	check_value(int(first["arrivals"]) == 0, "la fraction initiale ne doit pas être arrondie")
	check_value(float(first["progress"]) > 0.0, "la fraction doit être conservée")
	var second := Population.calculate_growth(float(first["progress"]), 15.0, 100, 100, 1.0, 1, 0)
	check_value(int(second["arrivals"]) >= 1, "les fractions accumulées doivent produire une arrivée")

	var full := Population.calculate_growth(0.0, 1000.0, 1, 100, 1.0, 1, 0)
	check_value(int(full["arrivals"]) == 1, "la capacité libre doit limiter les arrivées")
	check_value(is_zero_approx(float(full["progress"])), "la progression doit être remise à zéro à capacité pleine")

	var slow := Population.growth_rate(100, 70, 1.0, 1, 0)
	var normal := Population.growth_rate(100, 90, 1.0, 1, 0)
	check_value(slow > 0.0 and slow < normal, "le bonheur 60-79 doit ralentir sans bloquer")
	check_value(Population.growth_rate(100, 50, 1.0, 1, 0) == 0.0, "le bonheur inférieur à 60 ne doit pas faire croître")
	check_value(Population.growth_rate(100, 100, 0.0, 1, 0) == 0.0, "des services insuffissants doivent bloquer la croissance")
	check_value(Population.growth_rate(0, 100, 1.0, 1, 0) == 0.0, "aucune place libre ne doit bloquer la croissance")

	var burst := Population.calculate_growth(0.0, 10000.0, 780, 100, 1.0, 20, 0)
	check_value(int(burst["arrivals"]) <= Population.MAX_ARRIVALS_PER_UPDATE, "une longue absence ne doit pas produire une salve illimitée")

	if failures.is_empty():
		print("POPULATION_GROWTH_TESTS_OK")
		quit(0)
	else:
		printerr("POPULATION_GROWTH_TESTS_FAILED: %d" % failures.size())
		quit(1)
