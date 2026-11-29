extends Node3D

var _chunk_loader: ChunkLoader
var _player: CharacterLocomotion
var _cam: Camera3D
var _zone: ZoneManager
@onready var _hud_label: Label = $HUD/InfoLabel

func _ready() -> void:
	# Realistic Erangel Atmosphere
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
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)

	# 22km Ocean Plane (Chapter 15.4)
	var ocean := MeshInstance3D.new()
	ocean.mesh = MeshBuilder.new().add_plane(22000.0, 22000.0, 1).to_mesh("SM_Ocean", false)
	ocean.position.y = TerrainDB.SEA_LEVEL
	var omat := StandardMaterial3D.new()
	omat.albedo_color = Color(0.11, 0.30, 0.42, 0.95)
	omat.roughness = 0.2
	ocean.material_override = omat
	add_child(ocean)

	# Player at Pochinki (-200, 300)
	_player = CharacterLocomotion.new()
	_player.position = Vector3(-200, TerrainDB.height_at(Vector3(-200, 0, 300)) + 2.0, 300)
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new(); cap.height = 1.8; cap.radius = 0.35; col.shape = cap; col.position.y = 0.9
	_player.add_child(col); _player.collider = col
	var pivot := Node3D.new(); pivot.position.y = 1.62; _player.add_child(pivot); _player.camera_pivot = pivot
	_cam = Camera3D.new(); _cam.far = 350.0; pivot.add_child(_cam)
	add_child(_player)

	_chunk_loader = ChunkLoader.new()
	add_child(_chunk_loader)
	_chunk_loader.set_target(_player)

	_zone = ZoneManager.new()
	add_child(_zone)

	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").play_bgm(2) # COMBAT BGM

func _process(_delta: float) -> void:
	var p := _player.global_position
	_hud_label.text = "8km 海岛全图 (Pochinki) | 坐标: (%.0f, %.1f, %.0f) | 常驻块: %d | FPS: %.0f" % [
		p.x, p.y, p.z, _chunk_loader.loaded.size(), Performance.get_monitor(Performance.TIME_FPS)
	]
