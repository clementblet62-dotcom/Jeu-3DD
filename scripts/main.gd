extends Node3D

const COIN_COUNT := 8
const ARENA_HALF := 9.0

var player: CharacterBody3D
var coins: Array[MeshInstance3D] = []
var score := 0
var score_label: Label


func _ready() -> void:
	_setup_environment()
	_setup_ground()
	_setup_light()
	player = preload("res://scripts/player.gd").new()
	add_child(player)
	_setup_coins()
	_setup_ui()


func _setup_environment() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.53, 0.75, 0.95)
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	add_child(world_environment)


func _setup_ground() -> void:
	var ground := MeshInstance3D.new()
	var ground_mesh := BoxMesh.new()
	ground_mesh.size = Vector3(20, 0.5, 20)
	ground.mesh = ground_mesh
	ground.position = Vector3(0, -0.25, 0)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.35, 0.65, 0.35)
	ground.material_override = material
	add_child(ground)


func _setup_light() -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-50, -30, 0)
	light.shadow_enabled = true
	add_child(light)


func _setup_coins() -> void:
	for i in COIN_COUNT:
		var coin := MeshInstance3D.new()
		var coin_mesh := CylinderMesh.new()
		coin_mesh.top_radius = 0.4
		coin_mesh.bottom_radius = 0.4
		coin_mesh.height = 0.12
		coin.mesh = coin_mesh
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(1.0, 0.84, 0.0)
		coin.material_override = material
		coin.position = _random_position()
		add_child(coin)
		coins.append(coin)


func _random_position() -> Vector3:
	return Vector3(
		randf_range(-ARENA_HALF, ARENA_HALF),
		0.5,
		randf_range(-ARENA_HALF, ARENA_HALF)
	)


func _setup_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	score_label = Label.new()
	score_label.position = Vector2(24, 16)
	score_label.add_theme_font_size_override("font_size", 40)
	layer.add_child(score_label)
	_update_score_label()

	var instructions := Label.new()
	instructions.text = "Glisse ton doigt pour te deplacer et ramasse les pieces !"
	instructions.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	instructions.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	instructions.add_theme_font_size_override("font_size", 24)
	layer.add_child(instructions)


func _process(delta: float) -> void:
	for coin in coins:
		coin.rotate_y(delta * 3.0)
		if player.global_position.distance_to(coin.global_position) < 1.2:
			score += 1
			coin.position = _random_position()
			_update_score_label()


func _update_score_label() -> void:
	score_label.text = "Score : %d" % score
