class_name AirdropSystem
extends Node3D

static func call_airdrop(parent: Node, drop_pos: Vector3) -> Node3D:
	var crate := Node3D.new()
	crate.name = "PF_Airdrop_Crate"
	crate.position = Vector3(drop_pos.x, 45.0, drop_pos.z)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.75, 0.16, 0.16)
	var box := MeshInstance3D.new()
	box.mesh = MeshBuilder.new().add_box(1.4, 1.1, 1.4, 1).to_mesh("SM_AirdropCrate", false)
	box.material_override = mat
	crate.add_child(box)

	# Parachute canopy
	var chute := MeshInstance3D.new()
	chute.mesh = MeshBuilder.new().add_sphere(2.2, 12, 6).to_mesh("SM_AirdropChute", false)
	chute.scale = Vector3(1.0, 0.55, 1.0)
	chute.position.y = 3.2
	var cmat := StandardMaterial3D.new()
	cmat.albedo_texture = load("res://Generated/Textures/T20_Parachute_Camo.png")
	chute.material_override = cmat
	crate.add_child(chute)

	# Red smoke column (Chapter 17.3)
	var smoke_mat := StandardMaterial3D.new()
	smoke_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smoke_mat.albedo_color = Color(0.95, 0.2, 0.2, 0.35)
	smoke_mat.emission_enabled = true
	smoke_mat.emission = Color(0.95, 0.15, 0.15)
	var smoke := MeshInstance3D.new()
	smoke.mesh = MeshBuilder.new().add_cylinder(0.35, 12.0, 8, false, false).to_mesh("SM_AirdropSmoke", false)
	smoke.position.y = 6.0
	smoke.material_override = smoke_mat
	smoke.visible = false
	crate.add_child(smoke)

	parent.add_child(crate)
	var tw := crate.create_tween()
	tw.tween_property(crate, "position:y", 0.55, 4.0)
	tw.tween_callback(func():
		chute.visible = false
		smoke.visible = true
		print("[Airdrop] Landed at %s (AWM/M249/Groza + Lv3 Armor + MedKit)" % str(drop_pos))
	)
	return crate
