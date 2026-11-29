class_name ModelCatalog
extends RefCounted

const WEAPON_FBX := {
	"m416": "res://Models/FBX/Weapons/AssaultRifle2_1.fbx",
	"m16a4": "res://Models/FBX/Weapons/AssaultRifle2_2.fbx",
	"mk47": "res://Models/FBX/Weapons/AssaultRifle2_3.fbx",
	"scar_l": "res://Models/FBX/Weapons/AssaultRifle2_4.fbx",
	"akm": "res://Models/FBX/Weapons/AssaultRifle_1.fbx",
	"m762": "res://Models/FBX/Weapons/AssaultRifle_2.fbx",
	"ace32": "res://Models/FBX/Weapons/AssaultRifle_5.fbx",
	"aug": "res://Models/FBX/Weapons/Bullpup_1.fbx",
	"qbz95": "res://Models/FBX/Weapons/Bullpup_2.fbx",
	"groza": "res://Models/FBX/Weapons/Bullpup_3.fbx",
	"mp5k": "res://Models/FBX/Weapons/SubmachineGun_1.fbx",
	"ump45": "res://Models/FBX/Weapons/SubmachineGun_2.fbx",
	"vector": "res://Models/FBX/Weapons/SubmachineGun_3.fbx",
	"p90": "res://Models/FBX/Weapons/P90/SubmachineGun_03.obj",
	"uzi": "res://Models/FBX/Weapons/SubmachineGun_4.fbx",
	"tommy": "res://Models/FBX/Weapons/SubmachineGun_5.fbx",
	"kar98k": "res://Models/FBX/Weapons/SniperRifle_1.fbx",
	"m24": "res://Models/FBX/Weapons/SniperRifle_2.fbx",
	"awm": "res://Models/FBX/Weapons/SniperRifle_3.fbx",
	"sks": "res://Models/FBX/Weapons/SniperRifle_4.fbx",
	"mini14": "res://Models/FBX/Weapons/SniperRifle_5.fbx",
	"slr": "res://Models/FBX/Weapons/SniperRifle_6.fbx",
	"svd": "res://Models/FBX/Weapons/AssaultRifle_4.fbx",
	"s1897": "res://Models/FBX/Weapons/Shotgun_1.fbx",
	"s686": "res://Models/FBX/Weapons/Shotgun_2.fbx",
	"s12k": "res://Models/FBX/Weapons/AssaultRifle_3.fbx",
	"m590": "res://Models/FBX/Weapons/Shotgun_4.fbx",
	"dbs": "res://Models/FBX/Weapons/Shotgun_ShortStock.fbx",
	"p92": "res://Models/FBX/Weapons/Pistol_1.fbx",
	"p18c": "res://Models/FBX/Weapons/Pistol_2.fbx",
	"deagle": "res://Models/FBX/Weapons/Pistol_6.fbx",
	"r45": "res://Models/FBX/Weapons/Revolver_1.fbx",
	"gl": "res://Models/FBX/Weapons/GrenadeLauncher.fbx",
	"flare": "res://Models/FBX/Weapons/FlareGun.fbx",
}

const ACCESSORY_FBX := {
	"muzzle_suppressor": "res://Models/FBX/Accessories/Silencer_1.fbx",
	"grip_vertical": "res://Models/FBX/Accessories/Grip.fbx",
	"scope_4x": "res://Models/FBX/Accessories/Scope_2.fbx",
	"scope_reddot": "res://Models/FBX/Accessories/Scope_1.fbx",
	"laser_green": "res://Models/FBX/Accessories/Flashlight.fbx",
	"bipod": "res://Models/FBX/Accessories/Bipod.fbx",
	"stock": "res://Models/FBX/Accessories/Stock.fbx",
}

const THROWABLE_FBX := {
	0: "res://Models/FBX/Throwables/Grenade.fbx",
	1: "res://Models/FBX/Throwables/Incendiary_East.fbx",
	2: "res://Models/FBX/Throwables/Flashbang_East.fbx",
	3: "res://Models/FBX/Throwables/Smoke_East.fbx",
}

const PROP_FBX := {
	"container_red": "res://Models/FBX/Props/Container_Red.fbx",
	"container_green": "res://Models/FBX/Props/Container_Green.fbx",
}

const TANK_FBX := [
	"res://Models/FBX/Vehicles/Tank.fbx",
	"res://Models/FBX/Vehicles/Tank2.fbx",
	"res://Models/FBX/Vehicles/Tank3.fbx",
	"res://Models/FBX/Vehicles/Tank4.fbx",
]

static func instantiate_fbx(res_path: String, target_max_extent: float = 0.0, center_pivot: bool = true) -> Node3D:
	if res_path.is_empty() or not ResourceLoader.exists(res_path):
		return null
	var res := load(res_path)
	if res == null:
		return null
	var raw: Node3D = null
	if res is PackedScene:
		raw = (res as PackedScene).instantiate() as Node3D
	elif res is Mesh:
		var mi := MeshInstance3D.new()
		mi.mesh = res as Mesh
		raw = mi
	if raw == null:
		return null

	var wrapper := Node3D.new()
	wrapper.add_child(raw)
	var aabb := _compute_local_aabb(raw, Transform3D.IDENTITY)
	var max_dim := maxf(aabb.size.x, maxf(aabb.size.y, aabb.size.z))
	if target_max_extent > 0.0 and max_dim > 0.0001:
		var s := target_max_extent / max_dim
		raw.scale *= s
		if center_pivot:
			raw.position = -aabb.get_center() * s
	return wrapper

static func _compute_local_aabb(node: Node, parent_xform: Transform3D) -> AABB:
	var xform := parent_xform
	if node is Node3D:
		xform = parent_xform * (node as Node3D).transform
	var aabb := AABB()
	var has_box := false
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		aabb = xform * (node as MeshInstance3D).mesh.get_aabb()
		has_box = true
	for c in node.get_children():
		var sub := _compute_local_aabb(c, xform)
		if sub.size.length_squared() > 0.0:
			aabb = sub if not has_box else aabb.merge(sub)
			has_box = true
	return aabb
