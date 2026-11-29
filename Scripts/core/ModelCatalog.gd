class_name ModelCatalog
extends RefCounted

const WEAPON_FBX := {
	# ARs (AssaultRifle2 = AR-15 family, AssaultRifle = AK family, Bullpup = AUG/QBZ/Groza)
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
	# SMGs
	"mp5k": "res://Models/FBX/Weapons/SubmachineGun_1.fbx",
	"ump45": "res://Models/FBX/Weapons/SubmachineGun_2.fbx",
	"vector": "res://Models/FBX/Weapons/SubmachineGun_3.fbx",
	"p90": "res://Models/FBX/Weapons/SubmachineGun_3.fbx",
	"uzi": "res://Models/FBX/Weapons/SubmachineGun_4.fbx",
	"tommy": "res://Models/FBX/Weapons/SubmachineGun_5.fbx",
	"pp19": "res://Models/FBX/Weapons/SubmachineGun_5.fbx",
	# Snipers & DMRs
	"kar98k": "res://Models/FBX/Weapons/SniperRifle_1.fbx",
	"m24": "res://Models/FBX/Weapons/SniperRifle_2.fbx",
	"awm": "res://Models/FBX/Weapons/SniperRifle_3.fbx",
	"sks": "res://Models/FBX/Weapons/SniperRifle_4.fbx",
	"mini14": "res://Models/FBX/Weapons/SniperRifle_5.fbx",
	"slr": "res://Models/FBX/Weapons/SniperRifle_6.fbx",
	"svd": "res://Models/FBX/Weapons/AssaultRifle_4.fbx",
	"amr": "res://Models/FBX/Weapons/SniperRifle_3.fbx",
	"win94": "res://Models/FBX/Weapons/Shotgun_3.fbx",
	# Shotguns
	"s1897": "res://Models/FBX/Weapons/Shotgun_1.fbx",
	"s686": "res://Models/FBX/Weapons/Shotgun_2.fbx",
	"s12k": "res://Models/FBX/Weapons/AssaultRifle_3.fbx",
	"m590": "res://Models/FBX/Weapons/Shotgun_4.fbx",
	"dbs": "res://Models/FBX/Weapons/Shotgun_ShortStock.fbx",
	# Pistols & Revolvers
	"p92": "res://Models/FBX/Weapons/Pistol_1.fbx",
	"p18c": "res://Models/FBX/Weapons/Pistol_2.fbx",
	"dual_beretta": "res://Models/FBX/Weapons/Pistol_3.fbx",
	"deagle": "res://Models/FBX/Weapons/Pistol_6.fbx",
	"r45": "res://Models/FBX/Weapons/Revolver_1.fbx",
	"m1873": "res://Models/FBX/Weapons/Revolver_3.fbx",
	# Special
	"gl": "res://Models/FBX/Weapons/GrenadeLauncher.fbx",
	"flare": "res://Models/FBX/Weapons/FlareGun.fbx",
}

const ACCESSORY_FBX := {
	"muzzle_suppressor": "res://Models/FBX/Accessories/Silencer_1.fbx",
	"muzzle_compensator": "res://Models/FBX/Accessories/Silencer_Short.fbx",
	"grip_vertical": "res://Models/FBX/Accessories/Grip.fbx",
	"scope_4x": "res://Models/FBX/Accessories/Scope_2.fbx",
	"scope_reddot": "res://Models/FBX/Accessories/Scope_1.fbx",
	"laser_green": "res://Models/FBX/Accessories/Flashlight.fbx",
	"bipod": "res://Models/FBX/Accessories/Bipod.fbx",
	"stock": "res://Models/FBX/Accessories/Stock.fbx",
}

const THROWABLE_FBX := {
	0: "res://Models/FBX/Throwables/Grenade.fbx",         # FRAG
	1: "res://Models/FBX/Throwables/Incendiary_East.fbx", # MOLOTOV
	2: "res://Models/FBX/Throwables/Flashbang_East.fbx",  # FLASHBANG
	3: "res://Models/FBX/Throwables/Smoke_East.fbx",      # SMOKE
}

const PROP_FBX := {
	"container_red": "res://Models/FBX/Props/Container_Red.fbx",
	"container_green": "res://Models/FBX/Props/Container_Green.fbx",
	"ammo_40mm": "res://Models/FBX/Weapons/Ammo_grenade_launcher.fbx",
}

const TANK_FBX := [
	"res://Models/FBX/Vehicles/Tank.fbx",
	"res://Models/FBX/Vehicles/Tank2.fbx",
	"res://Models/FBX/Vehicles/Tank3.fbx",
	"res://Models/FBX/Vehicles/Tank4.fbx",
]

static func instantiate_fbx(res_path: String, target_max_extent: float = 0.0) -> Node3D:
	if res_path.is_empty() or not ResourceLoader.exists(res_path):
		return null
	var packed := load(res_path) as PackedScene
	if packed == null:
		return null
	var inst := packed.instantiate() as Node3D
	if inst != null and target_max_extent > 0.0:
		var aabb := _compute_aabb(inst)
		var max_dim := maxf(aabb.size.x, maxf(aabb.size.y, aabb.size.z))
		if max_dim > 0.001:
			var s := target_max_extent / max_dim
			inst.scale = Vector3.ONE * s
	return inst

static func _compute_aabb(node: Node3D) -> AABB:
	var aabb := AABB()
	var first := true
	for c in node.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		if mi.mesh != null:
			var b := mi.mesh.get_aabb()
			if first:
				aabb = b
				first = false
			else:
				aabb = aabb.merge(b)
	return aabb
