extends Node3D

var _mode_s04: bool = false
var _s02_root: Node3D
var _s04_root: Node3D
var _active_ctrl: WeaponController
var _m416_tris: int = 0

@onready var _info_label: Label = $HUD/InfoLabel

func _ready() -> void:
	_build_s02_exploded()
	_build_s04_comparison()
	_set_mode(false)

func _build_s02_exploded() -> void:
	_s02_root = Node3D.new()
	_s02_root.name = "S02_Exploded_View"
	add_child(_s02_root)

	var built := M416Builder.build_m416()
	_m416_tris = built["tris"]
	var weapon_root: Node3D = built["root"]
	_s02_root.add_child(weapon_root)

	_active_ctrl = WeaponController.new()
	weapon_root.add_child(_active_ctrl)
	_active_ctrl.bind_weapon(built, WeaponData.create_m416())

	# Separate 10 parts by 0.3m grid for S02 exploded view
	var parts: Array = built["parts"]
	for i in range(parts.size()):
		var p: MeshInstance3D = parts[i]
		p.position += Vector3((i - 4.5) * 0.30, (i % 2) * 0.25, 0.0)

	# Show Attach socket spheres
	var attach_node: Node3D = built["attach"]
	var sock_mat := StandardMaterial3D.new()
	sock_mat.albedo_color = Color(0.2, 0.9, 1.0)
	sock_mat.emission_enabled = true
	sock_mat.emission = Color(0.2, 0.9, 1.0)
	for marker in attach_node.get_children():
		var dot := MeshInstance3D.new()
		dot.mesh = MeshBuilder.new().add_sphere(0.014, 8, 6).to_mesh("SM_SocketDot", false)
		dot.material_override = sock_mat
		marker.add_child(dot)

func _build_s04_comparison() -> void:
	_s04_root = Node3D.new()
	_s04_root.name = "S04_Attachment_Comparison"
	add_child(_s04_root)

	var configs := [
		["01_裸枪", []],
		["02_消音", ["muzzle_suppressor"]],
		["03_垂直握把", ["grip_vertical"]],
		["04_4倍镜", ["scope_4x"]],
	]
	for i in range(configs.size()):
		var built := M416Builder.build_m416()
		var w_root: Node3D = built["root"]
		w_root.position = Vector3(0, (1.5 - i) * 0.42, 0)
		w_root.rotation_degrees.y = 90.0
		_s04_root.add_child(w_root)

		var ctrl := WeaponController.new()
		w_root.add_child(ctrl)
		ctrl.bind_weapon(built, WeaponData.create_m416())
		for att_id in configs[i][1]:
			ctrl.equip_attachment(AttachmentData.create_preset(att_id))

func _set_mode(s04: bool) -> void:
	_mode_s04 = s04
	_s02_root.visible = not s04
	_s04_root.visible = s04
	_update_label()

func _update_label() -> void:
	var mode_str := "S04 四配置实装对比 (裸枪/消音/握把/4倍镜)" if _mode_s04 else "S02 M416 10部件爆炸图 (分离0.3m + 8挂点)"
	_info_label.text = "%s | M416 基础面数: %d/2400 | 弹药: %d" % [mode_str, _m416_tris, _active_ctrl.current_ammo]

func _on_toggle_mode_pressed() -> void:
	_set_mode(not _mode_s04)

func _on_empty_reload_pressed() -> void:
	_set_mode(false)
	_active_ctrl.start_reload(true)

func _on_tac_reload_pressed() -> void:
	_set_mode(false)
	_active_ctrl.start_reload(false)

func _on_switch_pressed() -> void:
	_set_mode(false)
	_active_ctrl.start_switch_weapon()

func _on_screenshot_pressed() -> void:
	var img := get_viewport().get_texture().get_image()
	var fname := "user://s04_check.png" if _mode_s04 else "user://s02_check.png"
	img.save_png(fname)
	print("[Weapon Screenshot] Saved " + fname)
