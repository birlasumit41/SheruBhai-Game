extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
var mission_label: Label
var cash_label: Label
var progress_label: Label
var player_controller: Node
var mansion_inside := false
var mansion_button: Button

func _ready() -> void:
	_load_progress()
	_configure_input()
	_build_world()
	_spawn_player()
	_build_hud()

func _configure_input() -> void:
	var bindings := {
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"move_forward": [KEY_W, KEY_UP],
		"move_back": [KEY_S, KEY_DOWN],
		"sprint": [KEY_SHIFT],
		"interact": [KEY_E]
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

	_add_box("Ground", Vector3(0, -0.35, -35), Vector3(180, 0.5, 220), Color(0.22, 0.34, 0.25), true)
	_add_box("Main road", Vector3(0, -0.08, -35), Vector3(12, 0.08, 180), Color(0.12, 0.14, 0.18), false)
	_add_box("Cross road", Vector3(0, -0.07, -18), Vector3(75, 0.08, 10), Color(0.12, 0.14, 0.18), false)

	for i in range(6):
		var z := -32.0 + float(i) * 12.0
		_add_box("Left building %d" % i, Vector3(-15, 0, z), Vector3(9, 5 + float(i % 3) * 2, 8), Color(0.35, 0.39, 0.52), true)
		_add_box("Right building %d" % i, Vector3(15, 0, z - 4), Vector3(9, 6 + float((i + 1) % 3) * 2, 8), Color(0.48, 0.36, 0.31), true)

	_add_box("Mission plaza", Vector3(0, 0.02, -28), Vector3(7, 0.12, 7), Color(0.56, 0.43, 0.22), false)
	_add_marker(Vector3(0, 0.3, -28), "Golden plaza discovered!", "+₹5,00,000")
	_build_luxury_estate()
	_build_estate_exterior()
	_build_supercar_showroom()
	_build_aircraft_showcase()
	_build_city_details()
	_build_khandwa_naka_district()
	_build_local_landmarks()
	_build_riverside_park()
	_add_marker(Vector3(0, 0.3, -73), "Elite motor gallery explored!", "+₹10,00,000")
	_add_marker(Vector3(-42, 0.3, -104), "Riverside park discovered!", "+₹15,00,000")
	_add_marker(Vector3(34, 0.3, -62), "Private aviation hangar discovered!", "+₹25,00,000")
	_add_marker(Vector3(39, 0.3, -26), "Khandwa Naka district discovered!", "+₹7,50,000")

func _build_luxury_estate() -> void:
	# The protagonist's extravagant private estate.
	_add_box("Estate lawn", Vector3(0, -0.02, -49), Vector3(48, 0.12, 34), Color(0.12, 0.31, 0.19), false)
	_build_mansion_shell()
	_build_mansion_interior()
	_add_box("Grand entrance canopy", Vector3(0, 4.7, -45.5), Vector3(8, 0.35, 2.2), Color(0.16, 0.17, 0.22), false)
	for x in [-10.0, -5.0, 5.0, 10.0]:
		_add_box("Gold mansion pillar", Vector3(x, 2.2, -45.6), Vector3(0.55, 4.4, 0.55), Color(0.82, 0.61, 0.22), false)
	for x in [-9.0, -5.0, 5.0, 9.0]:
		_add_box("Mansion front window", Vector3(x, 4.6, -46.43), Vector3(2.2, 2.5, 0.12), Color(0.12, 0.22, 0.32), false)
	_add_box("Infinity pool", Vector3(0, 0.12, -37), Vector3(17, 0.18, 5), Color(0.08, 0.48, 0.68), false)
	_add_box("Estate driveway", Vector3(0, 0.02, -31.5), Vector3(24, 0.12, 7), Color(0.28, 0.28, 0.3), false)
	_add_box("Golden estate gate", Vector3(0, 2.0, -32), Vector3(16, 4, 0.35), Color(0.72, 0.48, 0.13), false)
	_add_box("Estate sign", Vector3(0, 5.0, -32), Vector3(8, 1.3, 0.35), Color(0.12, 0.1, 0.09), false)
	var sign := Label3D.new()
	sign.text = "PRIVATE ESTATE"
	sign.font_size = 48
	sign.position = Vector3(0, 5.0, -31.75)
	sign.modulate = Color(1.0, 0.78, 0.3)
	add_child(sign)
	_build_luxury_car(Vector3(-7, 0.15, -29), Color(0.72, 0.08, 0.08), "Red supercar")
	_build_luxury_car(Vector3(0, 0.15, -29), Color(0.08, 0.1, 0.14), "Black luxury car")
	_build_luxury_car(Vector3(7, 0.15, -29), Color(0.78, 0.68, 0.36), "Gold supercar")


func _build_estate_exterior() -> void:
	# Grand forecourt, landscaped gardens and perimeter details.
	_add_box("West garden walkway", Vector3(-15.0, 0.045, -47.0), Vector3(5.0, 0.08, 23.0), Color(0.48, 0.45, 0.39), false)
	_add_box("East garden walkway", Vector3(15.0, 0.045, -47.0), Vector3(5.0, 0.08, 23.0), Color(0.48, 0.45, 0.39), false)
	_add_box("Front grand approach", Vector3(0, 0.055, -39.5), Vector3(8.0, 0.1, 9.0), Color(0.57, 0.52, 0.43), false)
	_add_box("West flower garden", Vector3(-19.0, 0.08, -47.0), Vector3(2.8, 0.16, 17.0), Color(0.13, 0.27, 0.15), false)
	_add_box("East flower garden", Vector3(19.0, 0.08, -47.0), Vector3(2.8, 0.16, 17.0), Color(0.13, 0.27, 0.15), false)

	# Monumental circular fountain in the arrival court.
	var fountain_base := MeshInstance3D.new()
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 3.1
	base_mesh.bottom_radius = 3.5
	base_mesh.height = 0.55
	fountain_base.mesh = base_mesh
	fountain_base.position = Vector3(0, 0.38, -39.0)
	fountain_base.material_override = _aviation_material(Color(0.72, 0.66, 0.54))
	add_child(fountain_base)
	var fountain_water := MeshInstance3D.new()
	var water_mesh := CylinderMesh.new()
	water_mesh.top_radius = 2.8
	water_mesh.bottom_radius = 2.8
	water_mesh.height = 0.12
	fountain_water.mesh = water_mesh
	fountain_water.position = Vector3(0, 0.68, -39.0)
	var water_material := StandardMaterial3D.new()
	water_material.albedo_color = Color(0.08, 0.48, 0.67, 0.82)
	water_material.metallic = 0.35
	water_material.roughness = 0.16
	fountain_water.material_override = water_material
	add_child(fountain_water)
	var fountain_column := MeshInstance3D.new()
	var column_mesh := CylinderMesh.new()
	column_mesh.top_radius = 0.48
	column_mesh.bottom_radius = 0.7
	column_mesh.height = 1.45
	fountain_column.mesh = column_mesh
	fountain_column.position = Vector3(0, 1.35, -39.0)
	fountain_column.material_override = _aviation_material(Color(0.8, 0.62, 0.27))
	add_child(fountain_column)
	var fountain_light := OmniLight3D.new()
	fountain_light.position = Vector3(0, 2.5, -39.0)
	fountain_light.light_color = Color(0.42, 0.72, 1.0)
	fountain_light.light_energy = 0.8
	fountain_light.omni_range = 10.0
	add_child(fountain_light)

	# Symmetrical palms and clipped ornamental hedges.
	for z in [-34.0, -42.0, -51.0, -59.0]:
		_build_tree(Vector3(-21.0, 0.0, z))
		_build_tree(Vector3(21.0, 0.0, z))
	for z in [-36.0, -45.0, -54.0]:
		_add_box("West trimmed hedge", Vector3(-17.0, 0.65, z), Vector3(1.3, 1.3, 3.2), Color(0.08, 0.25, 0.13), false)
		_add_box("East trimmed hedge", Vector3(17.0, 0.65, z), Vector3(1.3, 1.3, 3.2), Color(0.08, 0.25, 0.13), false)

	# Low perimeter walls with gold-capped gate columns.
	_add_box("Estate west boundary wall", Vector3(-23.5, 0.9, -49.0), Vector3(0.45, 1.8, 32.0), Color(0.72, 0.66, 0.55), true)
	_add_box("Estate east boundary wall", Vector3(23.5, 0.9, -49.0), Vector3(0.45, 1.8, 32.0), Color(0.72, 0.66, 0.55), true)
	for x in [-8.5, 8.5]:
		_add_box("Grand gate stone column", Vector3(x, 2.2, -32.0), Vector3(1.0, 4.4, 1.0), Color(0.78, 0.7, 0.55), false)
		_add_box("Grand gate gold cap", Vector3(x, 4.5, -32.0), Vector3(1.25, 0.22, 1.25), Color(0.84, 0.65, 0.27), false)
	for x in [-19.0, -12.0, 12.0, 19.0]:
		var path_light := OmniLight3D.new()
		path_light.position = Vector3(x, 1.5, -43.0)
		path_light.light_color = Color(1.0, 0.76, 0.42)
		path_light.light_energy = 0.55
		path_light.omni_range = 6.0
		add_child(path_light)
		_add_box("Garden lamp pedestal", Vector3(x, 0.65, -43.0), Vector3(0.32, 1.3, 0.32), Color(0.2, 0.18, 0.15), false)
		_add_box("Garden lamp gold crown", Vector3(x, 1.35, -43.0), Vector3(0.55, 0.16, 0.55), Color(0.82, 0.62, 0.25), false)

	var estate_name := Label3D.new()
	estate_name.text = "THE ESTATE  •  PRIVATE RESIDENCE"
	estate_name.font_size = 25
	estate_name.position = Vector3(0, 5.8, -31.65)
	estate_name.modulate = Color(1.0, 0.82, 0.48)
	add_child(estate_name)


func _build_mansion_shell() -> void:
	# Open-roof mansion shell keeps the interior visible and explorable.
	_add_box("Mansion foundation", Vector3(0, 0.08, -54), Vector3(27, 0.25, 15), Color(0.72, 0.66, 0.56), true)
	_add_box("Mansion left wall", Vector3(-13.25, 4.0, -54), Vector3(0.5, 8.0, 15), Color(0.82, 0.77, 0.65), true)
	_add_box("Mansion right wall", Vector3(13.25, 4.0, -54), Vector3(0.5, 8.0, 15), Color(0.82, 0.77, 0.65), true)
	_add_box("Mansion rear wall", Vector3(0, 4.0, -61.25), Vector3(27, 8.0, 0.5), Color(0.82, 0.77, 0.65), true)
	_add_box("Mansion front left wall", Vector3(-9.0, 4.0, -46.5), Vector3(9, 8.0, 0.5), Color(0.82, 0.77, 0.65), true)
	_add_box("Mansion front right wall", Vector3(9.0, 4.0, -46.5), Vector3(9, 8.0, 0.5), Color(0.82, 0.77, 0.65), true)
	_add_box("Mansion front lintel", Vector3(0, 7.0, -46.5), Vector3(9, 2.0, 0.5), Color(0.82, 0.77, 0.65), true)
	_add_box("Mansion roofline left", Vector3(-13.0, 8.15, -54), Vector3(1.0, 0.3, 15.5), Color(0.16, 0.18, 0.24), false)
	_add_box("Mansion roofline right", Vector3(13.0, 8.15, -54), Vector3(1.0, 0.3, 15.5), Color(0.16, 0.18, 0.24), false)
	_add_box("Mansion rear roofline", Vector3(0, 8.15, -61.0), Vector3(27, 0.3, 0.8), Color(0.16, 0.18, 0.24), false)
	_add_box("Mansion front roofline", Vector3(0, 8.15, -46.8), Vector3(27, 0.3, 0.8), Color(0.16, 0.18, 0.24), false)

func _build_mansion_interior() -> void:
	var marble := _aviation_material(Color(0.78, 0.75, 0.68))
	marble.roughness = 0.28
	_add_box("Grand lobby marble floor", Vector3(0, 0.23, -53.8), Vector3(25.8, 0.12, 13.8), Color(0.72, 0.7, 0.66), false)
	_add_box("Royal center carpet", Vector3(0, 0.31, -52.0), Vector3(7.0, 0.08, 5.0), Color(0.42, 0.035, 0.055), false)
	_add_box("Gold carpet border", Vector3(0, 0.36, -52.0), Vector3(7.2, 0.035, 5.2), Color(0.78, 0.58, 0.2), false)
	_add_box("Lobby feature wall", Vector3(0, 3.4, -60.8), Vector3(10, 5.8, 0.25), Color(0.22, 0.18, 0.16), false)
	var crest := Label3D.new()
	crest.text = "THE GENTLEMAN"
	crest.font_size = 42
	crest.position = Vector3(0, 4.1, -60.55)
	crest.modulate = Color(1.0, 0.78, 0.34)
	add_child(crest)
	_add_box("Lobby sofa left", Vector3(-7.2, 0.9, -51.5), Vector3(4.2, 0.85, 1.5), Color(0.22, 0.08, 0.07), false)
	_add_box("Lobby sofa right", Vector3(7.2, 0.9, -51.5), Vector3(4.2, 0.85, 1.5), Color(0.22, 0.08, 0.07), false)
	_add_box("Lobby coffee table", Vector3(0, 0.62, -50.5), Vector3(2.8, 0.25, 1.4), Color(0.42, 0.25, 0.12), false)
	_add_box("Coffee table gold top", Vector3(0, 0.78, -50.5), Vector3(2.9, 0.08, 1.5), Color(0.82, 0.64, 0.28), false)
	_add_box("Cinema room carpet", Vector3(-8.2, 0.32, -58.0), Vector3(8.5, 0.08, 5.2), Color(0.12, 0.1, 0.16), false)
	_add_box("Cinema screen", Vector3(-8.2, 2.8, -60.4), Vector3(5.8, 3.0, 0.12), Color(0.025, 0.04, 0.08), false)
	_add_box("Cinema sofa", Vector3(-8.2, 0.85, -55.5), Vector3(5.5, 0.9, 1.5), Color(0.12, 0.16, 0.25), false)
	_add_box("Private office desk", Vector3(8.0, 0.8, -58.3), Vector3(4.5, 0.25, 1.8), Color(0.26, 0.14, 0.07), false)
	_add_box("Office desk gold trim", Vector3(8.0, 0.96, -58.3), Vector3(4.55, 0.06, 1.85), Color(0.8, 0.61, 0.25), false)
	_add_box("Executive chair", Vector3(8.0, 0.9, -56.7), Vector3(1.2, 1.2, 1.0), Color(0.16, 0.07, 0.06), false)
	_add_box("Bedroom bed base", Vector3(8.0, 0.55, -50.0), Vector3(5.0, 0.55, 3.2), Color(0.22, 0.13, 0.11), false)
	_add_box("Bedroom mattress", Vector3(8.0, 0.9, -50.0), Vector3(4.8, 0.25, 3.0), Color(0.88, 0.84, 0.73), false)
	_add_box("Bedroom headboard", Vector3(8.0, 1.8, -48.35), Vector3(5.2, 1.8, 0.25), Color(0.3, 0.17, 0.1), false)
	_add_box("Kitchen island", Vector3(-8.0, 0.85, -49.0), Vector3(4.5, 0.9, 1.5), Color(0.42, 0.42, 0.43), false)
	_add_box("Kitchen island top", Vector3(-8.0, 1.34, -49.0), Vector3(4.6, 0.12, 1.6), Color(0.86, 0.83, 0.75), false)
	for x in [-9.0, 0.0, 9.0]:
		_add_box("Gold interior pillar", Vector3(x, 3.7, -54.0), Vector3(0.28, 7.0, 0.28), Color(0.78, 0.58, 0.22), false)
		_add_box("Gold ceiling beam", Vector3(x, 7.55, -54.0), Vector3(0.45, 0.18, 13.5), Color(0.78, 0.58, 0.22), false)
	for z in [-58.0, -54.0, -50.0]:
		var chandelier := OmniLight3D.new()
		chandelier.position = Vector3(0, 6.8, z)
		chandelier.light_color = Color(1.0, 0.76, 0.42)
		chandelier.light_energy = 0.7
		chandelier.omni_range = 8.0
		add_child(chandelier)
		_add_box("Chandelier gold stem", Vector3(0, 6.55, z), Vector3(0.12, 0.7, 0.12), Color(0.82, 0.62, 0.24), false)
		_add_box("Chandelier cross arms", Vector3(0, 6.2, z), Vector3(1.5, 0.12, 0.12), Color(0.82, 0.62, 0.24), false)
	var room_sign := Label3D.new()
	room_sign.text = "GRAND LOBBY     •     PRIVATE CINEMA     •     EXECUTIVE OFFICE"
	room_sign.font_size = 18
	room_sign.position = Vector3(0, 2.0, -47.2)
	room_sign.modulate = Color(0.95, 0.82, 0.55)
	add_child(room_sign)

func _toggle_mansion_access() -> void:
	if player_controller == null:
		return
	mansion_inside = not mansion_inside
	player_controller.global_position = Vector3(0, 0.2, -53.5) if mansion_inside else Vector3(0, 0.2, -43.5)
	player_controller.velocity = Vector3.ZERO
	mansion_button.text = "EXIT MANSION" if mansion_inside else "ENTER MANSION"
	mission_label.text = "Welcome to the estate" if mansion_inside else "Explore the estate"

func _build_supercar_showroom() -> void:
	# Original, unbranded display models. Real makes/models require appropriate licenses.
	_add_box("Luxury showroom floor", Vector3(0, 0.015, -73), Vector3(44, 0.12, 24), Color(0.19, 0.21, 0.25), false)
	_add_box("Showroom back wall", Vector3(0, 4.0, -84.5), Vector3(44, 8, 0.5), Color(0.24, 0.25, 0.3), false)
	_add_box("Showroom sign panel", Vector3(0, 6.5, -84.1), Vector3(17, 1.6, 0.25), Color(0.08, 0.09, 0.12), false)
	var title := Label3D.new()
	title.text = "ELITE MOTOR GALLERY"
	title.font_size = 42
	title.position = Vector3(0, 6.5, -83.9)
	title.modulate = Color(1.0, 0.78, 0.35)
	add_child(title)
	var car_specs := [
		["Apex V12", Color(0.78, 0.06, 0.07)],
		["Velox GT", Color(0.08, 0.1, 0.15)],
		["Regal Phantom", Color(0.78, 0.75, 0.65)],
		["Strada R", Color(0.1, 0.25, 0.55)],
		["Volt E-1", Color(0.18, 0.48, 0.42)],
		["Titan SUV", Color(0.3, 0.31, 0.34)]
	]
	for i in range(car_specs.size()):
		var x := -15.0 + float(i % 3) * 15.0
		var z := -67.0 - float(i / 3) * 10.0
		_build_showroom_car(Vector3(x, 0.15, z), car_specs[i][1], car_specs[i][0])
	var bike_specs := [
		["Apex superbike", Color(0.8, 0.08, 0.06)],
		["Shadow streetfighter", Color(0.08, 0.09, 0.12)],
		["Touring 900", Color(0.72, 0.65, 0.3)],
		["Track R", Color(0.12, 0.32, 0.72)]
	]
	for i in range(bike_specs.size()):
		var x := -12.0 + float(i) * 8.0
		_build_showroom_bike(Vector3(x, 0.1, -82.5), bike_specs[i][1], bike_specs[i][0])

func _build_showroom_car(at: Vector3, paint: Color, model_name: String) -> void:
	var car := Node3D.new()
	car.name = model_name
	car.position = at
	add_child(car)
	var material := StandardMaterial3D.new()
	material.albedo_color = paint
	material.metallic = 0.62
	material.roughness = 0.22
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(3.0, 0.62, 5.0)
	body.mesh = body_mesh
	body.material_override = material
	body.position.y = 0.65
	car.add_child(body)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(2.2, 0.8, 2.2)
	cabin.mesh = cabin_mesh
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.035, 0.07, 0.11)
	cabin.material_override = glass
	cabin.position = Vector3(0, 1.32, -0.2)
	car.add_child(cabin)
	for x in [-1.48, 1.48]:
		for z in [-1.65, 1.65]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.43
			wheel_mesh.bottom_radius = 0.43
			wheel_mesh.height = 0.24
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(x, 0.4, z)
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.02, 0.025, 0.03)
			wheel.material_override = rubber
			car.add_child(wheel)
	var label := Label3D.new()
	label.text = model_name
	label.font_size = 24
	label.position = Vector3(0, 2.0, 0)
	car.add_child(label)

