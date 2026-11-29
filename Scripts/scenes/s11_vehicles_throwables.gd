extends Node3D

var _vehicles: Array[ProceduralVehicle] = []
@onready var _info_label: Label = $HUD/InfoLabel

func _ready() -> void:
	var floor_mi := MeshInstance3D.new()
	floor_mi.mesh = MeshBuilder.new().add_plane(80, 80, 4).to_mesh("SM_S11_Ground", false)
	var fmat := StandardMaterial3D.new()
	fmat.albedo_texture = load("res://Generated/Textures/T05_Ground_MudGravel.png")
	fmat.uv1_scale = Vector3(20, 20, 1)
	floor_mi.material_override = fmat
	var sb := StaticBody3D.new()
	sb.add_child(floor_mi)
	MeshBuilder.auto_collider(sb, floor_mi.mesh.get_aabb(), MeshBuilder.ColliderKind.BOX)
	add_child(sb)

	var types := ["sedan", "jeep", "buggy"]
	for i in range(types.size()):
		var v := ProceduralVehicle.new()
		v.position = Vector3((i - 1) * 4.2, 0.05, 0)
		v.rotation_degrees.y = -35.0
		v.build_vehicle(types[i])
		add_child(v)
		_vehicles.append(v)

	# Also display Tank FBX from uploaded pack
	var tank := ModelCatalog.instantiate_fbx(ModelCatalog.TANK_FBX[0], 5.5)
	if tank != null:
		tank.position = Vector3(0, 0.0, -6.5)
		tank.rotation_degrees.y = -25.0
		add_child(tank)

	_info_label.text = "S11 载具三型 (轿车/吉普/越野) + 坦克FBX + 投掷物FBX | 轮子贴地无悬浮"

func _on_frag_pressed() -> void:
	ThrowableSystem.spawn_throwable(self, ThrowableSystem.Kind.FRAG, Vector3(-2, 1.5, 5), Vector3(0.5, 5.5, -5.0))

func _on_smoke_pressed() -> void:
	ThrowableSystem.spawn_throwable(self, ThrowableSystem.Kind.SMOKE, Vector3(2, 1.5, 5), Vector3(-0.5, 5.0, -5.0))

func _on_burst_pressed() -> void:
	if _vehicles.size() > 0: _vehicles[0].burst_tire(0)

func _on_explode_pressed() -> void:
	if _vehicles.size() > 1: _vehicles[1].explode_to_wreck()

func _on_screenshot_pressed() -> void:
	get_viewport().get_texture().get_image().save_png("user://s11_check.png")
