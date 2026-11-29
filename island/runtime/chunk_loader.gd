class_name ChunkLoader
extends Node3D

const CHUNK := 500.0
const HALF := CHUNK * 0.5
const LOAD_R := 1
const KEEP_R := 2
const THROTTLE := 0.2

var loaded: Dictionary = {}
var _timer: float = 0.0
var _target: Node3D

func set_target(t: Node3D) -> void:
	_target = t

func force_load_around(world_pos: Vector3) -> void:
	var cx := int(floor((world_pos.x + 4000.0) / CHUNK))
	var cz := int(floor((world_pos.z + 4000.0) / CHUNK))
	for dz in range(-LOAD_R, LOAD_R + 1):
		for dx in range(-LOAD_R, LOAD_R + 1):
			var k := Vector2i(cx + dx, cz + dz)
			if k.x >= 0 and k.y >= 0 and k.x <= 15 and k.y <= 15 and not loaded.has(k):
				_load_chunk(k)

func _physics_process(delta: float) -> void:
	_timer -= delta
	if _timer > 0.0 or _target == null:
		return
	_timer = THROTTLE
	var cp := _target.global_position
	var cx := int(floor((cp.x + 4000.0) / CHUNK))
	var cz := int(floor((cp.z + 4000.0) / CHUNK))
	force_load_around(cp)

	var kill: Array[Vector2i] = []
	for k in loaded.keys():
		if absi(k.x - cx) > KEEP_R or absi(k.y - cz) > KEEP_R:
			kill.append(k)
	for k in kill:
		loaded[k].queue_free()
		loaded.erase(k)

func _load_chunk(k: Vector2i) -> void:
	var node := Node3D.new()
	node.name = "C_%d_%d" % [k.x, k.y]
	var tc := TerrainChunk.new()
	node.add_child(tc)
	tc.build(k)

	var origin := Vector2(k.x * CHUNK - 4000.0 + HALF, k.y * CHUNK - 4000.0 + HALF)
	_populate_city_and_nature(node, origin)
	add_child(node)
	loaded[k] = node

func _populate_city_and_nature(chunk_node: Node3D, origin: Vector2) -> void:
	for r_name in IslandRegions.REGIONS.keys():
		var cfg: Dictionary = IslandRegions.REGIONS[r_name]
		var c: Vector2 = cfg["pos"]
		if absf(c.x - origin.x) > HALF + float(cfg["radius"]) or absf(c.y - origin.y) > HALF + float(cfg["radius"]):
			continue
		var count := int(float(cfg["radius"]) * float(cfg["dens"]) * 0.06)
		for i in range(count):
			var ang := float(i) * 2.399
			var r: float = sqrt(float(i + 1) / float(maxi(1, count))) * float(cfg["radius"]) * 0.72
			var x: float = c.x + cos(ang) * r
			var z: float = c.y + sin(ang) * r
			if absf(x - origin.x) > HALF or absf(z - origin.y) > HALF: continue
			var p := Vector3(x, 0, z)
			if not TerrainDB.is_land(p): continue
			p.y = TerrainDB.height_at(p)
			var b_spec: Dictionary = ErangelBuildingFactory.BUILDING_CATALOG[i % 18]
			var b := ErangelBuildingFactory.build_building(b_spec)
			b.position = p
			b.rotation.y = float(i % 4) * PI * 0.5
			chunk_node.add_child(b)
			# Spawn 2 ground loot items near building entrance
			ErangelLootSpawner.spawn_random(chunk_node, p + Vector3(2.5, 0.0, 2.5), int(cfg["loot"]))
			ErangelLootSpawner.spawn_random(chunk_node, p + Vector3(-2.5, 0.0, 2.0), int(cfg["loot"]))

	# Realistic Pripyat Nature (MEGAKIT Pine, CommonTree, Bush, Rock retextured to desaturated olive/grey-brown)
	var nat_paths := [
		["res://Models/Nature/Pine_1.fbx", 8.5],
		["res://Models/Nature/CommonTree_1.fbx", 7.5],
		["res://Models/Nature/Bush_Common.fbx", 1.8],
		["res://Models/Nature/Rock_Medium_1.fbx", 2.4],
	]
	for t_idx in range(28):
		var tx := origin.x + sin(float(t_idx) * 12.9898) * (HALF * 0.9)
		var tz := origin.y + cos(float(t_idx) * 78.233) * (HALF * 0.9)
		var tp := Vector3(tx, 0, tz)
		if not TerrainDB.is_land(tp): continue
		tp.y = TerrainDB.height_at(tp)
		var pick: Array = nat_paths[t_idx % nat_paths.size()]
		var nat := ModelCatalog.instantiate_fbx(pick[0], float(pick[1]))
		if nat != null:
			nat.position = tp
			nat.rotation.y = float(t_idx) * 1.1
			_apply_pripyat_nature_tint(nat, t_idx % nat_paths.size() == 3)
			chunk_node.add_child(nat)

static func _apply_pripyat_nature_tint(node: Node, is_rock: bool) -> void:
	for c in node.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#7A756A") if is_rock else Color("#4A5A3A")
		mat.roughness = 0.88
		mi.material_override = mat
