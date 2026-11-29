class_name TerrainChunk
extends MeshInstance3D

const MAP_SIZE := 8000.0
const CHUNK := 500.0
const GRID := 48

var chunk_pos: Vector2i = Vector2i.ZERO
static var _ground_mat: StandardMaterial3D

func build(cp: Vector2i) -> void:
	chunk_pos = cp
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(_make_material())

	var ox := cp.x * CHUNK - MAP_SIZE * 0.5
	var oz := cp.y * CHUNK - MAP_SIZE * 0.5
	var step := CHUNK / float(GRID)
	var verts: Array[Vector3] = []
	for z in range(GRID + 1):
		for x in range(GRID + 1):
			var wx := ox + x * step
			var wz := oz + z * step
			verts.append(Vector3(wx, TerrainDB.height_at(Vector3(wx, 0, wz)), wz))

	for z in range(GRID):
		for x in range(GRID):
			var a := z * (GRID + 1) + x
			var b := a + 1
			var c := a + GRID + 1
			var e := c + 1
			for idx in [a, b, c, c, b, e]:
				st.set_uv(Vector2(verts[idx].x * 0.08, verts[idx].z * 0.08))
				st.add_vertex(verts[idx])

	st.generate_normals()
	mesh = st.commit()
	global_position = Vector3.ZERO

	# Add terrain collision so player/vehicles stand solidly on ground
	var sb := StaticBody3D.new()
	var col := CollisionShape3D.new()
	col.shape = mesh.create_trimesh_shape()
	sb.add_child(col)
	add_child(sb)

static func _make_material() -> StandardMaterial3D:
	if _ground_mat != null:
		return _ground_mat
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://Generated/Textures/T04_Ground_Grass.png")
	m.normal_enabled = true
	m.normal_texture = load("res://Generated/Textures/T04_Ground_Grass_N.png")
	m.albedo_color = Color(0.78, 0.82, 0.72) # desaturated Pripyat grass-mud
	m.roughness = 0.92
	_ground_mat = m
	return m
