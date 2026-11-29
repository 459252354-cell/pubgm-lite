class_name ErangelLootSpawner
extends RefCounted

const LOOT_DEFS := {
	"m416": {"name": "M416 突击步枪", "cat": "weapon", "path": "res://Models/FBX/Weapons/AssaultRifle2_1.fbx", "size": 0.85, "tier": 2},
	"akm": {"name": "AKM 突击步枪", "cat": "weapon", "path": "res://Models/FBX/Weapons/AssaultRifle_1.fbx", "size": 0.85, "tier": 2},
	"aug": {"name": "AUG 突击步枪", "cat": "weapon", "path": "res://Models/FBX/Weapons/Bullpup_1.fbx", "size": 0.80, "tier": 3},
	"kar98k": {"name": "Kar98k 狙击枪", "cat": "weapon", "path": "res://Models/FBX/Weapons/SniperRifle_1.fbx", "size": 1.05, "tier": 2},
	"awm": {"name": "AWM 狙击枪", "cat": "weapon", "path": "res://Models/FBX/Weapons/SniperRifle_3.fbx", "size": 1.15, "tier": 3},
	"p90": {"name": "P90 冲锋枪", "cat": "weapon", "path": "res://Models/FBX/Weapons/P90/SubmachineGun_03.obj", "size": 0.65, "tier": 2},
	"ump45": {"name": "UMP45 冲锋枪", "cat": "weapon", "path": "res://Models/FBX/Weapons/SubmachineGun_2.fbx", "size": 0.70, "tier": 1},
	"deagle": {"name": "沙漠之鹰", "cat": "weapon", "path": "res://Models/FBX/Weapons/Pistol_6.fbx", "size": 0.35, "tier": 2},
	"first_aid": {"name": "急救包", "cat": "med", "path": "res://Models/Survival/FirstAidKit.fbx", "size": 0.42, "tier": 1},
	"med_kit": {"name": "全能医疗箱", "cat": "med", "path": "res://Models/Survival/FirstAidKit_Hard.fbx", "size": 0.48, "tier": 3},
	"energy_drink": {"name": "能量饮料", "cat": "med", "path": "res://Models/Survival/Can_Red.fbx", "size": 0.25, "tier": 1},
	"gas_can": {"name": "汽油桶 (+40%油量)", "cat": "fuel", "path": "res://Models/Survival/GasCan.fbx", "size": 0.48, "tier": 1},
	"backpack": {"name": "战术背包", "cat": "gear", "path": "res://Models/Survival/Backpack.fbx", "size": 0.50, "tier": 2},
	"frag": {"name": "破片手雷", "cat": "throw", "path": "res://Models/FBX/Throwables/Grenade.fbx", "size": 0.22, "tier": 1},
	"smoke": {"name": "烟雾弹", "cat": "throw", "path": "res://Models/FBX/Throwables/Smoke_East.fbx", "size": 0.24, "tier": 1},
}

static func spawn_random(parent: Node, pos: Vector3, region_tier: int) -> Node3D:
	var candidates: Array[String] = []
	for k in LOOT_DEFS.keys():
		if int(LOOT_DEFS[k]["tier"]) <= region_tier:
			candidates.append(k)
	var pick: String = candidates[randi() % candidates.size()]
	return spawn_specific(parent, pos, pick)

static func spawn_specific(parent: Node, pos: Vector3, loot_id: String) -> Node3D:
	var def: Dictionary = LOOT_DEFS.get(loot_id, LOOT_DEFS["first_aid"])
	var holder := Area3D.new()
	holder.name = "Loot_" + loot_id
	holder.position = pos
	holder.add_to_group("ground_loot")
	holder.set_meta("loot_id", loot_id)
	holder.set_meta("loot_name", def["name"])
	holder.set_meta("loot_cat", def["cat"])

	var col := CollisionShape3D.new()
	var sph := SphereShape3D.new(); sph.radius = 0.8
	col.shape = sph
	holder.add_child(col)

	var model := ModelCatalog.instantiate_fbx(def["path"], float(def["size"]))
	if model != null:
		model.position.y = 0.18
		holder.add_child(model)

	# High-tier subtle golden ground ring
	if int(def["tier"]) >= 2:
		var ring := MeshInstance3D.new()
		ring.mesh = MeshBuilder.new().add_torus(0.02, 0.35, 14, 6).to_mesh("SM_LootRing", false)
		var rmat := StandardMaterial3D.new()
		rmat.albedo_color = Color(1.0, 0.78, 0.2, 0.85)
		rmat.emission_enabled = true
		rmat.emission = Color(1.0, 0.75, 0.2)
		ring.material_override = rmat
		ring.position.y = 0.05
		holder.add_child(ring)

	parent.add_child(holder)
	return holder
