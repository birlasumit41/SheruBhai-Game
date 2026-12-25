extends CharacterBody3D

@export var move_speed: float = 6.0
@export var acceleration: float = 22.0
@export var gravity: float = 18.0
@export var mouse_sensitivity: float = 0.006
@export var turn_response: float = 12.0

var camera_yaw: float = 0.0
var camera_pitch: float = -0.16
var camera_pivot: Node3D
var camera: Camera3D
var sprint_speed: float = 9.0
var vehicle_mode := false
var vehicle_visual: Node3D
var avatar_root: Node3D
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var walk_phase: float = 0.0

func _ready() -> void:
	_build_avatar()
	_build_camera()
	_build_vehicle_visual()

func _material(color: Color, roughness_value: float = 0.72, metallic_value: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness_value
	material.metallic = metallic_value
	return material

func _mesh(parent: Node3D, mesh: Mesh, at: Vector3, material: Material, node_name: String) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = at
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _capsule(parent: Node3D, at: Vector3, radius: float, height: float, material: Material, node_name: String) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	return _mesh(parent, mesh, at, material, node_name)

func _sphere(parent: Node3D, at: Vector3, radius: float, material: Material, node_name: String) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	return _mesh(parent, mesh, at, material, node_name)

func _build_avatar() -> void:
	# Original stylized 3D human character; not a real-person likeness.
	avatar_root = Node3D.new()
	avatar_root.name = "SheruStyled3DCharacter"
	add_child(avatar_root)

	var shirt := _material(Color(0.88, 0.86, 0.78))
	var pants := _material(Color(0.10, 0.12, 0.17))
	var skin := _material(Color(0.66, 0.43, 0.29))
	var hair := _material(Color(0.035, 0.028, 0.025))
	var shoes := _material(Color(0.035, 0.035, 0.04))
	var gold := _material(Color(0.92, 0.65, 0.16), 0.24, 0.78)
	var shades := _material(Color(0.018, 0.025, 0.035), 0.18, 0.25)

	# Torso, waist and neck.
	_capsule(avatar_root, Vector3(0, 1.22, 0), 0.34, 0.92, shirt, "Ivory shirt")
	_capsule(avatar_root, Vector3(0, 0.72, 0), 0.29, 0.48, pants, "Dark trousers")
	_capsule(avatar_root, Vector3(0, 1.72, 0), 0.105, 0.22, skin, "Neck")

	# Head, hair, ears and a neat stylized beard.
	_sphere(avatar_root, Vector3(0, 1.98, 0), 0.245, skin, "Head")
	_sphere(avatar_root, Vector3(0, 2.12, 0.015), 0.255, hair, "Hair")
	_sphere(avatar_root, Vector3(-0.25, 1.98, 0), 0.075, skin, "Left ear")
	_sphere(avatar_root, Vector3(0.25, 1.98, 0), 0.075, skin, "Right ear")
	var beard := _sphere(avatar_root, Vector3(0, 1.84, -0.055), 0.19, hair, "Short beard")
	beard.scale = Vector3(0.9, 0.58, 0.78)

	# Sunglasses sit on the front (-Z) side of the face.
	var glasses_mesh := BoxMesh.new()
	glasses_mesh.size = Vector3(0.43, 0.085, 0.045)
	_mesh(avatar_root, glasses_mesh, Vector3(0, 2.015, -0.225), shades, "Sunglasses")
	var lens_mesh := BoxMesh.new()
	lens_mesh.size = Vector3(0.17, 0.09, 0.055)
	_mesh(avatar_root, lens_mesh, Vector3(-0.115, 2.015, -0.25), shades, "Left lens")
	_mesh(avatar_root, lens_mesh, Vector3(0.115, 2.015, -0.25), shades, "Right lens")

	# Gold chain and pendant.
	var chain_mesh := TorusMesh.new()
	chain_mesh.inner_radius = 0.20
	chain_mesh.outer_radius = 0.235
	var chain := _mesh(avatar_root, chain_mesh, Vector3(0, 1.48, -0.015), gold, "Gold chain")
	chain.rotation.x = 1.12
	var pendant_mesh := BoxMesh.new()
	pendant_mesh.size = Vector3(0.11, 0.14, 0.045)
	_mesh(avatar_root, pendant_mesh, Vector3(0, 1.30, -0.235), gold, "Gold pendant")

	# Pivoted arms allow a visible walk/run cycle.
	left_arm = Node3D.new()
	left_arm.position = Vector3(-0.40, 1.52, 0)
	avatar_root.add_child(left_arm)
	_capsule(left_arm, Vector3(0, -0.27, 0), 0.115, 0.68, shirt, "Left sleeve and arm")
	_sphere(left_arm, Vector3(0, -0.62, 0), 0.105, skin, "Left hand")
	right_arm = Node3D.new()
	right_arm.position = Vector3(0.40, 1.52, 0)
	avatar_root.add_child(right_arm)
	_capsule(right_arm, Vector3(0, -0.27, 0), 0.115, 0.68, shirt, "Right sleeve and arm")
	_sphere(right_arm, Vector3(0, -0.62, 0), 0.105, skin, "Right hand")

	left_leg = Node3D.new()
	left_leg.position = Vector3(-0.16, 0.62, 0)
	avatar_root.add_child(left_leg)
	_capsule(left_leg, Vector3(0, -0.25, 0), 0.14, 0.68, pants, "Left leg")
	_capsule(left_leg, Vector3(0, -0.57, -0.07), 0.12, 0.25, shoes, "Left shoe")
	right_leg = Node3D.new()
	right_leg.position = Vector3(0.16, 0.62, 0)
	avatar_root.add_child(right_leg)
	_capsule(right_leg, Vector3(0, -0.25, 0), 0.14, 0.68, pants, "Right leg")
	_capsule(right_leg, Vector3(0, -0.57, -0.07), 0.12, 0.25, shoes, "Right shoe")

	var shape := CapsuleShape3D.new()
	shape.radius = 0.36
	shape.height = 2.05
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = 1.02
	add_child(collider)

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.55, 0)
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 0.9, 5.6)
	camera.fov = 72.0
	camera.current = true
	camera_pivot.add_child(camera)
	_update_camera_pivot()

