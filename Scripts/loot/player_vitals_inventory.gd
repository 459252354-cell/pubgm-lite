class_name PlayerVitalsInventory
extends Node

signal status_changed(text: String)

var hp: float = 65.0
var energy: float = 0.0
var signal_val: float = 85.0
var in_blue_zone: bool = false

var backpack_level: int = 2
var max_capacity: float = 150.0 # Lv1 120, Lv2 150, Lv3 180
var used_capacity: float = 42.0
var items: Dictionary = {"bandage": 5, "first_aid": 1, "energy_drink": 2, "med_kit": 1}

var active_consumable: ConsumableData = null
var use_timer: float = 0.0
var _energy_heal_accum: float = 0.0

func get_move_speed_multiplier() -> float:
	var mult := 1.0
	if energy >= 100.0: mult *= 1.10
	elif energy > 60.0: mult *= 1.05
	if used_capacity > max_capacity:
		var ratio := clampf((used_capacity - max_capacity) / max_capacity, 0.0, 1.0)
		mult *= lerpf(1.0, 0.70, ratio)
	return mult

func start_use_consumable(cid: String) -> bool:
	if items.get(cid, 0) <= 0 or active_consumable != null:
		return false
	active_consumable = ConsumableData.create_preset(cid)
	use_timer = active_consumable.use_duration
	return true

func interrupt_consumable() -> void:
	if active_consumable != null:
		print("[Consumable] Interrupted: " + active_consumable.display_name)
		active_consumable = null
		use_timer = 0.0

func pickup_within_2m(origin: Vector3, world: World3D) -> String:
	var query := PhysicsShapeQueryParameters3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 2.0
	query.shape = sph
	query.transform = Transform3D(Basis.IDENTITY, origin)
	query.collide_with_areas = true
	var hits := world.direct_space_state.intersect_shape(query, 16)
	var best_item: LootItemNode = null
	for h in hits:
		var c = h["collider"]
		if c is LootItemNode and not c._picked:
			if best_item == null or c.category > best_item.category:
				best_item = c
	if best_item != null:
		var picked_id := best_item.item_id
		used_capacity += best_item.weight
		items[picked_id] = items.get(picked_id, 0) + 1
		best_item.play_pickup(func(): pass)
		return picked_id
	return ""

func _process(delta: float) -> void:
	if active_consumable != null:
		use_timer -= delta
		if use_timer <= 0.0:
			_finish_consumable()

	# Energy decay 0.5/s & heal tick (Chapter 12.4)
	if energy > 0.0:
		if energy > 40.0:
			var interval := 4.0 if energy >= 100.0 else 8.0
			_energy_heal_accum += delta
			if _energy_heal_accum >= interval:
				_energy_heal_accum = 0.0
				hp = minf(100.0, hp + 1.0)
		energy = maxf(0.0, energy - 0.5 * delta)

	# Signal recovery outside zone / drain inside zone
	if in_blue_zone:
		signal_val = maxf(0.0, signal_val - 2.0 * delta)
	else:
		signal_val = minf(100.0, signal_val + 0.5 * delta)

	var use_str := ("使用中: %s (%.1fs)" % [active_consumable.display_name, use_timer]) if active_consumable else "空闲"
	status_changed.emit("HP: %.0f | 能量: %.0f | 信号: %.0f | 背包: %.0f/%.0f (移速x%.2f) | %s" % [
		hp, energy, signal_val, used_capacity, max_capacity, get_move_speed_multiplier(), use_str
	])

func _finish_consumable() -> void:
	var c := active_consumable
	active_consumable = null
	items[c.id] = maxi(0, items.get(c.id, 1) - 1)
	if c.hp_restore > 0.0 and hp < c.hp_cap:
		hp = minf(c.hp_cap, hp + c.hp_restore)
	energy = minf(100.0, energy + c.energy_gain)
	signal_val = minf(100.0, signal_val + c.signal_restore)
