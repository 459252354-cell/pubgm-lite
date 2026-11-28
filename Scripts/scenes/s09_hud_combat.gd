extends Node3D

var _char: CharacterLocomotion
var _cam: Camera3D
var _weapon_ctrl: WeaponController
var _ballistics: BallisticsManager
var _pitch_deg: float = 0.0
var _yaw_deg: float = 0.0
var _recoil_pitch: float = 0.0
var _recoil_yaw: float = 0.0
var _move_vec: Vector2 = Vector2.ZERO
var _is_ads: bool = false

@onready var _touch: TouchInputController = $TouchInputController
@onready var _hud: TacticalHUD = $TacticalHUD

func _ready() -> void:
	_ballistics = BallisticsManager.new()
	add_child(_ballistics)
	_ballistics.hit_confirmed.connect(_on_hit_confirmed)

	_setup_arena()
	_setup_player()
	_touch.move_vector_changed.connect(_on_move_vec)
	_touch.look_delta.connect(_on_look_delta)

func _setup_arena() -> void:
	var floor_mi := MeshInstance3D.new()
	floor_mi.mesh = MeshBuilder.new().add_plane(120, 120, 4).to_mesh("SM_S09_Ground", false)
	var fmat := StandardMaterial3D.new()
	fmat.albedo_texture = load("res://Generated/Textures/T04_Ground_Grass.png")
	fmat.uv1_scale = Vector3(30, 30, 1)
	floor_mi.material_override = fmat
	var sb := StaticBody3D.new()
	sb.add_child(floor_mi)
	MeshBuilder.auto_collider(sb, floor_mi.mesh.get_aabb(), MeshBuilder.ColliderKind.BOX)
	add_child(sb)

	# Wood cover wall (penetrable 1 layer) & Targets at 10m, 30m, 60m
	var wall := StaticBody3D.new()
	wall.position = Vector3(-2.5, 1.0, -8.0)
	wall.set_meta("surface_type", "wood")
	var wmi := MeshInstance3D.new()
	wmi.mesh = MeshBuilder.new().add_box(2.5, 2.0, 0.12, 1).to_mesh("SM_WoodWall", false)
	var wmat := StandardMaterial3D.new()
	wmat.albedo_texture = load("res://Generated/Textures/T07_Wood_Plank.png")
	wmi.material_override = wmat
	wall.add_child(wmi)
	MeshBuilder.auto_collider(wall, wmi.mesh.get_aabb(), MeshBuilder.ColliderKind.BOX)
	add_child(wall)

	for dist in [10.0, 30.0, 60.0]:
		var t := HitTarget.new()
		t.position = Vector3((dist - 25.0) * 0.15, 0, -dist)
		add_child(t)

func _setup_player() -> void:
	_char = CharacterLocomotion.new()
	_char.config = GameConfig.load_runtime_config()
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.height = 1.80
	cap.radius = 0.35
	col.shape = cap
	col.position.y = 0.90
	_char.add_child(col)
	_char.collider = col

	var pivot := Node3D.new()
	pivot.position = Vector3(0, 1.62, 0)
	_char.add_child(pivot)
	_char.camera_pivot = pivot

	_cam = Camera3D.new()
	_cam.fov = 75.0
	pivot.add_child(_cam)

	var camo := StandardMaterial3D.new()
	camo.albedo_texture = load("res://Generated/Textures/T01_Camo_Woodland.png")
	var fps_arms := CharacterSkeletonBuilder.build_fps_arms(pivot, camo)
	_char.fps_weapon_mount = fps_arms["weapon_mount"]

	var built_m416 := M416Builder.build_m416()
	_char.fps_weapon_mount.add_child(built_m416["root"])
	_weapon_ctrl = WeaponController.new()
	built_m416["root"].add_child(_weapon_ctrl)
	_weapon_ctrl.bind_weapon(built_m416, WeaponData.create_m416())
	_weapon_ctrl.equip_attachment(AttachmentData.create_preset("scope_4x"))

	add_child(_char)
	_hud.set_ammo(_weapon_ctrl.current_ammo, _weapon_ctrl.computed_stats["mag_size"])

func _on_move_vec(vec: Vector2, _sprint: bool) -> void:
	_move_vec = vec

func _on_look_delta(delta: Vector2) -> void:
	_yaw_deg -= delta.x
	_pitch_deg = clampf(_pitch_deg - delta.y, -85.0, 85.0)

func _process(delta: float) -> void:
	# Recoil recovery
	_recoil_pitch = lerpf(_recoil_pitch, 0.0, minf(1.0, delta * 8.0))
	_recoil_yaw = lerpf(_recoil_yaw, 0.0, minf(1.0, delta * 8.0))
	_char.rotation_degrees.y = _yaw_deg + _recoil_yaw
	_char.camera_pivot.rotation_degrees.x = clampf(_pitch_deg + _recoil_pitch, -85.0, 85.0)
	_hud.player_yaw_deg = _yaw_deg

	if _move_vec.length() > 0.1:
		var fwd := -_char.transform.basis.z * -_move_vec.y + _char.transform.basis.x * _move_vec.x
		_char.velocity.x = fwd.x * 5.2
		_char.velocity.z = fwd.z * 5.2
		_char.move_and_slide()
		_hud.add_spread(6.0 * delta)
	var target_fov: float = _weapon_ctrl.computed_stats["ads_fov"] if _is_ads else 75.0
	_cam.fov = lerpf(_cam.fov, target_fov, minf(1.0, delta / 0.25))

func _on_fire_pressed() -> void:
	if _weapon_ctrl.current_ammo > 0 and not _weapon_ctrl.is_reloading and not _weapon_ctrl.is_switching:
		_weapon_ctrl.current_ammo -= 1
		_hud.set_ammo(_weapon_ctrl.current_ammo, _weapon_ctrl.computed_stats["mag_size"])
		_hud.add_spread(3.5)
		_hud.trigger_haptic(50)

		var origin := _cam.global_position
		var dir := -_cam.global_transform.basis.z
		_ballistics.spawn_bullet(
			origin, dir, _weapon_ctrl.base_data.muzzle_velocity,
			_weapon_ctrl.computed_stats["damage"],
			_weapon_ctrl.base_data.falloff_start,
			_weapon_ctrl.base_data.falloff_end
		)
		_recoil_pitch += _weapon_ctrl.computed_stats["vert_recoil"]
		_recoil_yaw += randf_range(-1.0, 1.0) * _weapon_ctrl.computed_stats["horiz_recoil"]

func _on_hit_confirmed(damage: float, is_head: bool, _pos: Vector3) -> void:
	print("[HitConfirmed] Dmg: %.1f | Headshot: %s" % [damage, str(is_head)])
	_hud.trigger_haptic(150 if is_head else 80)

func _on_ads_pressed() -> void:
	_is_ads = not _is_ads
	_touch.is_ads = _is_ads
	_char.set_aiming(_is_ads)
	_hud.set_ads(_is_ads)

func _on_reload_pressed() -> void:
	_weapon_ctrl.start_reload(_weapon_ctrl.current_ammo == 0)

func _on_test_hit_pressed() -> void:
	_hud.hp = maxf(15.0, _hud.hp - 35.0)
	_hud.trigger_hit_feedback(_char.global_position + Vector3(8, 0, -5), _char.global_position, -_char.global_transform.basis.z)

func _on_screenshot_pressed() -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png("user://s09_check.png")
	print("[S09 Screenshot] Saved user://s09_check.png")
