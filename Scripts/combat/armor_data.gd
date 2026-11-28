class_name ArmorData
extends Resource

enum ArmorSlot { VEST, HELMET }

@export var slot: int = ArmorSlot.VEST
@export var level: int = 1
@export var reduction: float = 0.30
@export var durability: float = 200.0
@export var max_durability: float = 200.0

static func create_vest(lv: int) -> ArmorData:
	var a := ArmorData.new()
	a.slot = ArmorSlot.VEST
	a.level = clampi(lv, 1, 3)
	match a.level:
		1: a.reduction = 0.30; a.durability = 200.0
		2: a.reduction = 0.40; a.durability = 220.0
		3: a.reduction = 0.55; a.durability = 250.0
	a.max_durability = a.durability
	return a

static func create_helmet(lv: int) -> ArmorData:
	var a := ArmorData.new()
	a.slot = ArmorSlot.HELMET
	a.level = clampi(lv, 1, 3)
	match a.level:
		1: a.reduction = 0.25; a.durability = 180.0
		2: a.reduction = 0.35; a.durability = 200.0
		3: a.reduction = 0.50; a.durability = 230.0
	a.max_durability = a.durability
	return a

# Chapter 12.1: If durability > 0, enjoy full reduction, then deduct ceil(raw * 0.5) (min 1)
func absorb_damage(raw_damage: float, is_headshot: bool) -> Dictionary:
	if durability <= 0.0:
		return {"final_damage": raw_damage, "broke": false}

	var effective_red := reduction
	if slot == ArmorSlot.HELMET and is_headshot:
		effective_red = minf(0.85, effective_red + 0.10)

	var final_dmg := raw_damage * (1.0 - effective_red)
	var dur_cost := maxf(1.0, ceilf(raw_damage * 0.5))
	durability = maxf(0.0, durability - dur_cost)
	return {"final_damage": final_dmg, "broke": durability <= 0.0}
