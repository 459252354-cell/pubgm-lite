extends Node3D

var _plane: C130Plane
var _para: ParachuteController
var _cam: Camera3D

@onready var _info_label: Label = $HUD/InfoLabel

func _ready() -> void:
	# Ground + Sky
	var floor_mi := MeshInstance3D.new()
	floor_mi.mesh = MeshBuilder.new().add_plane(800, 800, 4).to_mesh("SM_S06_Ground", false)
	var fmat := StandardMaterial3D.new()
	fmat.albedo_texture = load("res://Generated/Textures/T04_Ground_Grass.png")
	fmat.uv1_scale = Vector3(80, 80, 1)
	floor_mi.material_override = fmat
	add_child(floor_mi)

	_plane = C130Plane.new()
	_plane.position = Vector3(0, 800, 120)
	add_child(_plane)

	_para = ParachuteController.new()
	_para.position = Vector3(0, 800, 120)
	add_child(_para)

	_cam = Camera3D.new()
	_cam.far = 1500.0
	_cam.position = Vector3(0, 2.5, 9.0)
	_para.add_child(_cam)
	_para.camera = _cam

	_para.set_phase(ParachuteController.Phase.FREEFALL)

func _process(_delta: float) -> void:
	var p_names := ["舱内", "自由落体", "俯冲(-80°)", "滑翔(20m/s)", "开伞(8绳)", "落地翻滚", "已着陆"]
	_info_label.text = "S06 跳伞三态 | 阶段: %s | 高度: %.1fm | 垂直速度: %.1f m/s | FOV: %.0f°" % [
		p_names[_para.phase], _para.position.y, absf(_para.velocity.y), _cam.fov
	]

func _on_freefall_pressed() -> void:
	_para.position.y = maxf(250.0, _para.position.y)
	_para.set_phase(ParachuteController.Phase.FREEFALL)

func _on_dive_pressed() -> void:
	_para.position.y = maxf(220.0, _para.position.y)
	_para.set_phase(ParachuteController.Phase.DIVE)

func _on_open_pressed() -> void:
	_para.position.y = minf(145.0, maxf(40.0, _para.position.y))
	_para.set_phase(ParachuteController.Phase.CHUTE_OPEN)

func _on_screenshot_pressed() -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png("user://s06_check.png")
	print("[S06 Screenshot] Saved user://s06_check.png")
