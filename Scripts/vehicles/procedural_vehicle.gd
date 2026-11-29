class_name ProceduralVehicle
extends VehicleBody3D

@export var data: VehicleData
var hp: float = 500.0
var fuel: float = 100.0
var max_fuel: float = 100.0
var is_wrecked: bool = false
var wheels: Array[VehicleWheel3D] = []
var tire_hp: Array[float] = [100.0, 100.0, 100.0, 100.0]
var _body_mi: MeshInstance3D

func build_vehicle(vid: String) -> void:
	data = VehicleData.get_preset(vid)
	hp = data.max_hp
	mass = data.mass_kg

	var mat := StandardMaterial3D.new()
	match vid:
		"sedan": mat.albedo_color = Color(0.22, 0.30, 0.42) # desaturated Eastern European sedan
		"jeep": mat.albedo_color = Color(0.26, 0.32, 0.22)
		"buggy": mat.albedo_color = Color(0.55, 0.45, 0.24)
		_: mat.albedo_color = Color(0.32, 0.32, 0.34)
	mat.roughness = 0.65

	var tire_mat := StandardMaterial3D.new()
	tire_mat.albedo_color = Color(0.10, 0.10, 0.11)

	var chassis_size := Vector3(1.85, 0.65, 4.2) if vid != "buggy" else Vector3(1.75, 0.45, 3.3)
	var mb := MeshBuilder.new().add_box(chassis_size.x, chassis_size.y, chassis_size.z, 1)
	if vid == "jeep":
		mb.combine(MeshBuilder.new().add_box(1.70, 0.72, 2.5, 1), Vector3(0, 0.68, 0.2))
	elif vid == "sedan":
		mb.combine(MeshBuilder.new().add_box(1.60, 0.55, 2.0, 1), Vector3(0, 0.58, 0.1))
	elif vid == "buggy":
		mb.combine(MeshBuilder.new().add_box(1.10, 0.55, 1.4, 1), Vector3(0, 0.45, 0.2))

	_body_mi = MeshInstance3D.new()
	_body_mi.mesh = mb.to_mesh("SM_Vehicle_" + vid, false, 6000)
	_body_mi.position.y = 0.65
	_body_mi.material_override = mat
	add_child(_body_mi)

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = chassis_size
	col.shape = box
	col.position.y = 0.65
	add_child(col)

	var wheel_radius := 0.38 if vid == "sedan" else 0.46
	var wheel_z := chassis_size.z * 0.34
	var wheel_x := chassis_size.x * 0.52
	var wheel_mesh := MeshBuilder.new().add_cylinder(wheel_radius, 0.26, 12).to_mesh("SM_Wheel", false)

	for w_def in [
		[Vector3(-wheel_x, wheel_radius, -wheel_z), true],
		[Vector3(wheel_x, wheel_radius, -wheel_z), true],
		[Vector3(-wheel_x, wheel_radius, wheel_z), false],
		[Vector3(wheel_x, wheel_radius, wheel_z), false],
	]:
		var w := VehicleWheel3D.new()
		w.position = w_def[0]
		w.use_as_steering = w_def[1]
		w.use_as_traction = data.is_awd or not w_def[1]
		w.wheel_radius = wheel_radius
		w.suspension_travel = 0.25
		w.suspension_stiffness = 28.0 if vid == "jeep" else 42.0
		var wmi := MeshInstance3D.new()
		wmi.mesh = wheel_mesh
		wmi.rotation.z = PI * 0.5
		wmi.material_override = tire_mat
		w.add_child(wmi)
		add_child(w)
		wheels.append(w)

func _physics_process(delta: float) -> void:
	if is_wrecked:
		engine_force = 0.0
		return
	if absf(engine_force) > 1.0 and fuel > 0.0:
		fuel = maxf(0.0, fuel - 0.8 * delta)
	if fuel <= 0.0:
		engine_force = 0.0

func refuel_with_gascan() -> void:
	fuel = minf(max_fuel, fuel + 40.0)
	print("[Vehicle] Refueled +40%% with GasCan -> %.1f%%" % fuel)

func burst_tire(wheel_idx: int) -> void:
	if wheel_idx < 0 or wheel_idx >= wheels.size(): return
	tire_hp[wheel_idx] = 0.0
	wheels[wheel_idx].use_as_traction = false
	wheels[wheel_idx].wheel_friction_slip = 1.2

func explode_to_wreck() -> void:
	if is_wrecked: return
	is_wrecked = true
	hp = 0.0
	var wreck_mat := StandardMaterial3D.new()
	wreck_mat.albedo_color = Color(0.12, 0.10, 0.09)
	_body_mi.material_override = wreck_mat
	for c in get_children():
		if c is CollisionShape3D: c.disabled = true