func _build_showroom_bike(at: Vector3, paint: Color, model_name: String) -> void:
	var bike := Node3D.new()
	bike.name = model_name
	bike.position = at
	add_child(bike)
	var frame_material := StandardMaterial3D.new()
	frame_material.albedo_color = paint
	frame_material.metallic = 0.5
	var frame := MeshInstance3D.new()
	var frame_mesh := BoxMesh.new()
	frame_mesh.size = Vector3(0.22, 0.42, 1.35)
	frame.mesh = frame_mesh
	frame.position.y = 0.72
	frame.material_override = frame_material
	bike.add_child(frame)
	for z in [-0.72, 0.72]:
		var wheel := MeshInstance3D.new()
		var wheel_mesh := TorusMesh.new()
		wheel_mesh.inner_radius = 0.3
		wheel_mesh.outer_radius = 0.38
		wheel.mesh = wheel_mesh
		wheel.rotation_degrees.x = 90
		wheel.position = Vector3(0, 0.38, z)
		var rubber := StandardMaterial3D.new()
		rubber.albedo_color = Color(0.02, 0.025, 0.03)
		wheel.material_override = rubber
		bike.add_child(wheel)
		var hub := MeshInstance3D.new()
		var hub_mesh := CylinderMesh.new()
		hub_mesh.top_radius = 0.1
		hub_mesh.bottom_radius = 0.1
		hub_mesh.height = 0.12
		hub.mesh = hub_mesh
		hub.rotation_degrees.z = 90
		hub.position = Vector3(0, 0.38, z)
		bike.add_child(hub)
	var seat := MeshInstance3D.new()
	var seat_mesh := BoxMesh.new()
	seat_mesh.size = Vector3(0.48, 0.16, 0.55)
	seat.mesh = seat_mesh
	seat.position = Vector3(0, 1.02, 0.05)
	seat.material_override = frame_material
	bike.add_child(seat)
	var label := Label3D.new()
	label.text = model_name
	label.font_size = 22
	label.position = Vector3(0, 1.65, 0)
	bike.add_child(label)



