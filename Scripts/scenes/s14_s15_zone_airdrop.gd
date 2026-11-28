extends Node3D

var _zone: ZoneManager
@onready var _info_label: Label = $HUD/InfoLabel

func _ready() -> void:
	var floor_mi := MeshInstance3D.new()
	floor_mi.mesh = MeshBuilder.new().add_plane(400, 400, 4).to_mesh("SM_S14_Ground", false)
	var fmat := StandardMaterial3D.new()
	fmat.albedo_texture = load("res://Generated/Textures/T04_Ground_Grass.png")
	fmat.uv1_scale = Vector3(80, 80, 1)
	floor_mi.material_override = fmat
	add_child(floor_mi)

	_zone = ZoneManager.new()
	_zone.current_radius = 45.0
	_zone.target_radius = 18.0
	add_child(_zone)
	_zone.zone_updated.connect(func(st: int, rad: float, t: float, dps: float):
		_info_label.text = "S14/S15 毒圈与空投 | 第%d圈 | 半径: %.1fm | 缩圈倒计时: %.1fs | 圈外DPS: %.1f" % [st, rad, t, dps]
	)

func _on_shrink_pressed() -> void:
	_zone.start_shrink_now()

func _on_flare_pressed() -> void:
	AirdropSystem.call_airdrop(self, Vector3(randf_range(-10, 10), 0, randf_range(-10, 10)))

func _on_screenshot_pressed() -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png("user://s14_s15_check.png")
	print("[S14/S15 Screenshot] Saved user://s14_s15_check.png")
