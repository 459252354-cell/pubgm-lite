class_name IslandRegions
extends RefCounted

const REGIONS := {
	"MilitaryBase": {"pos": Vector2(2600, 2900), "radius": 620, "dens": 1.00, "loot": 3, "veh": 4},
	"PortP": {"pos": Vector2(-3100, 2400), "radius": 480, "dens": 0.80, "loot": 3, "veh": 5},
	"School": {"pos": Vector2(1000, -400), "radius": 300, "dens": 0.65, "loot": 2, "veh": 2},
	"Hospital": {"pos": Vector2(200, 700), "radius": 280, "dens": 0.60, "loot": 2, "veh": 2},
	"GhostTown": {"pos": Vector2(-1400, -900), "radius": 340, "dens": 0.55, "loot": 2, "veh": 3},
	"Factory": {"pos": Vector2(-2500, 1200), "radius": 360, "dens": 0.70, "loot": 3, "veh": 3},
	"Graveyard": {"pos": Vector2(1900, 900), "radius": 260, "dens": 0.45, "loot": 2, "veh": 2},
	"Reservoir": {"pos": Vector2(-600, -2100), "radius": 300, "dens": 0.35, "loot": 1, "veh": 2},
	"Battlement": {"pos": Vector2(2200, -1800), "radius": 280, "dens": 0.40, "loot": 2, "veh": 2},
	"Novorepnoye": {"pos": Vector2(3300, 100), "radius": 300, "dens": 0.50, "loot": 2, "veh": 4},
	"Georgopol": {"pos": Vector2(-1800, 2100), "radius": 420, "dens": 0.70, "loot": 3, "veh": 6},
	"Yasnaya": {"pos": Vector2(1200, -3200), "radius": 340, "dens": 0.50, "loot": 2, "veh": 3},
	"Lipovka": {"pos": Vector2(-3400, -600), "radius": 260, "dens": 0.40, "loot": 1, "veh": 3},
	"Zharki": {"pos": Vector2(-2300, -2900), "radius": 300, "dens": 0.45, "loot": 2, "veh": 3},
	"Farm": {"pos": Vector2(300, 2600), "radius": 240, "dens": 0.35, "loot": 1, "veh": 2},
	"Villa": {"pos": Vector2(2900, -2900), "radius": 300, "dens": 0.30, "loot": 2, "veh": 5},
	"Radar": {"pos": Vector2(100, -3700), "radius": 200, "dens": 0.30, "loot": 2, "veh": 1},
	"Pochinki": {"pos": Vector2(-200, 300), "radius": 400, "dens": 0.75, "loot": 3, "veh": 5},
}

const OUTPOSTS := [
	{"pos": Vector2(1700, 1900), "count": 4},
	{"pos": Vector2(-1000, 1500), "count": 3},
	{"pos": Vector2(2600, 900), "count": 5},
	{"pos": Vector2(-900, -1400), "count": 4},
	{"pos": Vector2(3400, -1200), "count": 3},
	{"pos": Vector2(-3000, 100), "count": 4},
	{"pos": Vector2(700, -2600), "count": 5},
]

static func region_names() -> Array:
	return REGIONS.keys()
