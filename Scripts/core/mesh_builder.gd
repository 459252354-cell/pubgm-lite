class_name MeshBuilder
extends RefCounted

enum ColliderKind {
	BOX,
	CAPSULE,
	COMPOUND,
}

var _verts: PackedVector3Array = PackedVector3Array()
var _normals: PackedVector3Array = PackedVector3Array()
var _uv0: PackedVector2Array = PackedVector2Array()
var _uv1: PackedVector2Array = PackedVector2Array()
var _colors: PackedColorArray = PackedColorArray()
var _indices: PackedInt32Array = PackedInt32Array()

func _add_vertex(pos: Vector3, normal: Vector3, uv: Vector2, uv1: Vector2 = Vector2.ZERO, col: Color = Color(0, 0, 0, 1)) -> int:
	var idx := _verts.size()
	_verts.append(pos)
	_normals.append(normal)
	_uv0.append(uv)
	_uv1.append(uv1 if uv1 != Vector2.ZERO else uv)
	_colors.append(col)
	return idx

func _add_tri(a: int, b: int, c: int) -> void:
	_indices.append(a)
	_indices.append(b)
	_indices.append(c)

func _add_quad(a: int, b: int, c: int, d: int) -> void:
	_add_tri(a, b, c)
	_add_tri(a, c, d)

func add_box(w: float, h: float, d: float, seg: int = 1) -> MeshBuilder:
	seg = maxi(1, seg)
	var half := Vector3(w * 0.5, h * 0.5, d * 0.5)
	_add_box_face(Vector3(0, 0, -half.z), Vector3(-w, 0, 0), Vector3(0, h, 0), Vector3(0, 0, -1), seg) # -Z front
	_add_box_face(Vector3(0, 0, half.z), Vector3(w, 0, 0), Vector3(0, h, 0), Vector3(0, 0, 1), seg)
	_add_box_face(Vector3(half.x, 0, 0), Vector3(0, 0, -d), Vector3(0, h, 0), Vector3(1, 0, 0), seg)
	_add_box_face(Vector3(-half.x, 0, 0), Vector3(0, 0, d), Vector3(0, h, 0), Vector3(-1, 0, 0), seg)
	_add_box_face(Vector3(0, half.y, 0), Vector3(w, 0, 0), Vector3(0, 0, -d), Vector3(0, 1, 0), seg)
	_add_box_face(Vector3(0, -half.y, 0), Vector3(w, 0, 0), Vector3(0, 0, d), Vector3(0, -1, 0), seg)
	return self

func _add_box_face(center: Vector3, u_axis: Vector3, v_axis: Vector3, normal: Vector3, seg: int) -> void:
	var start := _verts.size()
	for y in range(seg + 1):
		var fy := float(y) / seg
		for x in range(seg + 1):
			var fx := float(x) / seg
			var p := center + u_axis * (fx - 0.5) + v_axis * (fy - 0.5)
			_add_vertex(p, normal, Vector2(fx, fy))
	var stride := seg + 1
	for y in range(seg):
		for x in range(seg):
			var i0 := start + y * stride + x
			var i1 := i0 + 1
			var i2 := i0 + stride + 1
			var i3 := i0 + stride
			_add_quad(i0, i3, i2, i1)

