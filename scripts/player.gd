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
var vehicle_wheels: Array[MeshInstance3D] = []
var front_wheel_pivots: Array[Node3D] = []
var steering_angle: float = 0.0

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
	# Original 3D gentleman protagonist. The final character name is intentionally undecided.
	avatar_root = Node3D.new()
	avatar_root.name = "OriginalGentlemanCharacter"
	add_child(avatar_root)

	var suit := _material(Color(0.035, 0.045, 0.075), 0.42, 0.12)
	var shirt := _material(Color(0.91, 0.9, 0.84), 0.62)
	var pants := _material(Color(0.045, 0.052, 0.075), 0.55)
	var skin := _material(Color(0.66, 0.43, 0.29), 0.72)
	var hair := _material(Color(0.025, 0.022, 0.02), 0.58)
	var shoes := _material(Color(0.018, 0.02, 0.026), 0.22, 0.28)
	var gold := _material(Color(0.88, 0.64, 0.24), 0.24, 0.72)
	var tie_material := _material(Color(0.32, 0.035, 0.055), 0.38, 0.08)
	var face_detail := _material(Color(0.045, 0.035, 0.03), 0.48)

	# Tailored dark jacket, white shirt and burgundy tie.
	_capsule(avatar_root, Vector3(0, 1.22, 0), 0.36, 0.98, suit, "Tailored suit jacket")
	_capsule(avatar_root, Vector3(0, 0.72, 0), 0.29, 0.48, pants, "Suit trousers")
	_capsule(avatar_root, Vector3(0, 1.72, 0), 0.105, 0.22, skin, "Neck")
	var shirt_front := BoxMesh.new()
	shirt_front.size = Vector3(0.25, 0.62, 0.075)
	_mesh(avatar_root, shirt_front, Vector3(0, 1.25, -0.326), shirt, "White shirt front")
	var tie_mesh := BoxMesh.new()
	tie_mesh.size = Vector3(0.105, 0.48, 0.075)
	_mesh(avatar_root, tie_mesh, Vector3(0, 1.22, -0.382), tie_material, "Burgundy tie")
	var tie_knot := BoxMesh.new()
	tie_knot.size = Vector3(0.12, 0.11, 0.08)
	_mesh(avatar_root, tie_knot, Vector3(0, 1.52, -0.38), tie_material, "Tie knot")
	var lapel_mesh := BoxMesh.new()
	lapel_mesh.size = Vector3(0.13, 0.48, 0.07)
	var left_lapel := _mesh(avatar_root, lapel_mesh, Vector3(-0.16, 1.43, -0.355), suit, "Left jacket lapel")
	left_lapel.rotation.z = -0.28
	var right_lapel := _mesh(avatar_root, lapel_mesh, Vector3(0.16, 1.43, -0.355), suit, "Right jacket lapel")
	right_lapel.rotation.z = 0.28
	for y in [1.12, 1.28]:
		var button_mesh := SphereMesh.new()
		button_mesh.radius = 0.025
		button_mesh.height = 0.05
		_mesh(avatar_root, button_mesh, Vector3(0.19, y, -0.355), gold, "Jacket button")

	# Face, neat swept hair and subtle facial features.
	_sphere(avatar_root, Vector3(0, 1.98, 0), 0.245, skin, "Head")
	var hair_cap := _sphere(avatar_root, Vector3(0, 2.12, 0.018), 0.255, hair, "Swept hairstyle")
	hair_cap.scale = Vector3(1.0, 0.62, 1.0)
	_sphere(avatar_root, Vector3(-0.25, 1.98, 0), 0.07, skin, "Left ear")
	_sphere(avatar_root, Vector3(0.25, 1.98, 0), 0.07, skin, "Right ear")
	var eye_mesh := SphereMesh.new()
	eye_mesh.radius = 0.025
	eye_mesh.height = 0.05
	_mesh(avatar_root, eye_mesh, Vector3(-0.085, 2.015, -0.226), face_detail, "Left eye")
	_mesh(avatar_root, eye_mesh, Vector3(0.085, 2.015, -0.226), face_detail, "Right eye")
	var nose_mesh := SphereMesh.new()
	nose_mesh.radius = 0.035
	nose_mesh.height = 0.07
	_mesh(avatar_root, nose_mesh, Vector3(0, 1.96, -0.245), skin, "Nose")
	var beard := _sphere(avatar_root, Vector3(0, 1.84, -0.055), 0.17, hair, "Neat short beard")
	beard.scale = Vector3(0.9, 0.48, 0.78)

	# Gold watch and cuff details.
	var watch_box := BoxMesh.new()
	watch_box.size = Vector3(0.13, 0.1, 0.14)
	_mesh(avatar_root, watch_box, Vector3(-0.42, 0.92, -0.01), gold, "Gold wristwatch")

	# Pivoted arms and legs provide a readable walk/run cycle.
	left_arm = Node3D.new()
	left_arm.position = Vector3(-0.40, 1.52, 0)
	avatar_root.add_child(left_arm)
	_capsule(left_arm, Vector3(0, -0.27, 0), 0.12, 0.68, suit, "Left suit sleeve")
	_sphere(left_arm, Vector3(0, -0.62, 0), 0.105, skin, "Left hand")
	right_arm = Node3D.new()
	right_arm.position = Vector3(0.40, 1.52, 0)
	avatar_root.add_child(right_arm)
	_capsule(right_arm, Vector3(0, -0.27, 0), 0.12, 0.68, suit, "Right suit sleeve")
	_sphere(right_arm, Vector3(0, -0.62, 0), 0.105, skin, "Right hand")

	left_leg = Node3D.new()
	left_leg.position = Vector3(-0.16, 0.62, 0)
	avatar_root.add_child(left_leg)
	_capsule(left_leg, Vector3(0, -0.25, 0), 0.14, 0.68, pants, "Left trouser leg")
	_capsule(left_leg, Vector3(0, -0.57, -0.07), 0.12, 0.25, shoes, "Left polished shoe")
	right_leg = Node3D.new()
	right_leg.position = Vector3(0.16, 0.62, 0)
	avatar_root.add_child(right_leg)
	_capsule(right_leg, Vector3(0, -0.25, 0), 0.14, 0.68, pants, "Right trouser leg")
	_capsule(right_leg, Vector3(0, -0.57, -0.07), 0.12, 0.25, shoes, "Right polished shoe")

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
			var wheel_pivot := Node3D.new()
			wheel_pivot.position = Vector3(x, 0.35, z)
			vehicle_visual.add_child(wheel_pivot)
			var wheel := _mesh(wheel_pivot, wheel_mesh, Vector3.ZERO, _material(Color(0.02, 0.025, 0.03)), "Wheel")
			wheel.rotation.z = PI / 2.0
			vehicle_wheels.append(wheel)
			if z < 0.0:
				front_wheel_pivots.append(wheel_pivot)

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
	if vehicle_mode:
		var travel_speed := Vector2(velocity.x, velocity.z).length()
		var steering_target := -input_2d.x * 0.42 if travel_speed > 0.15 else 0.0
		steering_angle = lerp(steering_angle, steering_target, 1.0 - exp(-10.0 * delta))
		for pivot in front_wheel_pivots:
			pivot.rotation.y = steering_angle
		for wheel in vehicle_wheels:
			wheel.rotation.x += travel_speed * delta * 0.9
	else:
		steering_angle = 0.0
		for pivot in front_wheel_pivots:
			pivot.rotation.y = lerp_angle(pivot.rotation.y, 0.0, 1.0 - exp(-10.0 * delta))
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
