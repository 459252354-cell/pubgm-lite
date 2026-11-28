extends Node3D

var _cam: Camera3D
var _total_weapons: int = 0
var _scroll_z: float = 0.0

@onready var _rack_root: Node3D = $RackRoot
@onready var _info_label: Label = $HUD/InfoLabel

func _ready() -> void:
	_cam = $Camera3D
	var all_weapons := WeaponCatalog.get_all_weapons()
	_total_weapons = all_weapons.size()

	var categories := ["AR", "DMR", "SR", "SMG", "SG", "LMG", "Pistol", "Special", "Melee"]
	var row_idx := 0
	for cat in categories:
		var col_idx := 0
		for w in all_weapons:
			if w["cat"] != cat:
				continue
			var node := ProceduralWeaponFactory.build_from_spec(w)
			node.position = Vector3((col_idx - 4.0) * 1.15, 0.6, -row_idx * 1.35)
			node.rotation_degrees.y = 90.0
			_rack_root.add_child(node)
			col_idx += 1
		if col_idx > 0:
			row_idx += 1

	_info_label.text = "S03 全枪合影 | 已参数化生成全部 %d 把枪械与近战（按 AR/DMR/SR/SMG/SG/LMG/Pistol/Special/Melee 分排摆台）" % _total_weapons

func _on_prev_row_pressed() -> void:
	_scroll_z = maxf(-11.0, _scroll_z - 2.0)
	_cam.position.z = 3.5 + _scroll_z

func _on_next_row_pressed() -> void:
	_scroll_z = minf(2.0, _scroll_z + 2.0)
	_cam.position.z = 3.5 + _scroll_z

func _on_screenshot_pressed() -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png("user://s03_check.png")
	print("[S03 Screenshot] Saved user://s03_check.png")
