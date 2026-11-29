extends Node3D

@onready var _scaler: QualityAutoScaler = $QualityAutoScaler
@onready var _showcase_root: Node3D = $S01_MeshBuilder_Showcase

func _ready() -> void:
	_build_s01_showcase()
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").play_bgm(0)

func _build_s01_showcase() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.42, 0.56, 0.39)
	mat.roughness = 0.65
	_spawn_prim("01_Box", MeshBuilder.new().add_box(1.2, 1.2, 1.2, 2).to_mesh("SM_Prim_Box"), mat, Vector3(-6, 1, 0))
	_spawn_prim("02_Cylinder", MeshBuilder.new().add_cylinder(0.6, 1.4, 16, true, true).to_mesh("SM_Prim_Cyl"), mat, Vector3(-4, 1, 0))
	_spawn_prim("03_Tube", MeshBuilder.new().add_tube(0.6, 0.4, 1.4, 16).to_mesh("SM_Prim_Tube"), mat, Vector3(-2, 1, 0))
	_spawn_prim("04_Sphere", MeshBuilder.new().add_sphere(0.7, 16, 12).to_mesh("SM_Prim_Sphere"), mat, Vector3(0, 1, 0))
	_spawn_prim("05_Torus", MeshBuilder.new().add_torus(0.22, 0.55, 20, 12).to_mesh("SM_Prim_Torus"), mat, Vector3(2, 1, 0))
	_spawn_prim("06_Cone", MeshBuilder.new().add_cone(0.65, 1.4, 16).to_mesh("SM_Prim_Cone"), mat, Vector3(4, 1, 0))
	_spawn_prim("07_Plane", MeshBuilder.new().add_plane(1.4, 1.4, 2).to_mesh("SM_Prim_Plane"), mat, Vector3(6, 1, 0))

func _spawn_prim(prim_name: String, mesh: ArrayMesh, mat: Material, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = prim_name; body.position = pos
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = mat; body.add_child(mi)
	MeshBuilder.auto_collider(body, mesh.get_aabb(), MeshBuilder.ColliderKind.BOX)
	_showcase_root.add_child(body)

func _play_ui_click() -> void:
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").play_2d(AudioPaths.UI_CLICK)

func _on_redetect_pressed() -> void: _play_ui_click(); _scaler.redetect_quality()
func _on_screenshot_pressed() -> void: _play_ui_click(); get_viewport().get_texture().get_image().save_png("user://s01_check.png")
func _on_goto_s05_pressed() -> void: _play_ui_click(); get_tree().change_scene_to_file("res://scenes/s05_character_fps.tscn")
func _on_goto_s08_pressed() -> void: _play_ui_click(); get_tree().change_scene_to_file("res://scenes/s08_textures_decals.tscn")
func _on_goto_s02_pressed() -> void: _play_ui_click(); get_tree().change_scene_to_file("res://scenes/s02_s04_m416_showcase.tscn")
func _on_goto_s09_pressed() -> void: _play_ui_click(); get_tree().change_scene_to_file("res://scenes/s09_hud_combat.tscn")
func _on_goto_s03_pressed() -> void: _play_ui_click(); get_tree().change_scene_to_file("res://scenes/s03_weapon_gallery.tscn")
func _on_goto_s07_pressed() -> void: _play_ui_click(); get_tree().change_scene_to_file("res://scenes/s07_loot_showcase.tscn")
func _on_goto_s06_pressed() -> void: _play_ui_click(); get_tree().change_scene_to_file("res://scenes/s06_parachute_showcase.tscn")
func _on_goto_s12_pressed() -> void: _play_ui_click(); get_tree().change_scene_to_file("res://scenes/s12_buildings_loot_map.tscn")
func _on_goto_s11_pressed() -> void: _play_ui_click(); get_tree().change_scene_to_file("res://scenes/s11_vehicles_throwables.tscn")
func _on_goto_s14_pressed() -> void: _play_ui_click(); get_tree().change_scene_to_file("res://scenes/s14_s15_zone_airdrop.tscn")
func _on_goto_s16_pressed() -> void: _play_ui_click(); get_tree().change_scene_to_file("res://scenes/s16_ai_combat.tscn")
func _on_goto_s13_pressed() -> void: _play_ui_click(); get_tree().change_scene_to_file("res://scenes/s13_perf_profiler.tscn")
func _on_goto_s17_pressed() -> void: _play_ui_click(); get_tree().change_scene_to_file("res://scenes/s17_erangel_buildings_showcase.tscn")
func _on_goto_island_pressed() -> void: _play_ui_click(); get_tree().change_scene_to_file("res://island/scenes/Island.tscn")
