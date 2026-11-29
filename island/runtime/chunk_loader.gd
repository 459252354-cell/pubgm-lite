class_name ChunkLoader
extends Node3D

const CHUNK := 500.0
const HALF := CHUNK * 0.5
const LOAD_R := 1 # 3x3 resident chunks
const KEEP_R := 2
const THROTTLE := 0.2

var loaded: Dictionary = {}
var _timer: float = 0.0
var _target: Node3D

func set_target(t: Node3D) -> void:
	_target = t

func _physics_process(delta: float) -> void:
	_timer -= delta
	if _timer > 0.0 or _target == null:
		return
	_timer = THROTTLE
	var cp := _target.global_position
	var cx := int(floor((cp.x + 4000.0) / CHUNK))
	var cz := int(floor((cp.z + 4000.0) / CHUNK))

	for dz in range(-LOAD_R, LOAD_R + 1):
		for dx in range(-LOAD_R, LOAD_R + 1):
			var k := Vector2i(cx + dx, cz + dz)
			if k.x < 0 or k.y < 0 or k.x > 15 or k.y > 15: continue
			if not loaded.has(k):
				_load_chunk(k)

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
	_populate_city_and_loot(node, origin)
	add_child(node)
	loaded[k] = node

func _populate_city_and_loot(chunk_node: Node3D, origin: Vector2) -> void:
	for r_name in IslandRegions.REGIONS.keys():
		var cfg: Dictionary = IslandRegions.REGIONS[r_name]
		var c: Vector2 = cfg["pos"]
		if absf(c.x - origin.x) > HALF + cfg["radius"] or absf(c.y - origin.y) > HALF + cfg["radius"]:
			continue
		var count := int(cfg["radius"] * cfg["dens"] * 0.08)
		for i in range(count):
			var ang := float(i) * 2.399
			var r: float = sqrt(float(i + 1) / float(maxi(1, count))) * float(cfg["radius"]) * 0.75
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
			ErangelLootSpawner.spawn_random(chunk_node, p + Vector3(0, 0.5, 0), cfg["loot"])
