class_name CharacterSkeletonBuilder
extends RefCounted

const BONE_DEFS := [
	["Hips", -1, Vector3(0.0, 0.95, 0.0)],
	["Spine", 0, Vector3(0.0, 0.15, 0.0)],
	["Spine1", 1, Vector3(0.0, 0.22, 0.0)],
	["Neck", 2, Vector3(0.0, 0.20, 0.0)],
	["Head", 3, Vector3(0.0, 0.14, 0.0)],
	["LeftUpperArm", 2, Vector3(-0.20, 0.16, 0.0)],
	["LeftLowerArm", 5, Vector3(-0.26, 0.0, 0.0)],
	["LeftHand", 6, Vector3(-0.24, 0.0, 0.0)],
	["RightUpperArm", 2, Vector3(0.20, 0.16, 0.0)],
	["RightLowerArm", 8, Vector3(0.26, 0.0, 0.0)],
	["RightHand", 9, Vector3(0.24, 0.0, 0.0)],
	["LeftUpperLeg", 0, Vector3(-0.10, -0.05, 0.0)],
	["LeftLowerLeg", 11, Vector3(0.0, -0.44, 0.0)],
	["LeftFoot", 12, Vector3(0.0, -0.42, 0.0)],
	["RightUpperLeg", 0, Vector3(0.10, -0.05, 0.0)],
	["RightLowerLeg", 14, Vector3(0.0, -0.44, 0.0)],
	["RightFoot", 15, Vector3(0.0, -0.42, 0.0)],
	["WeaponMount", 10, Vector3(0.0, 0.0, -0.08)],
	["LeftHandIK_Target", 2, Vector3(-0.10, 0.04, -0.35)],
	["RightHandIK_Target", 2, Vector3(0.12, 0.02, -0.25)],
	["LookAt", 4, Vector3(0.0, 0.0, -1.0)],
]

static func build_humanoid_skeleton() -> Skeleton3D:
	var skel := Skeleton3D.new()
	skel.name = "HumanoidSkeleton"
	for b in BONE_DEFS:
		var idx := skel.add_bone(b[0])
		if b[1] >= 0:
			skel.set_bone_parent(idx, b[1])
		skel.set_bone_rest(idx, Transform3D(Basis.IDENTITY, b[2]))
		skel.set_bone_pose_position(idx, b[2])
	return skel

static func build_third_person_character(skel: Skeleton3D, camo_mat: StandardMaterial3D) -> int:
	var total_tris := 0
	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = Color(0.78, 0.63, 0.52)
	skin_mat.roughness = 0.75

	var gear_mat := StandardMaterial3D.new()
	gear_mat.albedo_color = Color(0.16, 0.18, 0.15)
	gear_mat.roughness = 0.8

	# Torso & Backpack
	total_tris += _attach_part(skel, "Spine1", "SM_Char_Torso",
		MeshBuilder.new().add_box(0.36, 0.44, 0.22, 1).to_mesh("SM_Char_Torso", false, 4000),
		camo_mat, Vector3(0, 0.02, 0))
	total_tris += _attach_part(skel, "Spine1", "SM_Char_Backpack",
		MeshBuilder.new().add_box(0.28, 0.36, 0.16, 1).to_mesh("SM_Char_Backpack", false, 4000),
		gear_mat, Vector3(0, 0.02, 0.19))

	# Head + Tactical Helmet
	total_tris += _attach_part(skel, "Head", "SM_Char_Head",
		MeshBuilder.new().add_sphere(0.11, 10, 8).to_mesh("SM_Char_Head", false, 4000),
		skin_mat, Vector3(0, 0.08, 0))
	total_tris += _attach_part(skel, "Head", "SM_Char_Helmet",
		MeshBuilder.new().add_sphere(0.125, 10, 6).to_mesh("SM_Char_Helmet", false, 4000),
		gear_mat, Vector3(0, 0.11, 0))

	# Arms
	for side in ["Left", "Right"]:
		total_tris += _attach_part(skel, side + "UpperArm", "SM_Char_" + side + "UA",
			MeshBuilder.new().add_cylinder(0.055, 0.26, 8).to_mesh("SM_Char_UA", false, 4000),
			camo_mat, Vector3(-0.13 if side == "Left" else 0.13, 0, 0), Vector3(0, 0, PI * 0.5))
		total_tris += _attach_part(skel, side + "LowerArm", "SM_Char_" + side + "LA",
			MeshBuilder.new().add_cylinder(0.045, 0.24, 8).to_mesh("SM_Char_LA", false, 4000),
			camo_mat, Vector3(-0.12 if side == "Left" else 0.12, 0, 0), Vector3(0, 0, PI * 0.5))
		total_tris += _attach_part(skel, side + "Hand", "SM_Char_" + side + "Hand",
			MeshBuilder.new().add_box(0.07, 0.05, 0.09, 1).to_mesh("SM_Char_Hand", false, 4000),
			gear_mat, Vector3.ZERO)

	# Legs & Boots
	for side in ["Left", "Right"]:
		total_tris += _attach_part(skel, side + "UpperLeg", "SM_Char_" + side + "UL",
			MeshBuilder.new().add_cylinder(0.075, 0.42, 8).to_mesh("SM_Char_UL", false, 4000),
			camo_mat, Vector3(0, -0.21, 0))
		total_tris += _attach_part(skel, side + "LowerLeg", "SM_Char_" + side + "LL",
			MeshBuilder.new().add_cylinder(0.06, 0.40, 8).to_mesh("SM_Char_LL", false, 4000),
			camo_mat, Vector3(0, -0.20, 0))
		total_tris += _attach_part(skel, side + "Foot", "SM_Char_" + side + "Boot",
			MeshBuilder.new().add_box(0.10, 0.09, 0.24, 1).to_mesh("SM_Char_Boot", false, 4000),
			gear_mat, Vector3(0, -0.04, -0.05))

	print("[CharacterSkeletonBuilder] Third-Person Total Tris: %d (Budget <= 4000)" % total_tris)
	return total_tris

