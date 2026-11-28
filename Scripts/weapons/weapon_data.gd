class_name WeaponData
extends Resource

@export var id: String = "ar_m416"
@export var display_name: String = "M416"
@export var category: String = "AR"
@export var caliber: String = "5.56mm"
@export var damage: float = 41.0
@export var rpm: float = 750.0
@export var muzzle_velocity: float = 880.0
@export var mag_size: int = 30
@export var reload_empty: float = 2.1
@export var reload_tactical: float = 1.6
@export var vert_recoil: float = 0.8
@export var horiz_recoil: float = 0.3
@export var base_spread: float = 4.0
@export var max_spread: float = 14.0
@export var falloff_start: float = 100.0
@export var falloff_end: float = 300.0
@export var head_multiplier: float = 2.5
@export var body_multiplier: float = 1.0
@export var limb_multiplier: float = 0.8
@export var penetration_level: int = 1
@export var tri_budget: int = 2400
@export var attachment_whitelist: PackedStringArray = PackedStringArray(["Muzzle", "Grip", "Mag", "Stock", "Scope", "Laser"])

static func create_m416() -> WeaponData:
	return WeaponData.new()

func export_to_json() -> String:
	return JSON.stringify({
		"id": id, "display_name": display_name, "category": category, "caliber": caliber,
		"damage": damage, "rpm": rpm, "muzzle_velocity": muzzle_velocity,
		"mag_size": mag_size, "reload_empty": reload_empty, "reload_tactical": reload_tactical,
		"vert_recoil": vert_recoil, "horiz_recoil": horiz_recoil,
		"falloff_start": falloff_start, "falloff_end": falloff_end,
		"tri_budget": tri_budget,
	}, "\t")
