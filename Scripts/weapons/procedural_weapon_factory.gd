class_name ProceduralWeaponFactory
extends RefCounted

static func build_from_spec(spec: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "PF_Weapon_" + spec["id"]
	var style: String = spec["style"]
	var base_col: Color = spec["color"]

	var mat := StandardMaterial3D.new()
	mat.albedo_color = base_col
	mat.metallic = 0.55
	mat.roughness = 0.45

	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_texture = load("res://Generated/Textures/T13_Weapon_Walnut.png")
	wood_mat.roughness = 0.72

	var mb := MeshBuilder.new()
	match style:
		"pistol", "pistol_heavy", "revolver":
			var scale_l := 1.35 if style == "pistol_heavy" else 1.0
			mb.add_box(0.028, 0.036, 0.17 * scale_l, 1)
			mb.combine(MeshBuilder.new().add_box(0.026, 0.09, 0.04, 1), Vector3(0, -0.055, 0.05))
			if style == "revolver":
				mb.combine(MeshBuilder.new().add_cylinder(0.022, 0.045, 8), Vector3(0, 0.0, 0.0))
		"pan":
			mb.add_cylinder(0.13, 0.03, 12)
			mb.combine(MeshBuilder.new().add_box(0.025, 0.018, 0.18, 1), Vector3(0, 0.0, 0.21))
		"blade", "crowbar":
			mb.add_box(0.015, 0.045, 0.42, 1)
			mb.combine(MeshBuilder.new().add_box(0.024, 0.03, 0.12, 1), Vector3(0, 0, 0.24))
		"crossbow":
			mb.add_box(0.04, 0.05, 0.55, 1)
			mb.combine(MeshBuilder.new().add_box(0.48, 0.02, 0.03, 1), Vector3(0, 0.01, -0.24))
		"bow":
			mb.add_box(0.025, 0.85, 0.04, 1)
		"rpg":
			mb.add_tube(0.035, 0.025, 0.95, 10)
			mb.combine(MeshBuilder.new().add_cone(0.055, 0.16, 10), Vector3(0, 0, -0.52))
		_:
			var is_long := style in ["long_dmr", "sniper_heavy", "sniper_amr", "wood_rifle", "lmg_box", "lmg_pan"]
			var is_compact := style in ["smg_compact", "smg_box", "smg_p90", "smg_drum", "smg_helical", "bullpup_short"]
			var body_len := 0.52 if is_long else (0.28 if is_compact else 0.40)
			var barrel_len := 0.42 if is_long else (0.14 if is_compact else 0.26)

			# Receiver + Handguard
			mb.add_box(0.042, 0.075, body_len, 1)
			# Barrel
			var barrel := MeshBuilder.new().add_cylinder(0.014 if style == "vss_int" else 0.011, barrel_len, 8)
			mb.combine(barrel, Vector3(0, 0.01, -(body_len * 0.5 + barrel_len * 0.5)))
			# Grip
			mb.combine(MeshBuilder.new().add_box(0.03, 0.10, 0.04, 1), Vector3(0, -0.07, 0.06))
			# Stock (omit for bullpup)
			if not style.begins_with("bullpup") and style != "smg_p90":
				mb.combine(MeshBuilder.new().add_box(0.036, 0.10, 0.20, 1), Vector3(0, -0.01, body_len * 0.5 + 0.10))
			# Magazine variations
			if style == "lmg_pan":
				mb.combine(MeshBuilder.new().add_cylinder(0.11, 0.04, 12), Vector3(0, 0.06, -0.04))
			elif style == "smg_drum":
				mb.combine(MeshBuilder.new().add_cylinder(0.075, 0.04, 10), Vector3(0, -0.09, -0.05))
			elif style == "lmg_box":
				mb.combine(MeshBuilder.new().add_box(0.12, 0.14, 0.10, 1), Vector3(0.04, -0.09, -0.05))
			elif style == "smg_p90":
				mb.combine(MeshBuilder.new().add_box(0.045, 0.03, 0.24, 1), Vector3(0, 0.055, -0.04))
			else:
				mb.combine(MeshBuilder.new().add_box(0.025, 0.13, 0.05, 1), Vector3(0, -0.09, -0.06))

	var mesh := mb.to_mesh("SM_Weapon_" + spec["id"], false, 2500)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = wood_mat if style.begins_with("wood") else mat
	root.add_child(mi)
	return root
