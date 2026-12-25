extends CharacterBody3D

@export var move_speed: float = 6.5
@export var acceleration: float = 24.0
@export var gravity: float = 18.0
@export var mouse_sensitivity: float = 0.0065
@export var turn_response: float = 13.0

var camera_yaw: float = 0.0
var camera_pitch: float = -0.18
var camera_pivot: Node3D
var camera: Camera3D
var touch_look_active := false
var sprint_speed: float = 9.0
var vehicle_mode := false
var vehicle_visual: Node3D

func _ready() -> void:
	_build_placeholder_avatar()
	_build_camera()
	_build_vehicle_visual()

func _build_placeholder_avatar() -> void:
	# Original stylized lion mascot placeholder; not a likeness of a real person.
	var outfit := StandardMaterial3D.new()
	outfit.albedo_color = Color(0.91, 0.91, 0.96)
	outfit.roughness = 0.72
	var body_mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	body_mesh.mesh = capsule
	body_mesh.position.y = 0.9
	body_mesh.material_override = outfit
	add_child(body_mesh)

	var mane_material := StandardMaterial3D.new()
	mane_material.albedo_color = Color(0.78, 0.61, 0.31)
	var mane := MeshInstance3D.new()
	var mane_mesh := SphereMesh.new()
	mane_mesh.radius = 0.53
	mane_mesh.height = 1.06
	mane.mesh = mane_mesh
	mane.position = Vector3(0, 1.65, 0)
	mane.material_override = mane_material
	add_child(mane)

	var face_material := StandardMaterial3D.new()
	face_material.albedo_color = Color(0.94, 0.78, 0.53)
	var face := MeshInstance3D.new()
	var face_mesh := SphereMesh.new()
	face_mesh.radius = 0.36
	face_mesh.height = 0.72
	face.mesh = face_mesh
	face.position = Vector3(0, 1.68, -0.27)
	face.material_override = face_material
	add_child(face)

	var dark_material := StandardMaterial3D.new()
	dark_material.albedo_color = Color(0.035, 0.045, 0.065)
	var glasses := MeshInstance3D.new()
	var glasses_mesh := BoxMesh.new()
	glasses_mesh.size = Vector3(0.58, 0.13, 0.08)
	glasses.mesh = glasses_mesh
	glasses.position = Vector3(0, 1.78, -0.59)
	glasses.material_override = dark_material
	add_child(glasses)

	var gold_material := StandardMaterial3D.new()
	gold_material.albedo_color = Color(0.95, 0.66, 0.16)
	gold_material.metallic = 0.72
	var chain := MeshInstance3D.new()
	var chain_mesh := TorusMesh.new()
	chain_mesh.inner_radius = 0.34
	chain_mesh.outer_radius = 0.40
	chain.mesh = chain_mesh
	chain.position = Vector3(0, 1.22, 0)
	chain.material_override = gold_material
	add_child(chain)

	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 1.8
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = 0.9
	add_child(collider)

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.45, 0)
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 1.25, 5.2)
	camera.fov = 75.0
	camera.current = true
	camera_pivot.add_child(camera)
	camera_pivot.rotation.x = camera_pitch


func _build_vehicle_visual() -> void:
	vehicle_visual = Node3D.new()
	vehicle_visual.name = "DriveableCarVisual"
	vehicle_visual.visible = false
	add_child(vehicle_visual)
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.72, 0.08, 0.08)
	paint.metallic = 0.55
	paint.roughness = 0.25
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(2.0, 0.55, 3.6)
	body.mesh = body_mesh
	body.position.y = 0.62
	body.material_override = paint
	vehicle_visual.add_child(body)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.45, 0.65, 1.65)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 1.15, -0.15)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.04, 0.08, 0.12)
	cabin.material_override = glass
	vehicle_visual.add_child(cabin)
	for x in [-0.98, 0.98]:
		for z in [-1.12, 1.12]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.32
			wheel_mesh.bottom_radius = 0.32
			wheel_mesh.height = 0.2
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(x, 0.35, z)
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.02, 0.025, 0.03)
			wheel.material_override = rubber
			vehicle_visual.add_child(wheel)

func toggle_vehicle() -> void:
	vehicle_mode = not vehicle_mode
	for child in get_children():
		if child is MeshInstance3D:
			child.visible = not vehicle_mode
	vehicle_visual.visible = vehicle_mode
	move_speed = 11.0 if vehicle_mode else 5.5
	sprint_speed = 15.5 if vehicle_mode else 9.0
	camera.position.z = 6.2 if vehicle_mode else 5.2

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("interact"):
		toggle_vehicle()
	var input_2d := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var basis := camera_pivot.global_transform.basis
	var forward := -basis.z
	var right := basis.x
	var direction := (right * input_2d.x + forward * -input_2d.y)
	direction.y = 0.0
	direction = direction.normalized()

	var current_speed := sprint_speed if Input.is_action_pressed("sprint") else move_speed
	var target := direction * current_speed
	velocity.x = move_toward(velocity.x, target.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target.z, acceleration * delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	if direction.length() > 0.1:
		var desired_yaw := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, desired_yaw, 1.0 - exp(-turn_response * delta))
	move_and_slide()

func _input(event: InputEvent) -> void:
	# Reserve the lower edge for action buttons and the left side for movement.
	# Dragging the open right-hand play area rotates the third-person camera.
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_rotate_camera(event.relative)
	elif event is InputEventScreenDrag:
		var screen_size := get_viewport().get_visible_rect().size
		if event.position.x > screen_size.x * 0.43 and event.position.y < screen_size.y * 0.78:
			_rotate_camera(event.screen_relative)

func _rotate_camera(relative: Vector2) -> void:
	camera_yaw -= relative.x * mouse_sensitivity
	camera_pitch = clamp(camera_pitch - relative.y * mouse_sensitivity, -0.72, 0.12)
	camera_pivot.rotation = Vector3(camera_pitch, camera_yaw, 0.0)