static func build_fps_arms(parent: Node3D, camo_mat: StandardMaterial3D) -> Dictionary:
	var arms_root := Node3D.new()
	arms_root.name = "FPS_Arms_Root"
	parent.add_child(arms_root)

	var glove_mat := StandardMaterial3D.new()
	glove_mat.albedo_color = Color(0.14, 0.14, 0.16)
	glove_mat.roughness = 0.7

	var strap_mat := StandardMaterial3D.new()
	strap_mat.albedo_color = Color(0.28, 0.24, 0.18)

	var tris := 0
	var weapon_mount := Node3D.new()
	weapon_mount.name = "FPS_WeaponMount"
	weapon_mount.position = Vector3(0.26, -0.20, -0.42)
	arms_root.add_child(weapon_mount)

	# Right forearm + wrist strap + glove
	var r_sleeve := MeshBuilder.new().add_cylinder(0.046, 0.34, 8).to_mesh("SM_FPS_RightSleeve", false, 1000)
	var r_strap := MeshBuilder.new().add_tube(0.052, 0.045, 0.05, 8).to_mesh("SM_FPS_WristStrap", false, 1000)
	var r_glove := MeshBuilder.new().add_box(0.075, 0.06, 0.11, 1).to_mesh("SM_FPS_RightGlove", false, 1000)
	tris += (r_sleeve.get_faces().size() + r_strap.get_faces().size() + r_glove.get_faces().size()) / 3

	_add_mesh_node(weapon_mount, "RightSleeve", r_sleeve, camo_mat, Vector3(0.04, -0.06, 0.22), Vector3(PI * 0.45, 0.15, 0))
	_add_mesh_node(weapon_mount, "RightWristStrap", r_strap, strap_mat, Vector3(0.01, -0.02, 0.08), Vector3(PI * 0.45, 0.15, 0))
	_add_mesh_node(weapon_mount, "RightGlove", r_glove, glove_mat, Vector3(0.0, 0.0, 0.0), Vector3.ZERO)

	# Left forearm + glove supporting handguard
	var l_sleeve := MeshBuilder.new().add_cylinder(0.044, 0.36, 8).to_mesh("SM_FPS_LeftSleeve", false, 1000)
	var l_glove := MeshBuilder.new().add_box(0.072, 0.055, 0.10, 1).to_mesh("SM_FPS_LeftGlove", false, 1000)
	tris += (l_sleeve.get_faces().size() + l_glove.get_faces().size()) / 3

	_add_mesh_node(weapon_mount, "LeftSleeve", l_sleeve, camo_mat, Vector3(-0.22, -0.08, 0.04), Vector3(PI * 0.42, -0.45, 0))
	_add_mesh_node(weapon_mount, "LeftGlove", l_glove, glove_mat, Vector3(-0.10, -0.01, -0.14), Vector3.ZERO)

	print("[CharacterSkeletonBuilder] FPS Arms Total Tris: %d (Budget <= 1000)" % tris)
	return {"root": arms_root, "weapon_mount": weapon_mount, "tris": tris}

static func _attach_part(skel: Skeleton3D, bone_name: String, node_name: String, mesh: ArrayMesh, mat: Material, offset: Vector3, rot: Vector3 = Vector3.ZERO) -> int:
	var attach := BoneAttachment3D.new()
	attach.name = "Attach_" + node_name
	attach.bone_name = bone_name
	skel.add_child(attach)
	_add_mesh_node(attach, node_name, mesh, mat, offset, rot)
	return mesh.get_faces().size() / 3

static func _add_mesh_node(parent: Node3D, node_name: String, mesh: ArrayMesh, mat: Material, offset: Vector3, rot: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = offset
	mi.rotation = rot
	parent.add_child(mi)
	return mi
