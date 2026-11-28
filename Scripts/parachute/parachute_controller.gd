class_name ParachuteController
extends Node3D

enum Phase { IN_PLANE, FREEFALL, DIVE, GLIDE, CHUTE_OPEN, LANDING_ROLL, LANDED }

signal phase_changed(phase: int)

var phase: int = Phase.IN_PLANE
var velocity: Vector3 = Vector3.ZERO
var _time: float = 0.0
var _roll_timer: float = 0.0

var body_visual: Node3D
var canopy_root: Node3D
var cords: Array[MeshInstance3D] = []
var camera: Camera3D

func _ready() -> void:
	_build_chute_and_dummy()

func _build_chute_and_dummy() -> void:
	body_visual = Node3D.new()
	add_child(body_visual)

	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_texture = load("res://Generated/Textures/T01_Camo_Woodland.png")
	var dummy := MeshInstance3D.new()
	dummy.mesh = MeshBuilder.new().add_box(0.45, 1.4, 0.30, 1).to_mesh("SM_Para_Body", false)
	dummy.material_override = body_mat
	body_visual.add_child(dummy)

	canopy_root = Node3D.new()
	canopy_root.position = Vector3(0, 3.2, 0)
	canopy_root.scale = Vector3.ZERO
	canopy_root.visible = false
	add_child(canopy_root)

	# Canopy hemisphere r=3.2 flattened 0.55 with T20 radial camo (Chapter 11.5)
	var canopy_mat := StandardMaterial3D.new()
	canopy_mat.albedo_texture = load("res://Generated/Textures/T20_Parachute_Camo.png")
	canopy_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var canopy_mi := MeshInstance3D.new()
	canopy_mi.mesh = MeshBuilder.new().add_sphere(3.2, 16, 8).to_mesh("SM_Parachute_Canopy", false, 1200)
	canopy_mi.scale = Vector3(1.0, 0.55, 1.0)
	canopy_mi.material_override = canopy_mat
	canopy_root.add_child(canopy_mi)

	# 8 oscillating parachute cords (radius 0.02m)
	var cord_mat := StandardMaterial3D.new()
	cord_mat.albedo_color = Color(0.9, 0.9, 0.9)
	for i in range(8):
		var ang := (float(i) / 8.0) * TAU
		var cord := MeshInstance3D.new()
		cord.mesh = MeshBuilder.new().add_cylinder(0.02, 2.8, 4).to_mesh("SM_Para_Cord", false)
		cord.position = Vector3(cos(ang) * 1.4, -1.4, sin(ang) * 1.4)
		cord.rotation.z = cos(ang) * 0.42
		cord.rotation.x = -sin(ang) * 0.42
		cord.material_override = cord_mat
		canopy_root.add_child(cord)
		cords.append(cord)

func set_phase(new_phase: int) -> void:
	phase = new_phase
	phase_changed.emit(phase)
	match phase:
		Phase.FREEFALL:
			canopy_root.visible = false
			body_visual.rotation_degrees.x = -25.0
		Phase.DIVE:
			canopy_root.visible = false
			body_visual.rotation_degrees.x = -80.0
		Phase.GLIDE:
			canopy_root.visible = false
			body_visual.rotation_degrees.x = 15.0
		Phase.CHUTE_OPEN:
			canopy_root.visible = true
			canopy_root.scale = Vector3.ZERO
			body_visual.rotation_degrees.x = 0.0
			var tw := create_tween()
			tw.tween_property(canopy_root, "scale", Vector3.ONE, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Phase.LANDING_ROLL:
			canopy_root.visible = false
			_roll_timer = 0.5
		Phase.LANDED:
			canopy_root.visible = false
			body_visual.rotation_degrees.x = 0.0

func _process(delta: float) -> void:
	_time += delta
	if phase == Phase.IN_PLANE or phase == Phase.LANDED:
		return

	if phase == Phase.LANDING_ROLL:
		_roll_timer -= delta
		body_visual.rotation_degrees.x -= 720.0 * delta
		if _roll_timer <= 0.0:
			set_phase(Phase.LANDED)
		return

	# Physics step
	if phase == Phase.FREEFALL or phase == Phase.DIVE:
		var max_v := 65.0 if phase == Phase.DIVE else 52.0
		velocity.y = maxf(-max_v, velocity.y - 9.8 * delta * (1.0 - 0.2 * 0.1))
		velocity.z = -12.0 if phase == Phase.DIVE else -8.0
		if position.y <= 150.0:
			set_phase(Phase.CHUTE_OPEN)
	elif phase == Phase.GLIDE:
		velocity = Vector3(0, -5.0, -20.0)
		if position.y <= 150.0:
			set_phase(Phase.CHUTE_OPEN)
	elif phase == Phase.CHUTE_OPEN:
		velocity = Vector3(0, -12.0, -14.0)
		# Sinusoidal cord oscillation (amp 0.1m, 2Hz)
		for i in range(cords.size()):
			cords[i].position.x = cos(float(i) / 8.0 * TAU) * 1.4 + sin(_time * TAU * 2.0 + i) * 0.1

	position += velocity * delta
	if position.y <= 1.0:
		position.y = 1.0
		velocity = Vector3.ZERO
		set_phase(Phase.LANDING_ROLL)

	if camera != null:
		var target_fov := 90.0 if phase == Phase.DIVE else 60.0
		camera.fov = lerpf(camera.fov, target_fov, minf(1.0, delta / 0.4))
		if phase == Phase.FREEFALL or phase == Phase.DIVE:
			# 0.3 deg 8Hz camera noise (Chapter 11.2)
			camera.rotation_degrees.z = sin(_time * TAU * 8.0) * 0.3
		else:
			camera.rotation_degrees.z = 0.0
