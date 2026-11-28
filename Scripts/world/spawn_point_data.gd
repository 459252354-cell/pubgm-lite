class_name SpawnPointData
extends Resource

enum ZoneTier { WILD, CORE, VAULT }

@export var local_position: Vector3 = Vector3.ZERO
@export var spawn_chance: float = 0.85
@export var zone_tier: int = ZoneTier.CORE
@export var item_table: PackedStringArray = PackedStringArray(["m416", "akm", "first_aid", "vest_lv2", "ammo_556"])
@export var respawn_rule: String = "once_per_match"

static func compute_final_weight(base_weight: float, zone_tier: int, elapsed_minutes: float, minutes_since_airdrop: float, is_rare: bool) -> float:
	var area_mult := 1.0
	match zone_tier:
		ZoneTier.CORE: area_mult = 5.0
		ZoneTier.VAULT: area_mult = 8.0

	var time_mult := 1.0
	if elapsed_minutes > 15.0: time_mult = 0.5
	elif elapsed_minutes > 5.0: time_mult = 0.8

	var airdrop_mult := 1.2 if (is_rare and minutes_since_airdrop > 10.0) else 1.0
	var dynamic_factor := clampf(area_mult * time_mult * airdrop_mult, 0.5, 2.0)
	return base_weight * area_mult * time_mult * airdrop_mult * (dynamic_factor / maxf(0.01, area_mult * time_mult * airdrop_mult))