func _build_vehicle_visual() -> void:
	vehicle_visual = Node3D.new()
	vehicle_visual.name = "DriveableCarVisual"
	vehicle_visual.visible = false
	add_child(vehicle_visual)
	var paint := _material(Color(0.72, 0.08, 0.08), 0.25, 0.55)
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(2.0, 0.55, 3.6)
	_mesh(vehicle_visual, body_mesh, Vector3(0, 0.62, 0), paint, "Car body")
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.45, 0.65, 1.65)
	_mesh(vehicle_visual, cabin_mesh, Vector3(0, 1.15, -0.15), _material(Color(0.04, 0.08, 0.12)), "Car cabin")
	for x in [-0.98, 0.98]:
		for z in [-1.12, 1.12]:
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.32
			wheel_mesh.bottom_radius = 0.32
			wheel_mesh.height = 0.2
			var wheel := _mesh(vehicle_visual, wheel_mesh, Vector3(x, 0.35, z), _material(Color(0.02, 0.025, 0.03)), "Wheel")
			wheel.rotation.z = PI / 2.0

func toggle_vehicle() -> void:
	vehicle_mode = not vehicle_mode
	avatar_root.visible = not vehicle_mode
	vehicle_visual.visible = vehicle_mode
	move_speed = 11.0 if vehicle_mode else 6.0
	sprint_speed = 15.0 if vehicle_mode else 9.0
	camera.position.z = 7.0 if vehicle_mode else 5.6

func _physics_process(delta: float) -> void:
	var input_2d := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	# Calculate movement from a world-space camera yaw. The camera pivot is a
	# child of the turning player, so using its global basis here caused orbiting.
	var forward := Vector3(-sin(camera_yaw), 0.0, -cos(camera_yaw))
	var right := Vector3(cos(camera_yaw), 0.0, -sin(camera_yaw))
	var direction := right * input_2d.x + forward * -input_2d.y
	direction = direction.normalized() if direction.length() > 0.001 else Vector3.ZERO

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
		walk_phase += delta * (10.0 if current_speed > move_speed + 0.5 else 7.0)
	else:
		walk_phase = lerp(walk_phase, 0.0, min(delta * 8.0, 1.0))
	_update_walk_animation()
	_update_camera_pivot()
	move_and_slide()

func _update_walk_animation() -> void:
	var amount := clamp(Vector2(velocity.x, velocity.z).length() / max(sprint_speed, 0.01), 0.0, 1.0)
	var swing := sin(walk_phase) * 0.62 * amount
	left_arm.rotation.x = swing
	right_arm.rotation.x = -swing
	left_leg.rotation.x = -swing
	right_leg.rotation.x = swing

func _update_camera_pivot() -> void:
	if camera_pivot != null:
		camera_pivot.rotation = Vector3(camera_pitch, camera_yaw - rotation.y, 0.0)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_rotate_camera(event.relative)
	elif event is InputEventScreenDrag:
		var screen_size := get_viewport().get_visible_rect().size
		# Keep the left joystick/buttons and lower-right action buttons untouched.
		if event.position.x > screen_size.x * 0.43 and event.position.y < screen_size.y * 0.78:
			_rotate_camera(event.screen_relative)

func _rotate_camera(relative: Vector2) -> void:
	camera_yaw -= relative.x * mouse_sensitivity
	camera_pitch = clamp(camera_pitch - relative.y * mouse_sensitivity, -0.68, 0.10)
	_update_camera_pivot()
