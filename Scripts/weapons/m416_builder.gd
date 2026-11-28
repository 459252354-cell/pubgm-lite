class_name M416Builder
extends RefCounted

static func build_m416() -> Dictionary:
	var root := Node3D.new()
	root.name = "PF_Weapon_M416"

	var visual := Node3D.new()
	visual.name = "Visual"
	root.add_child(visual)

	var attach := Node3D.new()
	attach.name = "Attach"
	root.add_child(attach)

	var poly_mat := StandardMaterial3D.new()
	poly_mat.albedo_texture = load("res://Generated/Textures/T11_Weapon_Polymer.png")
	poly_mat.roughness = 0.78

	var metal_mat := StandardMaterial3D.new()
	metal_mat.albedo_texture = load("res://Generated/Textures/T12_Weapon_BrushedMetal.png")
	metal_mat.metallic = 0.75
	metal_mat.roughness = 0.38

	var parts: Array[MeshInstance3D] = []
	var total_tris := 0

	# Origin is at PistolGrip bottom center; forward is -Z
	# 01 LowerReceiver
	parts.append(_make_part(visual, "01_LowerReceiver",
		MeshBuilder.new().add_box(0.042, 0.068, 0.19, 1).to_mesh("SM_M416_Lower", false, 2500),
		metal_mat, Vector3(0, 0.115, -0.04)))
	# 02 UpperReceiver
	parts.append(_make_part(visual, "02_UpperReceiver",
		MeshBuilder.new().add_box(0.040, 0.056, 0.20, 1).to_mesh("SM_M416_Upper", false, 2500),
		metal_mat, Vector3(0, 0.177, -0.04)))
	# 03 Handguard (4-sided rail profile)
	parts.append(_make_part(visual, "03_Handguard_4Rail",
		MeshBuilder.new().add_box(0.048, 0.054, 0.24, 1).to_mesh("SM_M416_Handguard", false, 2500),
		metal_mat, Vector3(0, 0.175, -0.26)))
	# 04 Barrel
	parts.append(_make_part(visual, "04_Barrel",
		MeshBuilder.new().add_cylinder(0.011, 0.36, 8).to_mesh("SM_M416_Barrel", false, 2500),
		metal_mat, Vector3(0, 0.175, -0.44), Vector3(PI * 0.5, 0, 0)))
	# 05 GasBlock & FrontSight
	parts.append(_make_part(visual, "05_GasBlock_FrontSight",
		MeshBuilder.new().add_box(0.022, 0.052, 0.032, 1).to_mesh("SM_M416_FrontSight", false, 2500),
		metal_mat, Vector3(0, 0.202, -0.39)))
	# 06 PistolGrip (bottom at y=0, z=0)
	parts.append(_make_part(visual, "06_PistolGrip",
		MeshBuilder.new().add_box(0.032, 0.11, 0.048, 1).to_mesh("SM_M416_Grip", false, 2500),
		poly_mat, Vector3(0, 0.052, 0.01), Vector3(deg_to_rad(-18.0), 0, 0)))
	# 07 ChargingHandle
	parts.append(_make_part(visual, "07_ChargingHandle",
		MeshBuilder.new().add_box(0.052, 0.014, 0.035, 1).to_mesh("SM_M416_ChargingHandle", false, 2500),
		metal_mat, Vector3(0, 0.195, 0.065)))
	# 08 BoltCarrier (visible in EjectPort)
	parts.append(_make_part(visual, "08_BoltCarrier",
		MeshBuilder.new().add_box(0.018, 0.022, 0.065, 1).to_mesh("SM_M416_Bolt", false, 2500),
		metal_mat, Vector3(0.014, 0.175, -0.05)))
	# 09 SquareMag
	parts.append(_make_part(visual, "09_SquareMag",
		MeshBuilder.new().add_box(0.026, 0.15, 0.064, 1).to_mesh("SM_M416_Mag", false, 2500),
		poly_mat, Vector3(0, 0.025, -0.095), Vector3(deg_to_rad(8.0), 0, 0)))
	# 10 TelescopicStock (3-slot)
	parts.append(_make_part(visual, "10_TelescopicStock",
		MeshBuilder.new().add_box(0.038, 0.115, 0.22, 1).to_mesh("SM_M416_Stock", false, 2500),
		poly_mat, Vector3(0, 0.145, 0.17)))

	for p in parts:
		total_tris += p.mesh.get_faces().size() / 3

	# Attach sockets (Chapter 2.4)
	var sockets := {
		"Muzzle": Vector3(0, 0.175, -0.62),
		"EjectPort": Vector3(0.025, 0.175, -0.05),
		"Mag": Vector3(0, 0.085, -0.095),
		"Scope": Vector3(0, 0.208, -0.04),
		"Stock": Vector3(0, 0.155, 0.06),
		"Grip": Vector3(0, 0.052, 0.01),
		"Laser": Vector3(0.028, 0.175, -0.28),
		"Foregrip": Vector3(0, 0.144, -0.24),
	}
	for s_name in sockets.keys():
		var marker := Marker3D.new()
		marker.name = s_name
		marker.position = sockets[s_name]
		attach.add_child(marker)

	# Compound BoxCollider (no TrimeshShape3D)
	var col_body := StaticBody3D.new()
	col_body.name = "Collision"
	MeshBuilder.auto_collider(col_body, AABB(Vector3(-0.03, -0.02, -0.62), Vector3(0.06, 0.24, 0.90)), MeshBuilder.ColliderKind.BOX)
	root.add_child(col_body)

	print("[M416Builder] Built 10-part M416 | Total Tris: %d (Budget <= 2400)" % total_tris)
	return {"root": root, "visual": visual, "attach": attach, "parts": parts, "tris": total_tris}