func add_cylinder(r: float, h: float, seg: int = 16, cap_top: bool = true, cap_bottom: bool = true) -> MeshBuilder:
	seg = maxi(3, seg)
	var half_h := h * 0.5
	var side_start := _verts.size()

	for i in range(seg + 1):
		var u := float(i) / seg
		var ang := u * TAU
		var dir := Vector3(cos(ang), 0.0, sin(ang))
		_add_vertex(dir * r + Vector3.UP * half_h, dir, Vector2(u, 1.0))
		_add_vertex(dir * r - Vector3.UP * half_h, dir, Vector2(u, 0.0))

	for i in range(seg):
		var t0 := side_start + i * 2
		_add_quad(t0, t0 + 2, t0 + 3, t0 + 1)

	if cap_top:
		var center := _add_vertex(Vector3.UP * half_h, Vector3.UP, Vector2(0.5, 0.5))
		var ring_start := _verts.size()
		for i in range(seg + 1):
			var ang := float(i) / seg * TAU
			var dir := Vector3(cos(ang), 0.0, sin(ang))
			_add_vertex(dir * r + Vector3.UP * half_h, Vector3.UP, Vector2(dir.x * 0.5 + 0.5, dir.z * 0.5 + 0.5))
		for i in range(seg):
			_add_tri(center, ring_start + i + 1, ring_start + i)

	if cap_bottom:
		var center := _add_vertex(Vector3.DOWN * half_h, Vector3.DOWN, Vector2(0.5, 0.5))
		var ring_start := _verts.size()
		for i in range(seg + 1):
			var ang := float(i) / seg * TAU
			var dir := Vector3(cos(ang), 0.0, sin(ang))
			_add_vertex(dir * r + Vector3.DOWN * half_h, Vector3.DOWN, Vector2(dir.x * 0.5 + 0.5, dir.z * 0.5 + 0.5))
		for i in range(seg):
			_add_tri(center, ring_start + i, ring_start + i + 1)
	return self

func add_tube(r_outer: float, r_inner: float, h: float, seg: int = 16) -> MeshBuilder:
	seg = maxi(3, seg)
	var half_h := h * 0.5
	var start := _verts.size()

	for i in range(seg + 1):
		var u := float(i) / seg
		var ang := u * TAU
		var dir := Vector3(cos(ang), 0.0, sin(ang))
		_add_vertex(dir * r_outer + Vector3.UP * half_h, dir, Vector2(u, 1.0))
		_add_vertex(dir * r_outer - Vector3.UP * half_h, dir, Vector2(u, 0.0))
		_add_vertex(dir * r_inner + Vector3.UP * half_h, -dir, Vector2(u, 1.0))
		_add_vertex(dir * r_inner - Vector3.UP * half_h, -dir, Vector2(u, 0.0))

	for i in range(seg):
		var a := start + i * 4
		var b := start + (i + 1) * 4
		_add_quad(a, b, b + 1, a + 1)
		_add_quad(a + 2, a + 3, b + 3, b + 2)
		_add_quad(a + 2, b + 2, b, a)
		_add_quad(a + 1, b + 1, b + 3, a + 3)
	return self

func add_sphere(r: float, seg_u: int = 16, seg_v: int = 12) -> MeshBuilder:
	seg_u = maxi(4, seg_u)
	seg_v = maxi(3, seg_v)
	var start := _verts.size()

	for v in range(seg_v + 1):
		var fv := float(v) / seg_v
		var phi := fv * PI
		for u in range(seg_u + 1):
			var fu := float(u) / seg_u
			var theta := fu * TAU
			var n := Vector3(sin(phi) * cos(theta), cos(phi), sin(phi) * sin(theta))
			_add_vertex(n * r, n, Vector2(fu, 1.0 - fv))

	var stride := seg_u + 1
	for v in range(seg_v):
		for u in range(seg_u):
			var i0 := start + v * stride + u
			_add_quad(i0, i0 + 1, i0 + stride + 1, i0 + stride)
	return self

func add_torus(r_tube: float, r_ring: float, seg_u: int = 20, seg_v: int = 12) -> MeshBuilder:
	seg_u = maxi(4, seg_u)
	seg_v = maxi(4, seg_v)
	var start := _verts.size()

	for u in range(seg_u + 1):
		var fu := float(u) / seg_u
		var theta := fu * TAU
		var radial := Vector3(cos(theta), 0.0, sin(theta))
		var ring_center := radial * r_ring
		for v in range(seg_v + 1):
			var fv := float(v) / seg_v
			var phi := fv * TAU
			var normal := (radial * cos(phi) + Vector3.UP * sin(phi)).normalized()
			_add_vertex(ring_center + normal * r_tube, normal, Vector2(fu, fv))

	var stride := seg_v + 1
	for u in range(seg_u):
		for v in range(seg_v):
			var i0 := start + u * stride + v
			_add_quad(i0, i0 + stride, i0 + stride + 1, i0 + 1)
	return self

