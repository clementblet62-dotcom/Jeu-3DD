extends Node3D


func _ready() -> void:
	var ground := MeshInstance3D.new()
	var ground_mesh := BoxMesh.new()
	ground_mesh.size = Vector3(20, 0.5, 20)
	ground.mesh = ground_mesh
	ground.position = Vector3(0, -0.25, 0)
	add_child(ground)

	var camera := Camera3D.new()
	camera.position = Vector3(0, 8, 10)
	camera.rotation_degrees = Vector3(-35, 0, 0)
	add_child(camera)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-50, -30, 0)
	add_child(light)

	print("Jeu 3DD : scene de base chargee.")