func _build_khandwa_naka_district() -> void:
	# A fictionalized, recognizable Indore market district inspired by Khandwa Naka.
	# Existing roads and buildings are reused so the new area stays lightweight on Android.
	_add_box("Khandwa Naka district sign", Vector3(0, 6.0, -13.0), Vector3(10.5, 1.35, 0.28), Color(0.10, 0.13, 0.19), false)
	var sign_text := Label3D.new()
	sign_text.text = "KHANDWA NAKA  •  INDORE"
	sign_text.font_size = 34
	sign_text.position = Vector3(0, 6.0, -12.78)
	sign_text.modulate = Color(1.0, 0.82, 0.48)
	add_child(sign_text)

	# Shopfront fascia and shaded awnings face the main avenue.
	var shop_names := [
		"INDORE NAMKEEN", "CHAI CORNER", "DAILY NEEDS",
		"FRUIT MARKET", "MEDICAL STORE", "STATIONERY"
	]
	var shop_colors := [
		Color(0.63, 0.20, 0.12), Color(0.12, 0.34, 0.30),
		Color(0.22, 0.28, 0.48), Color(0.48, 0.29, 0.12),
		Color(0.16, 0.38, 0.34), Color(0.35, 0.24, 0.48)
	]
	for i in range(6):
		var side := -1.0 if i < 3 else 1.0
		var local_index := i if i < 3 else i - 3
		var z := -9.0 - float(local_index) * 13.0
		var fascia_x := side * 10.32
		_add_box("Market shop fascia %02d" % i, Vector3(fascia_x, 3.0, z), Vector3(0.22, 1.05, 6.0), shop_colors[i], false)
		_add_box("Market shop awning %02d" % i, Vector3(side * 8.55, 2.15, z), Vector3(3.6, 0.22, 6.2), shop_colors[i].darkened(0.18), false)
		var shop_label := Label3D.new()
		shop_label.text = shop_names[i]
		shop_label.font_size = 20
		shop_label.position = Vector3(fascia_x + side * 0.16, 3.05, z)
		shop_label.rotation.y = -side * PI / 2.0
		shop_label.modulate = Color(1.0, 0.91, 0.72)
		add_child(shop_label)
		_add_box("Shop display window %02d" % i, Vector3(side * 10.34, 1.45, z), Vector3(0.12, 1.45, 4.8), Color(0.12, 0.19, 0.25), false)

	# Junction markings and pedestrian refuge islands.
	for i in range(9):
		var x := -6.0 + float(i) * 1.5
		_add_box("Khandwa junction crossing %02d" % i, Vector3(x, -0.018, -18.0), Vector3(0.78, 0.035, 3.2), Color(0.88, 0.87, 0.81), false)
	_add_box("Junction west refuge", Vector3(-7.2, 0.12, -18.0), Vector3(0.7, 0.24, 5.0), Color(0.58, 0.57, 0.51), false)
	_add_box("Junction east refuge", Vector3(7.2, 0.12, -18.0), Vector3(0.7, 0.24, 5.0), Color(0.58, 0.57, 0.51), false)

	# Small street furniture adds a lived-in Indore market feel without heavy assets.
	for z in [-7.0, -20.0, -33.0]:
		_add_box("Market planter west", Vector3(-8.0, 0.35, z), Vector3(1.0, 0.7, 1.0), Color(0.35, 0.23, 0.14), false)
		_add_box("Market planter east", Vector3(8.0, 0.35, z - 3.0), Vector3(1.0, 0.7, 1.0), Color(0.35, 0.23, 0.14), false)
		_build_tree(Vector3(-8.0, 0.0, z))
		_build_tree(Vector3(8.0, 0.0, z - 3.0))
		_build_streetlight(Vector3(-6.9, 0.0, z - 2.0))
		_build_streetlight(Vector3(6.9, 0.0, z - 2.0))

	# Residential side street extends the playable district beyond the market.
	_add_box("Khandwa colony side road", Vector3(39.0, -0.045, -26.0), Vector3(48.0, 0.07, 8.0), Color(0.13, 0.15, 0.18), false)
	for i in range(4):
		var house_x := 25.0 + float(i) * 9.0
		var house_tint := [Color(0.62, 0.51, 0.40), Color(0.48, 0.57, 0.61), Color(0.67, 0.60, 0.48), Color(0.53, 0.48, 0.61)][i]
		_add_box("Khandwa colony home %02d" % i, Vector3(house_x, 2.2, -35.0), Vector3(6.5, 4.4, 7.0), house_tint, true)
		_add_box("Colony home balcony %02d" % i, Vector3(house_x, 3.0, -31.35), Vector3(4.8, 0.55, 0.28), Color(0.22, 0.24, 0.29), false)
		_add_box("Khandwa colony home %02d rear" % i, Vector3(house_x, 2.0, -16.0), Vector3(6.5, 4.0, 7.0), house_tint.darkened(0.08), true)
	_add_box("Colony entrance pillar west", Vector3(16.0, 1.5, -26.0), Vector3(0.7, 3.0, 0.7), Color(0.68, 0.52, 0.25), false)
	_add_box("Colony entrance pillar east", Vector3(62.0, 1.5, -26.0), Vector3(0.7, 3.0, 0.7), Color(0.68, 0.52, 0.25), false)
	var colony_sign := Label3D.new()
	colony_sign.text = "KHANDWA NAKA RESIDENCY"
	colony_sign.font_size = 23
	colony_sign.position = Vector3(39.0, 4.2, -21.8)
	colony_sign.modulate = Color(1.0, 0.85, 0.57)
	add_child(colony_sign)

	# A simple shaded bus stop gives the side street a lived-in city landmark.
	_add_box("Khandwa bus stop bench", Vector3(13.0, 0.45, -23.0), Vector3(2.8, 0.18, 0.55), Color(0.20, 0.25, 0.30), false)
	_add_box("Khandwa bus stop roof", Vector3(13.0, 2.8, -23.0), Vector3(3.8, 0.2, 2.0), Color(0.16, 0.29, 0.38), false)
	for post_x in [11.4, 14.6]:
		_add_box("Bus stop support", Vector3(post_x, 1.45, -23.0), Vector3(0.12, 2.7, 0.12), Color(0.65, 0.69, 0.72), false)
	var bus_sign := Label3D.new()
	bus_sign.text = "CITY BUS"
	bus_sign.font_size = 18
	bus_sign.position = Vector3(13.0, 3.25, -21.95)
	bus_sign.modulate = Color(0.75, 0.9, 1.0)
	add_child(bus_sign)

	# Road-surface detailing for the fictionalized Khandwa Naka colony connector.
	# Keep markings as lightweight meshes so the Android scene stays inexpensive.
	for x in range(20, 61, 8):
		_add_box("Colony road centre dash %02d" % x, Vector3(float(x), 0.006, -26.0), Vector3(4.0, 0.018, 0.12), Color(0.82, 0.81, 0.72), false)
	_add_box("Colony road north edge line", Vector3(39.0, 0.004, -29.35), Vector3(43.0, 0.014, 0.10), Color(0.72, 0.72, 0.67), false)
	_add_box("Colony road south edge line", Vector3(39.0, 0.004, -22.65), Vector3(43.0, 0.014, 0.10), Color(0.72, 0.72, 0.67), false)
	# Uneven footpaths and shallow open-drain covers suggest a lived-in side street.
	_add_box("Colony north footpath", Vector3(39.0, 0.08, -31.0), Vector3(48.0, 0.16, 1.8), Color(0.43, 0.42, 0.38), false)
	_add_box("Colony south footpath", Vector3(39.0, 0.08, -21.0), Vector3(48.0, 0.16, 1.8), Color(0.43, 0.42, 0.38), false)
	for x in [22.0, 34.0, 46.0, 58.0]:
		_add_box("Colony drain cover", Vector3(x, 0.17, -29.9), Vector3(1.2, 0.035, 0.55), Color(0.24, 0.25, 0.25), false)
		_add_box("Colony drain cover south", Vector3(x, 0.17, -22.1), Vector3(1.2, 0.035, 0.55), Color(0.24, 0.25, 0.25), false)
	# A low, broad speed table makes the residential connector feel distinct.
	_add_box("Colony traffic calming table", Vector3(39.0, 0.045, -26.0), Vector3(4.2, 0.09, 7.6), Color(0.35, 0.34, 0.31), false)
	for x in [37.0, 39.0, 41.0]:
		_add_box("Colony speed table stripe", Vector3(x, 0.096, -26.0), Vector3(0.72, 0.018, 7.3), Color(0.88, 0.82, 0.61), false)

	# A compact tea stall and an auto-rickshaw stand are fictional set dressing.
	_add_box("Tea stall counter", Vector3(-8.5, 0.72, -39.0), Vector3(2.4, 1.1, 1.4), Color(0.40, 0.20, 0.10), false)
	_add_box("Tea stall canopy", Vector3(-8.5, 1.65, -39.0), Vector3(2.8, 0.18, 1.8), Color(0.72, 0.28, 0.12), false)
	var tea_sign := Label3D.new()
	tea_sign.text = "CHAI  •  POHA"
	tea_sign.font_size = 18
	tea_sign.position = Vector3(-8.5, 2.0, -38.0)
	tea_sign.modulate = Color(1.0, 0.88, 0.62)
	add_child(tea_sign)
	_add_box("Auto stand curb", Vector3(9.2, 0.08, -40.0), Vector3(3.0, 0.16, 9.0), Color(0.43, 0.44, 0.43), false)
	var stand_sign := Label3D.new()
	stand_sign.text = "AUTO STAND"
	stand_sign.font_size = 20
	stand_sign.position = Vector3(9.2, 2.8, -40.0)
	stand_sign.modulate = Color(1.0, 0.86, 0.55)
	add_child(stand_sign)