func add_cone(r: float, h: float, seg: int = 16) -> MeshBuilder:
	seg = maxi(3, seg)
	var half_h := h * 0.5
	var apex := Vector3.UP * half_h
	var base_center := _add_vertex(Vector3.DOWN * half_h, Vector3.DOWN, Vector2(0.5, 0.5))
	var ring_start := _verts.size()

	for i in range(seg + 1):
		var fu := float(i) / seg
		var ang := fu * TAU
		var dir := Vector3(cos(ang), 0.0, sin(ang))
		var side_normal := (dir + Vector3.UP * (r / maxf(0.001, h))).normalized()
		_add_vertex(dir * r + Vector3.DOWN * half_h, side_normal, Vector2(fu, 0.0))

	for i in range(seg):
		var apex_idx := _add_vertex(apex, Vector3.UP, Vector2((i + 0.5) / seg, 1.0))
		_add_tri(apex_idx, ring_start + i + 1, ring_start + i)
		_add_tri(base_center, ring_start + i, ring_start + i + 1)
	return self

func add_plane(w: float, d: float, seg: int = 1) -> MeshBuilder:
	seg = maxi(1, seg)
	_add_box_face(Vector3.ZERO, Vector3(w, 0, 0), Vector3(0, 0, -d), Vector3(0, 1, 0), seg)
	return self

func add_billboard(w: float, h: float) -> MeshBuilder:
	var i0 := _add_vertex(Vector3(-w * 0.5, -h * 0.5, 0.0), Vector3.BACK, Vector2(0, 0))
	var i1 := _add_vertex(Vector3(w * 0.5, -h * 0.5, 0.0), Vector3.BACK, Vector2(1, 0))
	var i2 := _add_vertex(Vector3(w * 0.5, h * 0.5, 0.0), Vector3.BACK, Vector2(1, 1))
	var i3 := _add_vertex(Vector3(-w * 0.5, h * 0.5, 0.0), Vector3.BACK, Vector2(0, 1))
	_add_quad(i0, i1, i2, i3)
	return self

func add_decal(w: float, h: float) -> MeshBuilder:
	return add_plane(w, h, 1)

func add_loft(profile: PackedVector2Array, path: PackedVector3Array) -> MeshBuilder:
	if profile.size() < 2 or path.size() < 2:
		return self
	var start := _verts.size()
	var p_len := profile.size()

	for s in range(path.size()):
		var fwd := (path[s + 1] - path[s]).normalized() if s < path.size() - 1 else (path[s] - path[s - 1]).normalized()
		if fwd.length_squared() < 1e-6:
			fwd = Vector3.FORWARD
		var right := Vector3.UP.cross(fwd).normalized()
		if right.length_squared() < 1e-6:
			right = Vector3.RIGHT
		var up := fwd.cross(right).normalized()
		var v_coord := float(s) / (path.size() - 1)
		for p in range(p_len):
			var world_pos := path[s] + right * profile[p].x + up * profile[p].y
			var n := (right * profile[p].x + up * profile[p].y).normalized()
			_add_vertex(world_pos, n, Vector2(float(p) / (p_len - 1), v_coord))

	for s in range(path.size() - 1):
		for p in range(p_len - 1):
			var i0 := start + s * p_len + p
			_add_quad(i0, i0 + p_len, i0 + p_len + 1, i0 + 1)
	return self

func add_extrude(profile: PackedVector2Array, depth: float, bevel: float = 0.0) -> MeshBuilder:
	if profile.size() < 3:
		return self
	var path: PackedVector3Array = (
		PackedVector3Array([Vector3.ZERO, Vector3(0, 0, -bevel), Vector3(0, 0, -(depth - bevel)), Vector3(0, 0, -depth)])
		if bevel > 0.0 else
		PackedVector3Array([Vector3.ZERO, Vector3(0, 0, -depth)])
	)
	return add_loft(profile, path)

func mirror_x() -> MeshBuilder: return _mirror(Vector3(-1, 1, 1))
func mirror_y() -> MeshBuilder: return _mirror(Vector3(1, -1, 1))
func mirror_z() -> MeshBuilder: return _mirror(Vector3(1, 1, -1))

func _mirror(scale: Vector3) -> MeshBuilder:
	for i in range(_verts.size()):
		_verts[i] = _verts[i] * scale
		_normals[i] = (_normals[i] * scale).normalized()
	for i in range(0, _indices.size(), 3):
		var tmp := _indices[i + 1]
		_indices[i + 1] = _indices[i + 2]
		_indices[i + 2] = tmp
	return self

func bevel(ratio: float) -> MeshBuilder:
	var shrink := clampf(1.0 - ratio * 0.1, 0.7, 1.0)
	for i in range(_verts.size()):
		_verts[i] *= shrink
	return self

func subdivide(level: int = 1) -> MeshBuilder:
	level = clampi(level, 1, 2)
	for _l in range(level):
		var new_idx := PackedInt32Array()
		for i in range(0, _indices.size(), 3):
			var a := _indices[i]
			var b := _indices[i + 1]
			var c := _indices[i + 2]
			var ab := _add_midpoint(a, b)
			var bc := _add_midpoint(b, c)
			var ca := _add_midpoint(c, a)
			new_idx.append_array([a, ab, ca, ab, b, bc, ca, bc, c, ab, bc, ca])
		_indices = new_idx
	return self

func _add_midpoint(a: int, b: int) -> int:
	return _add_vertex(
		(_verts[a] + _verts[b]) * 0.5,
		(_normals[a] + _normals[b]).normalized(),
		(_uv0[a] + _uv0[b]) * 0.5,
		(_uv1[a] + _uv1[b]) * 0.5,
		(_colors[a] + _colors[b]) * 0.5
	)

func weld_vertices(dist: float = 0.001) -> MeshBuilder:
	var dist_sq := dist * dist
	var remap := PackedInt32Array()
	remap.resize(_verts.size())
	for i in range(_verts.size()):
		remap[i] = i
		for j in range(i):
			if _verts[i].distance_squared_to(_verts[j]) <= dist_sq:
				remap[i] = remap[j]
				break
	for i in range(_indices.size()):
		_indices[i] = remap[_indices[i]]
	return self

func set_uv_box_project(scale: float = 1.0) -> MeshBuilder:
	for i in range(_verts.size()):
		var n := _normals[i]
		var p := _verts[i] * scale
		var ax := absf(n.x); var ay := absf(n.y); var az := absf(n.z)
		if ay >= ax and ay >= az: _uv0[i] = Vector2(p.x, p.z)
		elif ax >= ay and ax >= az: _uv0[i] = Vector2(p.z, p.y)
		else: _uv0[i] = Vector2(p.x, p.y)
	return self

func set_uv_sphere_project() -> MeshBuilder:
	for i in range(_verts.size()):
		var d := _verts[i].normalized()
		_uv0[i] = Vector2(0.5 + atan2(d.z, d.x) / TAU, 0.5 - asin(clampf(d.y, -1.0, 1.0)) / PI)
	return self

func set_uv_cyl_project() -> MeshBuilder:
	for i in range(_verts.size()):
		var p := _verts[i]
		_uv0[i] = Vector2(0.5 + atan2(p.z, p.x) / TAU, p.y)
	return self

func set_normals_flat() -> MeshBuilder:
	for i in range(0, _indices.size(), 3):
		var a := _indices[i]; var b := _indices[i + 1]; var c := _indices[i + 2]
		var n := (_verts[b] - _verts[a]).cross(_verts[c] - _verts[a]).normalized()
		_normals[a] = n; _normals[b] = n; _normals[c] = n
	return self

func set_normals_smooth(_angle: float = 60.0) -> MeshBuilder:
	var st := _build_surface_tool()
	st.generate_normals()
	var arr := st.commit()
	if arr.get_surface_count() > 0:
		var arrays := arr.surface_get_arrays(0)
		_normals = arrays[Mesh.ARRAY_NORMAL]
	return self

func combine(other: MeshBuilder, offset: Vector3 = Vector3.ZERO) -> MeshBuilder:
	if other == null:
		return self
	var base_idx := _verts.size()
	for i in range(other._verts.size()):
		_add_vertex(other._verts[i] + offset, other._normals[i], other._uv0[i], other._uv1[i], other._colors[i])
	for idx in other._indices:
		_indices.append(base_idx + idx)
	return self

func add_cut(cut_aabb: AABB) -> MeshBuilder:
	var kept := PackedInt32Array()
	for i in range(0, _indices.size(), 3):
		var centroid := (_verts[_indices[i]] + _verts[_indices[i + 1]] + _verts[_indices[i + 2]]) / 3.0
		if not cut_aabb.has_point(centroid):
			kept.append(_indices[i])
			kept.append(_indices[i + 1])
			kept.append(_indices[i + 2])
	_indices = kept
	return self

func twist(axis: Vector3, deg_per_unit: float) -> MeshBuilder:
	var ax := axis.normalized()
	for i in range(_verts.size()):
		var proj := _verts[i].dot(ax)
		var q := Quaternion(ax, deg_to_rad(proj * deg_per_unit))
		_verts[i] = q * _verts[i]
		_normals[i] = (q * _normals[i]).normalized()
	return self

func noise_displace(amplitude: float, frequency: float = 1.5) -> MeshBuilder:
	var noise := FastNoiseLite.new()
	noise.frequency = frequency
	for i in range(_verts.size()):
		var p := _verts[i]
		_verts[i] += _normals[i] * (noise.get_noise_3dv(p) * amplitude)
	return self

func collapse_to_billboard(w: float, h: float) -> MeshBuilder:
	_verts.clear(); _normals.clear(); _uv0.clear(); _uv1.clear(); _colors.clear(); _indices.clear()
	return add_billboard(w, h)

func recalc_bounds() -> AABB:
	if _verts.is_empty():
		return AABB()
	var aabb := AABB(_verts[0], Vector3.ZERO)
	for i in range(1, _verts.size()):
		aabb = aabb.expand(_verts[i])
	return aabb

static func auto_collider(parent: Node3D, aabb: AABB, kind: int = ColliderKind.BOX, padding: float = 0.0) -> CollisionShape3D:
	var col := CollisionShape3D.new()
	var size := aabb.size + Vector3.ONE * (padding * 2.0)
	if kind == ColliderKind.CAPSULE:
		var cap := CapsuleShape3D.new()
		cap.height = maxf(size.y, size.x)
		cap.radius = maxf(size.x, size.z) * 0.5
		col.shape = cap
	else:
		var box := BoxShape3D.new()
		box.size = size
		col.shape = box
	col.position = aabb.get_center()
	parent.add_child(col)
	return col

func _build_surface_tool() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(_verts.size()):
		st.set_normal(_normals[i])
		st.set_uv(_uv0[i])
		st.set_uv2(_uv1[i])
		st.set_color(_colors[i])
		st.add_vertex(_verts[i])
	for idx in _indices:
		st.add_index(idx)
	return st

func to_mesh(mesh_name: String, validate: bool = true, max_tri_budget: int = 6000) -> ArrayMesh:
	var st := _build_surface_tool()
	var mesh := st.commit()
	mesh.resource_name = mesh_name

	if validate:
		var has_nan := false
		for v in _verts:
			if is_nan(v.x) or is_nan(v.y) or is_nan(v.z):
				has_nan = true
				break
		var degen_count := 0
		for i in range(0, _indices.size(), 3):
			var a := _verts[_indices[i]]; var b := _verts[_indices[i + 1]]; var c := _verts[_indices[i + 2]]
			if (b - a).cross(c - a).length_squared() < 1e-10:
				degen_count += 1
		var tris := mesh.get_faces().size() / 3
		print("[MeshBuilder] %s | Tris: %d | Verts: %d | Surfaces: %d | AABB: %s | NaN: %s | Degenerate: %d" % [
			mesh_name, tris, _verts.size(), mesh.get_surface_count(), str(mesh.get_aabb().size), str(has_nan), degen_count
		])
		if has_nan:
			push_error("[MeshBuilder] ERROR: %s contains NaN vertices!" % mesh_name)
		if tris > max_tri_budget:
			push_error("[MeshBuilder] ERROR: %s exceeds tri budget (%d > %d)!" % [mesh_name, tris, max_tri_budget])

	return mesh
