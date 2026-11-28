class_name C130Plane
extends Node3D

@export var flight_speed: float = 70.0
var _props: Array[Node3D] = []

func _ready() -> void:
	_build_c130()

func _build_c130() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.32, 0.36, 0.32)
	mat.roughness = 0.65

	var prop_mat := StandardMaterial3D.new()
	prop_mat.albedo_color = Color(0.12, 0.12, 0.14)

	var mb := MeshBuilder.new()
	# Fuselage radius 1.6m, length 24m (Chapter 11.1)
	var fuse := MeshBuilder.new().add_cylinder(1.6, 24.0, 14)
	mb.combine(fuse)
	var hull_mi := MeshInstance3D.new()
	hull_mi.mesh = mb.to_mesh("SM_C130_Fuselage", false, 5000)
	hull_mi.rotation.x = PI * 0.5
	hull_mi.material_override = mat
	add_child(hull_mi)

	# High monoplane wing & tailplane
	var wing_mi := MeshInstance3D.new()
	wing_mi.mesh = MeshBuilder.new().add_box(28.0, 0.35, 3.6, 1).to_mesh("SM_C130_Wing", false, 5000)
	wing_mi.position = Vector3(0, 1.3, -1.0)
	wing_mi.material_override = mat
	add_child(wing_mi)

	var tail_mi := MeshInstance3D.new()
	tail_mi.mesh = MeshBuilder.new().add_box(10.0, 0.25, 2.0, 1).combine(MeshBuilder.new().add_box(0.3, 4.2, 2.2, 1), Vector3(0, 2.0, 0)).to_mesh("SM_C130_Tail", false, 5000)
	tail_mi.position = Vector3(0, 1.0, 11.0)
	tail_mi.material_override = mat
	add_child(tail_mi)

	# 4 Engines + 2400 RPM cross-quad propellers
	for x_off in [-8.5, -4.2, 4.2, 8.5]:
		var eng := MeshInstance3D.new()
		eng.mesh = MeshBuilder.new().add_cylinder(0.45, 2.4, 8).to_mesh("SM_C130_Eng", false)
		eng.rotation.x = PI * 0.5
		eng.position = Vector3(x_off, 1.0, -2.5)
		eng.material_override = mat
		add_child(eng)

		var prop_hub := Node3D.new()
		prop_hub.position = Vector3(x_off, 1.0, -3.8)
		var b1 := MeshInstance3D.new()
		b1.mesh = MeshBuilder.new().add_billboard(2.8, 0.25).to_mesh("SM_Prop1", false)
		b1.material_override = prop_mat
		var b2 := MeshInstance3D.new()
		b2.mesh = MeshBuilder.new().add_billboard(0.25, 2.8).to_mesh("SM_Prop2", false)
		b2.material_override = prop_mat
		prop_hub.add_child(b1)
		prop_hub.add_child(b2)
		add_child(prop_hub)
		_props.append(prop_hub)

func _process(delta: float) -> void:
	position.z -= flight_speed * delta
	# 2400 RPM = 40 rev/s
	var rot_rad := 40.0 * TAU * delta
	for p in _props:
		p.rotation.z += rot_rad