func _build_city_details() -> void:
	# Small environmental details keep the prototype readable on mobile.
	for i in range(7):
		var z := -8.0 - float(i) * 14.0
		_build_streetlight(Vector3(-8.0, 0.0, z))
		_build_streetlight(Vector3(8.0, 0.0, z))
	for i in range(8):
		var z := -4.0 - float(i) * 12.0
		_build_tree(Vector3(-25.0, 0.0, z))
		_build_tree(Vector3(25.0, 0.0, z))

	# Reflective lane dashes make the main avenue easier to read from the
	# third-person camera without adding physics or expensive materials.
	for i in range(18):
		var z := -3.0 - float(i) * 9.0
		_add_box("Main avenue lane dash %02d" % i, Vector3(0, -0.0275, z), Vector3(0.16, 0.025, 3.4), Color(0.82, 0.79, 0.67), false)

	# A compact zebra crossing marks the central junction.
	for i in range(7):
		var x := -4.5 + float(i) * 1.5
		_add_box("Junction crossing stripe %02d" % i, Vector3(x, -0.026, -23.5), Vector3(0.82, 0.028, 2.1), Color(0.86, 0.86, 0.82), false)

	# Low curbs separate the avenue from the pedestrian edges.
	_add_box("West avenue curb", Vector3(-6.2, 0.08, -35.0), Vector3(0.22, 0.22, 180.0), Color(0.48, 0.49, 0.52), false)
	_add_box("East avenue curb", Vector3(6.2, 0.08, -35.0), Vector3(0.22, 0.22, 180.0), Color(0.48, 0.49, 0.52), false)


