extends Control

var _camo_mats: Array[StandardMaterial3D] = []
var _camo_names := ["T01 林地迷彩", "T02 沙漠迷彩", "T03 雪地迷彩"]
var _camo_idx := 0

var _tp_char: CharacterLocomotion
var _fp_char: CharacterLocomotion
var _fp_cam: Camera3D
var _is_ads := false
var _look_down := false
var _tp_tris := 0
var _fp_tris := 0

@onready var _tp_vp: SubViewport = $HBox/LeftPanel/SubViewportContainer/TPViewport
@onready var _fp_vp: SubViewport = $HBox/RightPanel/SubViewportContainer/FPViewport
@onready var _info_label: Label = $InfoLabel

func _ready() -> void:
	for tex_path in [
		"res://Generated/Textures/T01_Camo_Woodland.png",
		"res://Generated/Textures/T02_Camo_Desert.png",
		"res://Generated/Textures/T03_Camo_Snow.png",
	]:
		var m := StandardMaterial3D.new()
		m.albedo_texture = load(tex_path)
		m.roughness = 0.78
		_camo_mats.append(m)

	# Build Third-Person Viewport Character
	_tp_char = _spawn_character(_tp_vp, false)
	var tp_cam := Camera3D.new()
	tp_cam.position = Vector3(0.9, 1.35, 2.6)
	_tp_vp.add_child(tp_cam)
	tp_cam.look_at(Vector3(0, 1.0, 0))

	# Build First-Person Viewport Character (with visible legs when looking down -35 deg)
	_fp_char = _spawn_character(_fp_vp, true)
	_fp_cam = Camera3D.new()
	_fp_cam.fov = 75.0
	_fp_char.camera_pivot.add_child(_fp_cam)

	_update_info()

func _spawn_character(vp: SubViewport, is_fps: bool) -> CharacterLocomotion:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-45, 35, 0)
	vp.add_child(light)

	var floor_mesh := MeshInstance3D.new()
	floor_mesh.mesh = MeshBuilder.new().add_plane(12, 12, 1).to_mesh("SM_S05_Floor", false)
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_texture = load("res://Generated/Textures/T04_Ground_Grass.png")
	floor_mat.uv1_scale = Vector3(4, 4, 1)
	floor_mesh.material_override = floor_mat
	vp.add_child(floor_mesh)

	var char_body := CharacterLocomotion.new()
	char_body.config = GameConfig.load_runtime_config()
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.height = 1.80
	cap.radius = 0.35
	col.shape = cap
	col.position.y = 0.90
	char_body.add_child(col)
	char_body.collider = col

	var cam_pivot := Node3D.new()
	cam_pivot.position = Vector3(0, 1.62, 0)
	char_body.add_child(cam_pivot)
	char_body.camera_pivot = cam_pivot

	var skel := CharacterSkeletonBuilder.build_humanoid_skeleton()
	char_body.add_child(skel)
	char_body.skeleton = skel

	var tp_tris := CharacterSkeletonBuilder.build_third_person_character(skel, _camo_mats[0])
	if not is_fps:
		_tp_tris = tp_tris
	else:
		# Hide third-person head & torso in FPS so camera never clips inside skull, keep legs visible!
		for child in skel.get_children():
			if child.name.contains("Head") or child.name.contains("Helmet") or child.name.contains("Torso") or child.name.contains("Backpack") or child.name.contains("Arm") or child.name.contains("Hand"):
				child.visible = false
		var fps_data := CharacterSkeletonBuilder.build_fps_arms(cam_pivot, _camo_mats[0])
		char_body.fps_weapon_mount = fps_data["weapon_mount"]
		_fp_tris = fps_data["tris"]

	vp.add_child(char_body)
	return char_body

func _update_info() -> void:
	_info_label.text = "S05 角色与第一人称分屏 | 三人称面数: %d/4000 | 手臂面数: %d/1000 | 迷彩: %s | 姿态: %s | 开镜: %s | 低头-35°: %s" % [
		_tp_tris, _fp_tris, _camo_names[_camo_idx],
		["站立", "蹲伏", "匍匐"][_tp_char.posture],
		"开" if _is_ads else "关",
		"是" if _look_down else "否"
	]

func _on_camo_pressed() -> void:
	_camo_idx = (_camo_idx + 1) % _camo_mats.size()
	var mat := _camo_mats[_camo_idx]
	for root in [_tp_char.skeleton, _fp_char.skeleton, _fp_char.fps_weapon_mount]:
		if root != null:
			_swap_camo_recursive(root, mat)
	_update_info()

func _swap_camo_recursive(node: Node, mat: Material) -> void:
	if node is MeshInstance3D and (node.name.contains("Torso") or node.name.contains("UA") or node.name.contains("LA") or node.name.contains("UL") or node.name.contains("LL") or node.name.contains("Sleeve")):
		node.material_override = mat
	for c in node.get_children():
		_swap_camo_recursive(c, mat)

func _on_posture_pressed() -> void:
	var next_p := (_tp_char.posture + 1) % 3
	_tp_char.set_posture(next_p)
	_fp_char.set_posture(next_p)
	_update_info()

func _on_ads_pressed() -> void:
	_is_ads = not _is_ads
	_tp_char.set_aiming(_is_ads)
	_fp_char.set_aiming(_is_ads)
	_update_info()

func _on_lookdown_pressed() -> void:
	_look_down = not _look_down
	_fp_char.camera_pivot.rotation_degrees.x = -35.0 if _look_down else 0.0
	_update_info()

func _on_screenshot_pressed() -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png("user://s05_check.png")
	print("[S05 Screenshot] Saved user://s05_check.png")
