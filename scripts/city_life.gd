extends Node3D

# Lightweight procedural pedestrians to make the city feel inhabited.
# Kept mesh-only and low-poly for stable Android performance.
var walkers: Array[Dictionary] = []
var walk_min_z: float = -94.0
var walk_max_z: float = 8.0

func _ready() -> void:
	_build_walkers()

func _mat(color: Color, roughness: float = 0.82) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _add_capsule(parent: Node3D, name: String, at: Vector3, radius: float, height: float, material: Material) -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	var instance := MeshInstance3D.new()
	instance.name = name
	instance.mesh = mesh
	instance.position = at
	instance.material_override = material
	parent.add_child(instance)

func _add_sphere(parent: Node3D, name: String, at: Vector3, radius: float, material: Material) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var instance := MeshInstance3D.new()
	instance.name = name
	instance.mesh = mesh
	instance.position = at
	instance.material_override = material
	parent.add_child(instance)

func _build_walkers() -> void:
	var skin_tones := [
		_mat(Color(0.62, 0.39, 0.26)),
		_mat(Color(0.76, 0.53, 0.37)),
		_mat(Color(0.48, 0.29, 0.20))
	]
	var outfits := [
		_mat(Color(0.18, 0.42, 0.72)),
		_mat(Color(0.72, 0.31, 0.19)),
		_mat(Color(0.20, 0.48, 0.34)),
		_mat(Color(0.72, 0.66, 0.48)),
		_mat(Color(0.36, 0.28, 0.52)),
		_mat(Color(0.12, 0.15, 0.20))
	]
	var dark := _mat(Color(0.055, 0.045, 0.04))
	for i in range(6):
		var person := Node3D.new()
		person.name = "CityPedestrian_%02d" % i
		var side := -1.0 if i % 2 == 0 else 1.0
		person.position = Vector3(side * (7.1 + float(i % 3) * 0.65), 0.0, -8.0 - float(i) * 13.0)
		add_child(person)
		_add_capsule(person, "Outfit", Vector3(0, 1.15, 0), 0.27, 0.78, outfits[i])
		_add_sphere(person, "Head", Vector3(0, 1.82, 0), 0.19, skin_tones[i % skin_tones.size()])
		_add_sphere(person, "Hair", Vector3(0, 1.94, 0.025), 0.19, dark)
		_add_capsule(person, "Left arm", Vector3(-0.32, 1.18, 0), 0.075, 0.55, outfits[i])
		_add_capsule(person, "Right arm", Vector3(0.32, 1.18, 0), 0.075, 0.55, outfits[i])
		_add_capsule(person, "Left leg", Vector3(-0.12, 0.48, 0), 0.09, 0.55, dark)
		_add_capsule(person, "Right leg", Vector3(0.12, 0.48, 0), 0.09, 0.55, dark)
		var direction := 1.0 if i % 2 == 0 else -1.0
		person.rotation.y = PI if direction > 0.0 else 0.0
		walkers.append({
			"node": person,
			"direction": direction,
			"speed": 1.0 + float(i % 3) * 0.22,
			"phase": float(i) * 1.1
		})

func _process(delta: float) -> void:
	for walker in walkers:
		var person: Node3D = walker["node"]
		var direction: float = walker["direction"]
		person.position.z += direction * float(walker["speed"]) * delta
		if person.position.z > walk_max_z:
			person.position.z = walk_min_z
		elif person.position.z < walk_min_z:
			person.position.z = walk_max_z
		walker["phase"] = float(walker["phase"]) + delta * 5.0
		var phase: float = float(walker["phase"])
		var left_leg := person.get_node_or_null("Left leg") as Node3D
		var right_leg := person.get_node_or_null("Right leg") as Node3D
		var left_arm := person.get_node_or_null("Left arm") as Node3D
		var right_arm := person.get_node_or_null("Right arm") as Node3D
		if left_leg != null:
			left_leg.rotation.x = sin(phase) * 0.38
		if right_leg != null:
			right_leg.rotation.x = -sin(phase) * 0.38
		if left_arm != null:
			left_arm.rotation.x = -sin(phase) * 0.25
		if right_arm != null:
			right_arm.rotation.x = sin(phase) * 0.25