func _build_local_landmarks() -> void:
	# Nearby Khandwa Naka references are recreated as lightweight fictionalized landmarks.
	# Their placement is game-world composition, not a surveyed 1:1 map.
	_add_box("Queens College campus forecourt", Vector3(-43.0, 0.035, -31.0), Vector3(25.0, 0.1, 20.0), Color(0.42, 0.43, 0.39), false)
	_add_box("Queens College main block", Vector3(-43.0, 3.7, -34.0), Vector3(17.0, 7.4, 10.0), Color(0.72, 0.66, 0.54), true)
	_add_box("Queens College entrance portico", Vector3(-43.0, 2.5, -28.7), Vector3(7.0, 5.0, 0.8), Color(0.84, 0.77, 0.62), false)
	_add_box("Queens College campus west wall", Vector3(-56.0, 1.0, -31.0), Vector3(0.35, 2.0, 22.0), Color(0.65, 0.61, 0.52), true)
	_add_box("Queens College campus east wall", Vector3(-30.0, 1.0, -31.0), Vector3(0.35, 2.0, 22.0), Color(0.65, 0.61, 0.52), true)
	_add_box("Queens College campus rear wall", Vector3(-43.0, 1.0, -42.0), Vector3(26.0, 2.0, 0.35), Color(0.65, 0.61, 0.52), true)
	_add_box("Queens College gate left pillar", Vector3(-48.0, 1.7, -20.0), Vector3(0.8, 3.4, 0.8), Color(0.78, 0.68, 0.49), false)
	_add_box("Queens College gate right pillar", Vector3(-38.0, 1.7, -20.0), Vector3(0.8, 3.4, 0.8), Color(0.78, 0.68, 0.49), false)
	_add_box("Queens College gate canopy", Vector3(-43.0, 3.5, -20.0), Vector3(11.0, 0.35, 1.0), Color(0.20, 0.23, 0.29), false)
	var college_sign := Label3D.new()
	college_sign.text = "QUEENS COLLEGE"
	college_sign.font_size = 28
	college_sign.position = Vector3(-43.0, 4.1, -19.35)
	college_sign.modulate = Color(1.0, 0.86, 0.57)
	add_child(college_sign)
	for x in [-52.0, -34.0]:
		_build_tree(Vector3(x, 0.0, -24.0))
		_build_streetlight(Vector3(x, 0.0, -17.0))

	# A small neighbourhood shrine gives the residential edge a local landmark.
	_add_box("Neighbourhood temple plinth", Vector3(68.0, 0.22, -44.0), Vector3(9.0, 0.44, 8.0), Color(0.72, 0.61, 0.43), false)
	_add_box("Neighbourhood temple hall", Vector3(68.0, 2.2, -44.0), Vector3(6.0, 4.0, 5.5), Color(0.78, 0.66, 0.49), true)
	_add_box("Temple entrance", Vector3(68.0, 1.55, -41.15), Vector3(1.6, 2.7, 0.16), Color(0.28, 0.18, 0.12), false)
	var temple_spire := MeshInstance3D.new()
	var temple_spire_mesh := CylinderMesh.new()
	temple_spire_mesh.top_radius = 0.18
	temple_spire_mesh.bottom_radius = 1.35
	temple_spire_mesh.height = 3.0
	temple_spire.mesh = temple_spire_mesh
	temple_spire.position = Vector3(68.0, 5.65, -44.0)
	temple_spire.material_override = _aviation_material(Color(0.78, 0.42, 0.19))
	add_child(temple_spire)
	var temple_sign := Label3D.new()
	temple_sign.text = "LOCAL TEMPLE"
	temple_sign.font_size = 20
	temple_sign.position = Vector3(68.0, 3.9, -40.95)
	temple_sign.modulate = Color(1.0, 0.88, 0.65)
	add_child(temple_sign)
	_build_tree(Vector3(61.0, 0.0, -47.0))
	_build_tree(Vector3(75.0, 0.0, -47.0))


