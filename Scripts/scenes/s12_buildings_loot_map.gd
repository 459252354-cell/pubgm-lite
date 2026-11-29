extends Node3D

@onready var _world_root: Node3D = $WorldRoot
@onready var _info_label: Label = $HUD/InfoLabel

func _ready() -> void:
	_build_terrain_and_foliage()
	var wh := BuildingKitBuilder.build_warehouse()
	var wh_root: Node3D = wh["root"]
	wh_root.position = Vector3(-16, 0, 0)
	_world_root.add_child(wh_root)
	_visualize_spawns(wh_root, wh["spawns"], Color(0.2, 0.9, 1.0))

	var apt := BuildingKitBuilder.build_apartment_3f()
	var apt_root: Node3D = apt["root"]
	apt_root.position = Vector3(14, 0, 0)
	_world_root.add_child(apt_root)
	_visualize_spawns(apt_root, apt["spawns"], Color(1.0, 0.75, 0.2))

	# Place uploaded Red & Green Container FBX props
	var c_red := ModelCatalog.instantiate_fbx(ModelCatalog.PROP_FBX["container_red"], 6.0)
	if c_red != null:
		c_red.position = Vector3(-3.0, 0.0, 12.0)
		_world_root.add_child(c_red)
	var c_green := ModelCatalog.instantiate_fbx(ModelCatalog.PROP_FBX["container_green"], 6.0)
	if c_green != null:
		c_green.position = Vector3(4.0, 0.0, 12.0)
		_world_root.add_child(c_green)

	var total_spawns: int = wh["spawns"].size() + apt["spawns"].size()
	var sample_w := SpawnPointData.compute_final_weight(10.0, SpawnPointData.ZoneTier.CORE, 3.0, 12.0, true)
	_info_label.text = "S12 建筑拼装与点位可视化 | 大仓(15点) + 三层公寓(39点) + 红绿集装箱FBX | 核心区权重=%.1f" % sample_w

func _build_terrain_and_foliage() -> void:
	var floor_mi := MeshInstance3D.new()
	floor_mi.mesh = MeshBuilder.new().add_plane(120, 120, 4).to_mesh("SM_S12_Terrain", false)
	var fmat := StandardMaterial3D.new()
	fmat.albedo_texture = load("res://Generated/Textures/T04_Ground_Grass.png")
	fmat.uv1_scale = Vector3(30, 30, 1)
	floor_mi.material_override = fmat
	_world_root.add_child(floor_mi)

	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = MeshBuilder.new().add_billboard(0.8, 0.7).to_mesh("SM_GrassTuft", false)
	mm.instance_count = 200
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in range(200):
		var p := Vector3(rng.randf_range(-50, 50), 0.35, rng.randf_range(-50, 50))
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)), p))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.28, 0.48, 0.22)
	gmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mmi.material_override = gmat
	_world_root.add_child(mmi)

func _visualize_spawns(parent: Node3D, points: Array[Vector3], col: Color) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	var sphere := MeshBuilder.new().add_sphere(0.22, 8, 6).to_mesh("SM_SpawnDot", false)
	for p in points:
		var mi := MeshInstance3D.new()
		mi.mesh = sphere
		mi.material_override = mat
		mi.position = p
		parent.add_child(mi)

func _on_screenshot_pressed() -> void:
	get_viewport().get_texture().get_image().save_png("user://s12_check.png")
