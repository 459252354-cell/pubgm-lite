extends Node3D

@onready var _cam: Camera3D = $Camera3D
@onready var _info: Label = $HUD/InfoLabel

func _ready() -> void:
	# Realistic Pripyat Atmosphere (Sun 55 deg #FFF4E0 1.2, Ambient #8A9AAA 0.4, Exp2 Fog #B8C0C8 0.002)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#B8C0C8")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#8A9AAA")
	env.ambient_light_energy = 0.4
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = Color("#B8C0C8")
	env.fog_density = 0.002
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var ground := MeshInstance3D.new()
	ground.mesh = MeshBuilder.new().add_plane(260, 260, 4).to_mesh("SM_ErangelGround", false)
	ground.material_override = ErangelBuildingFactory.get_pbr_material("ground_concrete", Vector2(20, 20))
	add_child(ground)

	var cat := ErangelBuildingFactory.BUILDING_CATALOG
	for i in range(cat.size()):
		var col := i % 5
		var row := i / 5
		var b := ErangelBuildingFactory.build_building(cat[i])
		b.position = Vector3((col - 2.0) * 34.0, 0.0, (row - 2.0) * 34.0)
		add_child(b)

	_info.text = "海岛写实建筑全集 (25种房型 + 1024PBR四图 + 普里皮亚季灰绿末世光照)"

func _on_scroll_pressed(dz: float) -> void:
	_cam.position.z = clampf(_cam.position.z + dz, -80.0, 120.0)