func _build_riverside_park() -> void:
	# A quiet green district gives the city a contrasting exploration space.
	_add_box("Riverside park lawn", Vector3(-43, -0.035, -105), Vector3(34, 0.1, 48), Color(0.13, 0.34, 0.2), false)
	_add_box("Park central walking path", Vector3(-43, 0.035, -105), Vector3(5.5, 0.08, 42), Color(0.62, 0.57, 0.47), false)
	_add_box("Park cross path", Vector3(-43, 0.04, -105), Vector3(29, 0.08, 4.5), Color(0.62, 0.57, 0.47), false)
	_add_box("Park pond", Vector3(-51, 0.045, -111), Vector3(8.0, 0.08, 12.0), Color(0.06, 0.34, 0.52), false)
	_add_box("Pond north stone rim", Vector3(-51, 0.12, -117.2), Vector3(8.8, 0.12, 0.4), Color(0.57, 0.55, 0.48), false)
	_add_box("Pond south stone rim", Vector3(-51, 0.12, -104.8), Vector3(8.8, 0.12, 0.4), Color(0.57, 0.55, 0.48), false)
	_add_box("Pond west stone rim", Vector3(-55.2, 0.12, -111), Vector3(0.4, 0.12, 12.8), Color(0.57, 0.55, 0.48), false)
	_add_box("Pond east stone rim", Vector3(-46.8, 0.12, -111), Vector3(0.4, 0.12, 12.8), Color(0.57, 0.55, 0.48), false)
	for z in [-121.0, -113.0, -97.0, -89.0]:
		_build_tree(Vector3(-57, 0.0, z))
		_build_tree(Vector3(-29, 0.0, z))
	for z in [-116.0, -94.0]:
		_add_box("Park bench seat", Vector3(-43, 0.62, z), Vector3(2.2, 0.16, 0.65), Color(0.34, 0.19, 0.1), false)
		_add_box("Park bench back", Vector3(-43, 1.05, z + 0.25), Vector3(2.2, 0.72, 0.14), Color(0.34, 0.19, 0.1), false)
	for x in [-55.0, -31.0]:
		var park_light := OmniLight3D.new()
		park_light.position = Vector3(x, 3.0, -105.0)
		park_light.light_color = Color(1.0, 0.82, 0.56)
		park_light.light_energy = 0.5
		park_light.omni_range = 8.0
		add_child(park_light)
		_build_streetlight(Vector3(x, 0.0, -105.0))
	var park_sign := Label3D.new()
	park_sign.text = "BILAWALI LAKE  •  GREEN BELT"
	park_sign.font_size = 32
	park_sign.position = Vector3(-43, 3.2, -82.0)
	park_sign.modulate = Color(0.88, 1.0, 0.82)
	add_child(park_sign)

