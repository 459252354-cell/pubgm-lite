class_name TerrainChunk
extends MeshInstance3D

const MAP_SIZE := 8000.0
const CHUNK := 500.0
const GRID := 64 # 500/64 ~ 7.8m mobile-friendly quad size

var chunk_pos: Vector2i = Vector2i.ZERO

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
				st.set_uv(Vector2(verts[idx].x * 0.05, verts[idx].z * 0.05))
				st.add_vertex(verts[idx])

	st.generate_normals()
	mesh = st.commit()
	global_position = Vector3.ZERO

static func _make_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.42, 0.48, 0.32) # #6B7A52 wild grass-mud tone
	m.roughness = 0.95
	return m
