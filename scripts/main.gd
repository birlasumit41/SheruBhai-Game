extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
var mission_label: Label

func _ready() -> void:
	_configure_input()
	_build_world()
	_spawn_player()
	_build_hud()

func _configure_input() -> void:
	var bindings := {
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"move_forward": [KEY_W, KEY_UP],
		"move_back": [KEY_S, KEY_DOWN]
	}
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for keycode in bindings[action]:
			var key_event := InputEventKey.new()
			key_event.physical_keycode = keycode
			InputMap.action_add_event(action, key_event)

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.62, 0.69, 0.82)
	environment.ambient_light_energy = 0.7
	world_env.environment = environment
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -28, 0)
	sun.light_energy = 1.15
	add_child(sun)

	_add_box("Ground", Vector3(0, -0.35, 0), Vector3(100, 0.5, 100), Color(0.22, 0.34, 0.25), true)
	_add_box("Main road", Vector3(0, -0.08, 0), Vector3(12, 0.08, 90), Color(0.12, 0.14, 0.18), false)
	_add_box("Cross road", Vector3(0, -0.07, -18), Vector3(75, 0.08, 10), Color(0.12, 0.14, 0.18), false)

	for i in range(6):
		var z := -32.0 + float(i) * 12.0
		_add_box("Left building %d" % i, Vector3(-15, 0, z), Vector3(9, 5 + float(i % 3) * 2, 8), Color(0.35, 0.39, 0.52), true)
		_add_box("Right building %d" % i, Vector3(15, 0, z - 4), Vector3(9, 6 + float((i + 1) % 3) * 2, 8), Color(0.48, 0.36, 0.31), true)

	_add_box("Mission plaza", Vector3(0, 0.02, -28), Vector3(7, 0.12, 7), Color(0.56, 0.43, 0.22), false)
	_add_marker(Vector3(0, 0.3, -28))

func _add_box(label: String, at: Vector3, size: Vector3, color: Color, solid: bool) -> void:
	var root: Node3D = StaticBody3D.new() if solid else Node3D.new()
	root.name = label
	root.position = at
	add_child(root)
	var mesh := BoxMesh.new()
	mesh.size = size
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	visual.material_override = mat
	root.add_child(visual)
	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		root.add_child(collision)

func _add_marker(at: Vector3) -> void:
	var mission_area := Area3D.new()
	mission_area.name = "GoldenPlazaMission"
	mission_area.position = at
	mission_area.collision_layer = 0
	mission_area.collision_mask = 1
	var trigger_shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 2.4
	trigger_shape.shape = sphere
	mission_area.add_child(trigger_shape)
	mission_area.body_entered.connect(_on_mission_area_body_entered)
	add_child(mission_area)

	var marker := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.7
	mesh.bottom_radius = 0.7
	mesh.height = 0.12
	marker.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.72, 0.18)
	mat.emission_enabled = true
	mat.emission = Color(0.7, 0.35, 0.04)
	marker.material_override = mat
	mission_area.add_child(marker)

func _on_mission_area_body_entered(body: Node3D) -> void:
	if body.name == "Player" and mission_label != null:
		mission_label.text = "MISSION COMPLETE  •  Golden plaza discovered!"

func _spawn_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PlayerScript)
	player.position = Vector3(0, 0.1, 8)
	add_child(player)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(20, 18)
	panel.custom_minimum_size = Vector2(320, 68)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var title := Label.new()
	title.text = "SHERU BHAI  •  CITY EXPLORER"
	title.add_theme_font_size_override("font_size", 18)
	column.add_child(title)
	mission_label = Label.new()
	mission_label.text = "MISSION 01  •  Explore the golden plaza"
	mission_label.add_theme_font_size_override("font_size", 13)
	column.add_child(mission_label)

	var controls := HBoxContainer.new()
	controls.position = Vector2(24, -170)
	controls.anchor_top = 1.0
	controls.anchor_bottom = 1.0
	controls.add_theme_constant_override("separation", 8)
	layer.add_child(controls)
	for action in ["move_left", "move_back", "move_forward", "move_right"]:
		var button := Button.new()
		button.custom_minimum_size = Vector2(66, 66)
		button.text = {"move_left":"◀", "move_back":"▼", "move_forward":"▲", "move_right":"▶"}[action]
		button.add_theme_font_size_override("font_size", 24)
		button.button_down.connect(_press_action.bind(action))
		button.button_up.connect(_release_action.bind(action))
		controls.add_child(button)

func _press_action(action: String) -> void:
	Input.action_press(action)

func _release_action(action: String) -> void:
	Input.action_release(action)
