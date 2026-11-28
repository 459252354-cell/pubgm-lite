extends Node3D

var _vitals: PlayerVitalsInventory
@onready var _info_label: Label = $HUD/InfoLabel

func _ready() -> void:
	_vitals = PlayerVitalsInventory.new()
	add_child(_vitals)
	_vitals.status_changed.connect(func(txt: String): _info_label.text = txt)

	var loot_defs := [
		["bandage", LootItemNode.LootCategory.MEDS, false, 4.0],
		["first_aid", LootItemNode.LootCategory.MEDS, false, 10.0],
		["energy_drink", LootItemNode.LootCategory.MEDS, false, 4.0],
		["painkiller", LootItemNode.LootCategory.MEDS, false, 8.0],
		["adrenaline", LootItemNode.LootCategory.MEDS, true, 12.0],
		["med_kit", LootItemNode.LootCategory.MEDS, true, 12.0],
		["ammo_556", LootItemNode.LootCategory.AMMO, false, 5.0],
		["vest_lv3", LootItemNode.LootCategory.ARMOR, true, 15.0],
		["helmet_lv3", LootItemNode.LootCategory.ARMOR, true, 15.0],
	]
	for i in range(loot_defs.size()):
		var item := LootItemNode.new()
		item.item_id = loot_defs[i][0]
		item.category = loot_defs[i][1]
		item.is_high_tier = loot_defs[i][2]
		item.weight = loot_defs[i][3]
		item.position = Vector3((i - 4.0) * 0.9, 0.0, 0.0)
		add_child(item)

func _on_pickup_pressed() -> void:
	var picked := _vitals.pickup_within_2m(Vector3.ZERO, get_world_3d())
	print("[S07 Pickup] Picked: " + picked)

func _on_medkit_pressed() -> void:
	_vitals.start_use_consumable("med_kit")

func _on_interrupt_pressed() -> void:
	_vitals.hp = maxf(10.0, _vitals.hp - 15.0)
	_vitals.interrupt_consumable()

func _on_screenshot_pressed() -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png("user://s07_check.png")
	print("[S07 Screenshot] Saved user://s07_check.png")