static func build_attachment_mesh(attach_id: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "Att_" + attach_id
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.12, 0.14)
	mat.metallic = 0.55
	mat.roughness = 0.42

	match attach_id:
		"muzzle_suppressor":
			mi.mesh = MeshBuilder.new().add_cylinder(0.020, 0.16, 10).to_mesh("SM_Att_Suppressor", false)
			mi.rotation.x = PI * 0.5
			mi.position = Vector3(0, 0, -0.08)
		"muzzle_compensator":
			mi.mesh = MeshBuilder.new().add_box(0.026, 0.026, 0.06, 1).to_mesh("SM_Att_Comp", false)
			mi.position = Vector3(0, 0, -0.03)
		"grip_vertical":
			mi.mesh = MeshBuilder.new().add_cylinder(0.015, 0.10, 8).to_mesh("SM_Att_VertGrip", false)
			mi.position = Vector3(0, -0.05, 0)
		"scope_4x":
			mi.mesh = MeshBuilder.new().add_cylinder(0.022, 0.15, 10).to_mesh("SM_Att_Scope4x", false)
			mi.rotation.x = PI * 0.5
			mi.position = Vector3(0, 0.024, 0)
		"scope_reddot":
			mi.mesh = MeshBuilder.new().add_box(0.032, 0.034, 0.052, 1).to_mesh("SM_Att_RedDot", false)
			mi.position = Vector3(0, 0.018, 0)
		"laser_green":
			mi.mesh = MeshBuilder.new().add_box(0.020, 0.020, 0.055, 1).to_mesh("SM_Att_Laser", false)
			var beam := MeshInstance3D.new()
			beam.mesh = MeshBuilder.new().add_cylinder(0.002, 4.0, 6).to_mesh("SM_LaserBeam", false)
			beam.rotation.x = PI * 0.5
			beam.position = Vector3(0, 0, -2.0)
			var bmat := StandardMaterial3D.new()
			bmat.albedo_color = Color(0.1, 1.0, 0.25)
			bmat.emission_enabled = true
			bmat.emission = Color(0.1, 1.0, 0.25)
			bmat.emission_energy_multiplier = 2.0
			beam.material_override = bmat
			mi.add_child(beam)
	mi.material_override = mat
	return mi

static func _make_part(parent: Node3D, p_name: String, mesh: ArrayMesh, mat: Material, pos: Vector3, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = p_name
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi
