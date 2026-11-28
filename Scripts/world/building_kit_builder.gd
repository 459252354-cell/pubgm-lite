class_name BuildingKitBuilder
extends RefCounted

static func build_warehouse() -> Dictionary:
	var root := Node3D.new()
	root.name = "PF_Building_Warehouse"
	var spawn_points: Array[Vector3] = []

	var concrete_mat := StandardMaterial3D.new()
	concrete_mat.albedo_texture = load("res://Generated/Textures/T06_Ground_Concrete.png")
	concrete_mat.uv1_scale = Vector3(4, 4, 1)

	var metal_mat := StandardMaterial3D.new()
	metal_mat.albedo_texture = load("res://Generated/Textures/T08_Metal_CorrugatedRust.png")
	metal_mat.uv1_scale = Vector3(6, 2, 1)

	# Warehouse footprint 16m x 22m, height 6m
	_add_box_body(root, "Floor", Vector3(0, 0.1, 0), Vector3(16, 0.2, 22), concrete_mat)
	# Side walls
	_add_box_body(root, "Wall_L", Vector3(-7.9, 3.0, 0), Vector3(0.2, 6.0, 22), metal_mat)
	_add_box_body(root, "Wall_R", Vector3(7.9, 3.0, 0), Vector3(0.2, 6.0, 22), metal_mat)
	# Front & Back walls with 4m wide doorway openings
	_add_box_body(root, "Wall_Front_L", Vector3(-5.0, 3.0, 10.9), Vector3(6.0, 6.0, 0.2), metal_mat)
	_add_box_body(root, "Wall_Front_R", Vector3(5.0, 3.0, 10.9), Vector3(6.0, 6.0, 0.2), metal_mat)
	_add_box_body(root, "Wall_Back_L", Vector3(-5.0, 3.0, -10.9), Vector3(6.0, 6.0, 0.2), metal_mat)
	_add_box_body(root, "Wall_Back_R", Vector3(5.0, 3.0, -10.9), Vector3(6.0, 6.0, 0.2), metal_mat)
	# Roof
	_add_box_body(root, "Roof", Vector3(0, 6.1, 0), Vector3(16.4, 0.2, 22.4), metal_mat)
	# 2F Catwalk (height 3.0m) + Stairs (0.18m step)
	_add_box_body(root, "Catwalk_2F", Vector3(-5.5, 3.0, 0), Vector3(4.5, 0.2, 18.0), concrete_mat)
	_add_stairs(root, Vector3(-5.5, 0.2, 7.0), 3.0, 1.4, concrete_mat)

	# 1F 10 spawn points + 2F 5 spawn points (Chapter 15.3)
	for i in range(10):
		var side := -4.0 if i < 5 else 4.0
		spawn_points.append(Vector3(side, 0.35, -8.0 + (i % 5) * 4.0))
	for i in range(5):
		spawn_points.append(Vector3(-5.5, 3.25, -7.0 + i * 3.5))

	return {"root": root, "spawns": spawn_points}

static func build_apartment_3f() -> Dictionary:
	var root := Node3D.new()
	root.name = "PF_Building_Apartment3F"
	var spawn_points: Array[Vector3] = []

	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_texture = load("res://Generated/Textures/T09_Wall_Tile.png")
	wall_mat.uv1_scale = Vector3(4, 2, 1)

	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_texture = load("res://Generated/Textures/T07_Wood_Plank.png")
	floor_mat.uv1_scale = Vector3(5, 5, 1)

	# 3 floors, each floor height 3.0m, footprint 14m x 12m
	for f in range(3):
		var y_base := f * 3.0
		_add_box_body(root, "Floor_%d" % f, Vector3(0, y_base + 0.1, 0), Vector3(14, 0.2, 12), floor_mat)
		_add_box_body(root, "Wall_L_%d" % f, Vector3(-6.9, y_base + 1.5, 0), Vector3(0.2, 3.0, 12), wall_mat)
		_add_box_body(root, "Wall_R_%d" % f, Vector3(6.9, y_base + 1.5, 0), Vector3(0.2, 3.0, 12), wall_mat)
		# Front wall with 0.90m x 2.10m door alignment (Chapter 2.1)
		_add_box_body(root, "Wall_F_L_%d" % f, Vector3(-3.725, y_base + 1.5, 5.9), Vector3(6.55, 3.0, 0.2), wall_mat)
		_add_box_body(root, "Wall_F_R_%d" % f, Vector3(3.725, y_base + 1.5, 5.9), Vector3(6.55, 3.0, 0.2), wall_mat)
		_add_box_body(root, "Door_Header_%d" % f, Vector3(0, y_base + 2.55, 5.9), Vector3(0.90, 0.90, 0.2), wall_mat)
		if f < 2:
			_add_stairs(root, Vector3(5.2, y_base + 0.2, 3.5), 3.0, 1.2, floor_mat)

		# 13 spawn points per floor (Chapter 15.3)
		for i in range(13):
			var gx := ((i % 4) - 1.5) * 3.2
			var gz := ((i / 4) - 1.5) * 2.8
			spawn_points.append(Vector3(gx, y_base + 0.35, gz))

	_add_box_body(root, "Roof", Vector3(0, 9.1, 0), Vector3(14.4, 0.2, 12.4), wall_mat)
	return {"root": root, "spawns": spawn_points}

static func _add_stairs(parent: Node3D, origin: Vector3, total_h: float, width: float, mat: Material) -> void:
	var step_h := 0.18 # Chapter 2.1
	var steps := int(ceil(total_h / step_h))
	var step_d := 0.28
	for s in range(steps):
		var pos := origin + Vector3(0, s * step_h + step_h * 0.5, -s * step_d)
		_add_box_body(parent, "Step_%d" % s, pos, Vector3(width, step_h, step_d), mat)

static func _add_box_body(parent: Node3D, b_name: String, pos: Vector3, size: Vector3, mat: Material) -> void:
	var sb := StaticBody3D.new()
	sb.name = b_name
	sb.position = pos
	var mi := MeshInstance3D.new()
	mi.mesh = MeshBuilder.new().add_box(size.x, size.y, size.z, 1).to_mesh("SM_Bldg_" + b_name, false, 3000)
	mi.material_override = mat
	sb.add_child(mi)
	MeshBuilder.auto_collider(sb, mi.mesh.get_aabb(), MeshBuilder.ColliderKind.BOX)
	parent.add_child(sb)
