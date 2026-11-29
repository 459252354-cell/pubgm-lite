class_name ErangelLootSpawner
extends RefCounted

static func spawn_random(parent: Node, pos: Vector3, tier: int) -> void:
	var pool := ["med_first_aid", "med_energy", "ammo", "gas_can", "gun_ar"]
	if tier >= 2:
		pool.append_array(["gun_sr", "med_hard", "backpack"])
	var pick: String = pool[randi() % pool.size()]

	var fbx_path := ""
	match pick:
		"gas_can": fbx_path = "res://Models/Survival/GasCan.fbx"
		"med_first_aid": fbx_path = "res://Models/Survival/FirstAidKit.fbx"
		"med_hard": fbx_path = "res://Models/Survival/FirstAidKit_Hard.fbx"
		"med_energy": fbx_path = "res://Models/Survival/Can_Red.fbx"
		"backpack": fbx_path = "res://Models/Survival/Backpack.fbx"
		"gun_ar": fbx_path = ModelCatalog.WEAPON_FBX.get("m416", "")
		"gun_sr": fbx_path = ModelCatalog.WEAPON_FBX.get("kar98k", "")

	var item := LootItemNode.new()
	item.item_id = pick
	item.is_high_tier = (tier >= 3 or pick in ["gun_sr", "med_hard"])
	item.position = pos
	if not fbx_path.is_empty():
		var fbx := ModelCatalog.instantiate_fbx(fbx_path, 0.45)
		if fbx != null:
			item.add_child(fbx)
	parent.add_child(item)