func _build_streetlight(at: Vector3) -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.07
	pole_mesh.bottom_radius = 0.1
	pole_mesh.height = 5.2
	pole.mesh = pole_mesh
	pole.position = at + Vector3(0, 2.6, 0)
	pole.material_override = _aviation_material(Color(0.18, 0.2, 0.24))
	add_child(pole)
	var arm := MeshInstance3D.new()
	var arm_mesh := BoxMesh.new()
	arm_mesh.size = Vector3(1.0, 0.09, 0.09)
	arm.mesh = arm_mesh
	arm.position = at + Vector3(0.45, 5.05, 0)
	arm.material_override = _aviation_material(Color(0.18, 0.2, 0.24))
	add_child(arm)
	var lamp := OmniLight3D.new()
	lamp.position = at + Vector3(0.8, 4.85, 0)
	lamp.light_color = Color(1.0, 0.78, 0.48)
	lamp.light_energy = 0.45
	lamp.omni_range = 7.0
	add_child(lamp)

func _build_tree(at: Vector3) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.16
	trunk_mesh.bottom_radius = 0.24
	trunk_mesh.height = 2.8
	trunk.mesh = trunk_mesh
	trunk.position = at + Vector3(0, 1.4, 0)
	trunk.material_override = _aviation_material(Color(0.3, 0.19, 0.1))
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.35
	crown_mesh.height = 2.5
	crown.mesh = crown_mesh
	crown.position = at + Vector3(0, 3.1, 0)
	crown.material_override = _aviation_material(Color(0.12, 0.34, 0.19))
	add_child(crown)

func _build_aircraft_showcase() -> void:
	_add_box("Private hangar apron", Vector3(34, 0.02, -62), Vector3(34, 0.12, 26), Color(0.28, 0.3, 0.34), false)
	_add_box("Hangar building", Vector3(34, 4.0, -79), Vector3(34, 8, 12), Color(0.38, 0.41, 0.47), false)
	_add_box("Hangar opening", Vector3(34, 3.0, -72.8), Vector3(21, 6, 0.18), Color(0.07, 0.09, 0.13), false)
	_build_private_jet(Vector3(27, 0.35, -54))
	_build_helicopter(Vector3(42, 0.25, -55))
	var hangar_sign := Label3D.new()
	hangar_sign.text = "PRIVATE AVIATION"
	hangar_sign.font_size = 34
	hangar_sign.position = Vector3(34, 7.0, -72.6)
	hangar_sign.modulate = Color(1.0, 0.78, 0.35)
	add_child(hangar_sign)

func _build_private_jet(at: Vector3) -> void:
	var jet := Node3D.new()
	jet.name = "Private Jet"
	jet.position = at
	add_child(jet)
	var fuselage := MeshInstance3D.new()
	var fuselage_mesh := CylinderMesh.new()
	fuselage_mesh.top_radius = 0.55
	fuselage_mesh.bottom_radius = 0.55
	fuselage_mesh.height = 10.0
	fuselage.mesh = fuselage_mesh
	fuselage.rotation_degrees.x = 90
	fuselage.material_override = _aviation_material(Color(0.86, 0.87, 0.9))
	jet.add_child(fuselage)
	var wings := MeshInstance3D.new()
	var wing_mesh := BoxMesh.new()
	wing_mesh.size = Vector3(12.0, 0.18, 2.0)
	wings.mesh = wing_mesh
	wings.position.y = -0.05
	wings.material_override = _aviation_material(Color(0.74, 0.77, 0.82))
	jet.add_child(wings)
	var tail := MeshInstance3D.new()
	var tail_mesh := BoxMesh.new()
	tail_mesh.size = Vector3(3.2, 0.15, 1.5)
	tail.mesh = tail_mesh
	tail.position = Vector3(0, 0.8, 3.7)
	tail.material_override = _aviation_material(Color(0.72, 0.53, 0.2))
	jet.add_child(tail)
	var jet_label := Label3D.new()
	jet_label.text = "SKY PALACE"
	jet_label.font_size = 20
	jet_label.position = Vector3(0, 0.9, 0)
	jet.add_child(jet_label)

func _build_helicopter(at: Vector3) -> void:
	var heli := Node3D.new()
	heli.name = "Private Helicopter"
	heli.position = at
	add_child(heli)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := SphereMesh.new()
	cabin_mesh.radius = 1.0
	cabin_mesh.height = 1.8
	cabin.mesh = cabin_mesh
	cabin.material_override = _aviation_material(Color(0.12, 0.17, 0.22))
	cabin.position.y = 0.9
	heli.add_child(cabin)
	var rotor := MeshInstance3D.new()
	var rotor_mesh := BoxMesh.new()
	rotor_mesh.size = Vector3(7.0, 0.08, 0.2)
	rotor.mesh = rotor_mesh
	rotor.position.y = 2.0
	rotor.material_override = _aviation_material(Color(0.75, 0.62, 0.36))
	heli.add_child(rotor)
	var tail := MeshInstance3D.new()
	var tail_mesh := BoxMesh.new()
	tail_mesh.size = Vector3(0.18, 0.18, 3.0)
	tail.mesh = tail_mesh
	tail.position = Vector3(0, 0.9, 2.0)
	tail.material_override = _aviation_material(Color(0.12, 0.17, 0.22))
	heli.add_child(tail)
	var heli_label := Label3D.new()
	heli_label.text = "SKY HAWK"
	heli_label.font_size = 20
	heli_label.position = Vector3(0, 2.6, 0)
	heli.add_child(heli_label)

func _aviation_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.42
	material.roughness = 0.3
	return material

func _build_luxury_car(at: Vector3, paint: Color, car_name: String) -> void:
	var car := Node3D.new()
	car.name = car_name
	car.position = at
	add_child(car)
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(2.3, 0.55, 4.0)
	body.mesh = body_mesh
	var paint_material := StandardMaterial3D.new()
	paint_material.albedo_color = paint
	paint_material.metallic = 0.55
	paint_material.roughness = 0.24
	body.material_override = paint_material
	body.position.y = 0.65
	car.add_child(body)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.65, 0.65, 1.8)
	cabin.mesh = cabin_mesh
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.04, 0.09, 0.14)
	glass.metallic = 0.35
	cabin.material_override = glass
	cabin.position = Vector3(0, 1.18, -0.15)
	car.add_child(cabin)
	for x in [-1.12, 1.12]:
		for z in [-1.25, 1.25]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.38
			wheel_mesh.bottom_radius = 0.38
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(x, 0.4, z)
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.025, 0.03, 0.04)
			wheel.material_override = rubber
			car.add_child(wheel)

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

var completed_missions: Dictionary = {}
var total_missions := 0

