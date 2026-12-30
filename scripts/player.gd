extends CharacterBody3D

const SPEED := 5.0
const ARENA_HALF := 9.0
const JOYSTICK_RADIUS := 60.0

var direction := Vector2.ZERO
var joystick_center := Vector2.ZERO
var joystick_active := false


func _ready() -> void:
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	body.mesh = capsule
	body.position = Vector3(0, 1, 0)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.9, 0.3, 0.3)
	body.material_override = material
	add_child(body)

	var camera := Camera3D.new()
	camera.position = Vector3(0, 10, 12)
	camera.rotation_degrees = Vector3(-40, 0, 0)
	add_child(camera)
	camera.current = true


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			joystick_active = true
			joystick_center = event.position
			direction = Vector2.ZERO
		else:
			joystick_active = false
			direction = Vector2.ZERO
	elif event is InputEventMouseMotion and joystick_active:
		var offset: Vector2 = event.position - joystick_center
		direction = offset.limit_length(JOYSTICK_RADIUS) / JOYSTICK_RADIUS


func _physics_process(_delta: float) -> void:
	velocity = Vector3(direction.x, 0, direction.y) * SPEED
	move_and_slide()
	position.x = clampf(position.x, -ARENA_HALF, ARENA_HALF)
	position.z = clampf(position.z, -ARENA_HALF, ARENA_HALF)