func _add_marker(at: Vector3, mission_title: String, reward_text: String) -> void:
	total_missions += 1
	var mission_area := Area3D.new()
	mission_area.name = mission_title.replace(" ", "") + "Mission"
	mission_area.position = at
	mission_area.collision_layer = 0
	mission_area.collision_mask = 1
	var trigger_shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 2.8
	trigger_shape.shape = sphere
	mission_area.add_child(trigger_shape)
	mission_area.body_entered.connect(_on_mission_area_body_entered.bind(mission_title, reward_text))
	add_child(mission_area)

	var marker := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.85
	mesh.bottom_radius = 0.85
	mesh.height = 0.16
	marker.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.72, 0.18)
	mat.emission_enabled = true
	mat.emission = Color(0.7, 0.35, 0.04)
	marker.material_override = mat
	mission_area.add_child(marker)
	var beacon := OmniLight3D.new()
	beacon.position.y = 1.2
	beacon.light_color = Color(1.0, 0.68, 0.2)
	beacon.light_energy = 0.65
	beacon.omni_range = 5.0
	mission_area.add_child(beacon)

	var marker_label := Label3D.new()
	marker_label.text = mission_title.replace(" discovered!", "").replace(" explored!", "").to_upper()
	marker_label.font_size = 22
	marker_label.position = Vector3(0, 2.6, 0)
	marker_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	marker_label.modulate = Color(1.0, 0.86, 0.55)
	mission_area.add_child(marker_label)

	# Gentle looping pulse makes each objective easier to spot while exploring.
	var pulse := create_tween().set_loops()
	pulse.tween_property(marker, "scale", Vector3(1.14, 1.0, 1.14), 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pulse.tween_property(marker, "scale", Vector3.ONE, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var glow := create_tween().set_loops()
	glow.tween_property(beacon, "light_energy", 1.15, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	glow.tween_property(beacon, "light_energy", 0.55, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _on_mission_area_body_entered(body: Node3D, mission_title: String, reward_text: String) -> void:
	if body.name != "Player" or mission_label == null or completed_missions.has(mission_title):
		return
	completed_missions[mission_title] = true
	_save_progress()
	mission_label.text = "MISSION COMPLETE  •  " + mission_title + "  " + reward_text
	_update_mission_progress()
	if cash_label != null:
		cash_label.text = "WALLET  ₹∞  •  LATEST BONUS " + reward_text


func _update_mission_progress() -> void:
	if progress_label == null:
		return
	var completed_count := completed_missions.size()
	progress_label.text = "DISCOVERIES  %d / %d" % [completed_count, total_missions]

func _load_progress() -> void:
	var save_data := ConfigFile.new()
	var load_result := save_data.load("user://city_explorer_progress.cfg")
	# Migrate existing prototype saves without losing completed missions.
	if load_result != OK:
		load_result = save_data.load("user://sheru_progress.cfg")
	if load_result == OK:
		var saved_missions = save_data.get_value("progress", "completed_missions", [])
		for mission in saved_missions:
			completed_missions[str(mission)] = true

func _save_progress() -> void:
	var save_data := ConfigFile.new()
	var missions: Array[String] = []
	for mission in completed_missions.keys():
		missions.append(str(mission))
	save_data.set_value("progress", "completed_missions", missions)
	save_data.save("user://city_explorer_progress.cfg")

func _spawn_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PlayerScript)
	player.position = Vector3(0, 0.1, 8)
	add_child(player)
	player_controller = player

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(20, 18)
	panel.custom_minimum_size = Vector2(380, 104)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var title := Label.new()
	title.text = "CITY EXPLORER"
	title.add_theme_font_size_override("font_size", 18)
	column.add_child(title)
	mission_label = Label.new()
	mission_label.text = "MISSION 01  •  Explore the golden plaza"
	mission_label.add_theme_font_size_override("font_size", 13)
	column.add_child(mission_label)
	cash_label = Label.new()
	cash_label.text = "WALLET  ₹∞  •  UNLIMITED FUNDS"
	cash_label.add_theme_font_size_override("font_size", 13)
	cash_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.35))
	column.add_child(cash_label)
	progress_label = Label.new()
	progress_label.text = ""
	progress_label.add_theme_font_size_override("font_size", 12)
	progress_label.add_theme_color_override("font_color", Color(0.76, 0.82, 0.94))
	column.add_child(progress_label)
	_update_mission_progress()

	# Split touch controls into left movement and right actions so the
	# complete HUD fits narrow Android screens without horizontal clipping.
	var movement_panel := VBoxContainer.new()
	movement_panel.position = Vector2(18, -178)
	movement_panel.anchor_top = 1.0
	movement_panel.anchor_bottom = 1.0
	movement_panel.add_theme_constant_override("separation", 6)
	layer.add_child(movement_panel)

	var directions := GridContainer.new()
	directions.columns = 3
	directions.add_theme_constant_override("h_separation", 5)
	directions.add_theme_constant_override("v_separation", 5)
	movement_panel.add_child(directions)
	var direction_layout := [
		"", "move_forward", "",
		"move_left", "", "move_right",
		"", "move_back", ""
	]
	var direction_symbols := {
		"move_left": "◀",
		"move_right": "▶",
		"move_forward": "▲",
		"move_back": "▼"
	}
	for action in direction_layout:
		if action.is_empty():
			var spacer := Control.new()
			spacer.custom_minimum_size = Vector2(48, 46)
			directions.add_child(spacer)
		else:
			var button := Button.new()
			button.custom_minimum_size = Vector2(48, 46)
			button.text = direction_symbols[action]
			button.add_theme_font_size_override("font_size", 21)
			button.button_down.connect(_press_action.bind(action))
			button.button_up.connect(_release_action.bind(action))
			directions.add_child(button)

	var sprint_button := Button.new()
	sprint_button.custom_minimum_size = Vector2(154, 42)
	sprint_button.text = "RUN"
	sprint_button.add_theme_font_size_override("font_size", 15)
	sprint_button.button_down.connect(_press_action.bind("sprint"))
	sprint_button.button_up.connect(_release_action.bind("sprint"))
	movement_panel.add_child(sprint_button)

	var action_panel := VBoxContainer.new()
	action_panel.anchor_left = 1.0
	action_panel.anchor_right = 1.0
	action_panel.anchor_top = 1.0
	action_panel.anchor_bottom = 1.0
	action_panel.position = Vector2(-150, -166)
	action_panel.add_theme_constant_override("separation", 8)
	layer.add_child(action_panel)

	var vehicle_button := Button.new()
	vehicle_button.custom_minimum_size = Vector2(132, 56)
	vehicle_button.text = "DRIVE / EXIT"
	vehicle_button.add_theme_font_size_override("font_size", 13)
	vehicle_button.pressed.connect(_toggle_player_vehicle)
	action_panel.add_child(vehicle_button)

	mansion_button = Button.new()
	mansion_button.custom_minimum_size = Vector2(132, 56)
	mansion_button.text = "ENTER MANSION"
	mansion_button.add_theme_font_size_override("font_size", 13)
	mansion_button.pressed.connect(_toggle_mansion_access)
	action_panel.add_child(mansion_button)


func _toggle_player_vehicle() -> void:
	if player_controller != null:
		player_controller.call("toggle_vehicle")

func _press_action(action: String) -> void:
	Input.action_press(action)

func _release_action(action: String) -> void:
	Input.action_release(action)
