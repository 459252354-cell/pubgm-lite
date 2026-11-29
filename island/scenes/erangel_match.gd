extends Node3D

enum MatchPhase { SPAWN_WAIT, PLANE, FREEFALL, PARACHUTE, COMBAT, MATCH_OVER }

var phase: int = MatchPhase.SPAWN_WAIT
var phase_timer: float = 8.0
var match_time: float = 0.0
var kills: int = 0
var total_damage: float = 0.0
var alive_bots: int = 8
var gas_cans: int = 1

var _player: CharacterLocomotion
var _cam: Camera3D
var _weapon_ctrl: WeaponController
var _ballistics: BallisticsManager
var _chunk_loader: ChunkLoader
var _zone: ZoneManager
var _plane: Node3D
var _chute: Node3D
var _vehicle: ProceduralVehicle
var _in_vehicle: bool = false

var _yaw_deg: float = 0.0
var _pitch_deg: float = 0.0
var _recoil_pitch: float = 0.0
var _move_vec: Vector2 = Vector2.ZERO
var _is_sprinting: bool = false
var _is_ads: bool = false
var _medkits: int = 2
var _hp: float = 100.0
var _bots: Array[AIBotAgent] = []
var _bot_cursor: int = 0

@onready var _touch: TouchInputController = $TouchInputController
@onready var _hud: TacticalHUD = $TacticalHUD
@onready var _banner_label: Label = $TacticalHUD/BannerLabel
@onready var _jump_plane_btn: Button = $TacticalHUD/JumpPlaneBtn
@onready var _alive_label: Label = $TacticalHUD/AliveLabel
@onready var _result_panel: Panel = $TacticalHUD/ResultPanel
@onready var _result_label: Label = $TacticalHUD/ResultPanel/VBox/ResultLabel
@onready var _vehicle_btn: Button = $TacticalHUD/ActionButtons/VehicleBtn
@onready var _med_btn: Button = $TacticalHUD/ActionButtons/MedBtn

func _ready() -> void:
	_setup_environment()
	_setup_world()
	_setup_player()
	_touch.move_vector_changed.connect(_on_move_vec)
	_touch.look_delta.connect(_on_look_delta)

	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").play_bgm(2) # COMBAT

	var quick_drop: bool = get_tree().has_meta("quick_drop") and bool(get_tree().get_meta("quick_drop"))
	if quick_drop:
		_enter_parachute_over_pochinki()
	else:
		_enter_spawn_wait()

func _setup_environment() -> void:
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

func _setup_world() -> void:
	# 22km Ocean
	var ocean := MeshInstance3D.new()
	ocean.mesh = MeshBuilder.new().add_plane(22000.0, 22000.0, 1).to_mesh("SM_Ocean", false)
	ocean.position.y = TerrainDB.SEA_LEVEL
	var omat := StandardMaterial3D.new()
	omat.albedo_color = Color(0.11, 0.30, 0.42, 0.95)
	omat.roughness = 0.2
	ocean.material_override = omat
	add_child(ocean)

	_ballistics = BallisticsManager.new()
	add_child(_ballistics)
	_ballistics.hit_confirmed.connect(_on_hit_confirmed)

	_chunk_loader = ChunkLoader.new()
	add_child(_chunk_loader)

	_zone = ZoneManager.new()
	_zone.current_radius = 1200.0
	_zone.target_radius = 450.0
	_zone.zone_center = Vector3(-200, 0, 300)
	add_child(_zone)

func _setup_player() -> void:
	_player = CharacterLocomotion.new()
	_player.config = GameConfig.load_runtime_config()
	_player.add_to_group("player")
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new(); cap.height = 1.8; cap.radius = 0.35
	col.shape = cap; col.position.y = 0.9
	_player.add_child(col); _player.collider = col

	var pivot := Node3D.new(); pivot.position.y = 1.62
	_player.add_child(pivot); _player.camera_pivot = pivot

	_cam = Camera3D.new(); _cam.far = 420.0; _cam.fov = 75.0
	pivot.add_child(_cam)

	var camo := StandardMaterial3D.new()
	camo.albedo_texture = load("res://Generated/Textures/T01_Camo_Woodland.png")
	var fps_arms := CharacterSkeletonBuilder.build_fps_arms(pivot, camo)
	_player.fps_weapon_mount = fps_arms["weapon_mount"]

	var built_m416 := M416Builder.build_m416()
	_player.fps_weapon_mount.add_child(built_m416["root"])
	_weapon_ctrl = WeaponController.new()
	built_m416["root"].add_child(_weapon_ctrl)
	_weapon_ctrl.bind_weapon(built_m416, WeaponData.create_m416())
	_weapon_ctrl.equip_attachment(AttachmentData.create_preset("scope_4x"))

	# Parachute visual attached above player
	_chute = ModelCatalog.instantiate_fbx("res://Models/Parachute/Parachute.obj", 4.5)
	if _chute == null:
		_chute = Node3D.new()
		var cm := MeshInstance3D.new()
		cm.mesh = MeshBuilder.new().add_sphere(2.8, 12, 6).to_mesh("SM_Chute", false)
		cm.scale = Vector3(1, 0.55, 1)
		_chute.add_child(cm)
	_chute.position = Vector3(0, 3.0, 0)
	_chute.visible = false
	_player.add_child(_chute)

	add_child(_player)
	_chunk_loader.set_target(_player)
	_hud.set_ammo(_weapon_ctrl.current_ammo, int(_weapon_ctrl.computed_stats["mag_size"]))

func _enter_spawn_wait() -> void:
	phase = MatchPhase.SPAWN_WAIT
	phase_timer = 8.0
	var p := Vector3(-200.0, TerrainDB.height_at(Vector3(-200, 0, 300)) + 1.5, 300.0)
	_player.global_position = p
	_jump_plane_btn.visible = true
	_jump_plane_btn.text = "跳过等待直接登机"

func _enter_plane() -> void:
	phase = MatchPhase.PLANE
	_plane = ModelCatalog.instantiate_fbx("res://Models/C130/scene.gltf", 22.0)
	if _plane == null:
		_plane = C130Plane.new()
	_plane.position = Vector3(-200.0, 320.0, 900.0)
	add_child(_plane)
	_player.set_physics_process(false)
	_jump_plane_btn.visible = true
	_jump_plane_btn.text = "跳伞 (JUMP!)"
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").play_2d(AudioPaths.AMB_PLANE_C130, -8.0)

func _enter_parachute_over_pochinki() -> void:
	phase = MatchPhase.PARACHUTE
	_jump_plane_btn.visible = false
	var start_y := TerrainDB.height_at(Vector3(-200, 0, 300)) + 135.0
	_player.global_position = Vector3(-200.0, start_y, 300.0)
	_player.set_physics_process(false)
	_chute.visible = true
	_banner_label.text = "开伞滑翔中 — 即将着陆 Pochinki"

func _enter_combat() -> void:
	phase = MatchPhase.COMBAT
	_chute.visible = false
	_jump_plane_btn.visible = false
	_player.set_physics_process(true)
	_banner_label.text = "已着陆 Pochinki — 搜集物资并淘汰全部敌人"
	_spawn_nearby_vehicle_and_bots()
	get_tree().create_timer(4.0).timeout.connect(func():
		if is_instance_valid(_banner_label): _banner_label.text = ""
	)

func _spawn_nearby_vehicle_and_bots() -> void:
	var p := _player.global_position
	var v_pos := Vector3(p.x + 12.0, TerrainDB.height_at(Vector3(p.x + 12.0, 0, p.z + 6.0)) + 0.5, p.z + 6.0)
	_vehicle = ProceduralVehicle.new()
	_vehicle.position = v_pos
	_vehicle.build_vehicle("jeep")
	add_child(_vehicle)

	for i in range(alive_bots):
		var ang := float(i) / float(alive_bots) * TAU
		var dist := randf_range(35.0, 95.0)
		var bx := p.x + cos(ang) * dist
		var bz := p.z + sin(ang) * dist
		var by := TerrainDB.height_at(Vector3(bx, 0, bz))
		var bot := AIBotAgent.new()
		bot.name = "Bot_%d" % i
		bot.position = Vector3(bx, by + 0.2, bz)
		bot.target_player = _player
		add_child(bot)
		_bots.append(bot)

func _on_move_vec(vec: Vector2, sprint: bool) -> void:
	_move_vec = vec
	_is_sprinting = sprint

func _on_look_delta(delta: Vector2) -> void:
	_yaw_deg -= delta.x
	_pitch_deg = clampf(_pitch_deg - delta.y, -85.0, 85.0)

func _process(delta: float) -> void:
	if phase == MatchPhase.MATCH_OVER:
		return
	match_time += delta
	_alive_label.text = "存活敌人: %d | 击杀: %d | 燃料: %.0f%% | 医疗包: %d" % [
		alive_bots, kills, _vehicle.fuel if _vehicle != null else 100.0, _medkits
	]

	if phase == MatchPhase.SPAWN_WAIT:
		phase_timer -= delta
		_banner_label.text = "出生岛等待登机: %.0f 秒" % ceilf(phase_timer)
		if phase_timer <= 0.0:
			_enter_plane()
	elif phase == MatchPhase.PLANE:
		_plane.position.z -= 62.0 * delta
		_player.global_position = _plane.position + Vector3(0, -3.0, 0)
		_banner_label.text = "C-130 航线飞行中 (点击跳伞)"
		if _plane.position.z < -200.0:
			_on_jump_plane_pressed()
	elif phase == MatchPhase.FREEFALL or phase == MatchPhase.PARACHUTE:
		var fall_spd := 42.0 if phase == MatchPhase.FREEFALL else 14.0
		var ground_y := TerrainDB.height_at(_player.global_position)
		_player.global_position.y -= fall_spd * delta
		_player.global_position.x += _move_vec.x * 16.0 * delta
		_player.global_position.z += _move_vec.y * 16.0 * delta
		if phase == MatchPhase.FREEFALL and (_player.global_position.y - ground_y) <= 150.0:
			phase = MatchPhase.PARACHUTE
			_chute.visible = true
		if _player.global_position.y <= ground_y + 0.5:
			_player.global_position.y = ground_y + 0.2
			_enter_combat()

	# Camera & Recoil
	_recoil_pitch = lerpf(_recoil_pitch, 0.0, minf(1.0, delta * 8.0))
	_player.rotation_degrees.y = _yaw_deg
	_player.camera_pivot.rotation_degrees.x = clampf(_pitch_deg + _recoil_pitch, -85.0, 85.0)
	_hud.player_yaw_deg = _yaw_deg
	_hud.hp = _hp

	if phase == MatchPhase.COMBAT:
		if _in_vehicle and _vehicle != null:
			_vehicle.steering = lerpf(_vehicle.steering, -_move_vec.x * 0.35, minf(1.0, delta * 5.0))
			_vehicle.engine_force = -_move_vec.y * _vehicle.data.engine_power
			_player.global_position = _vehicle.global_position + Vector3(0, 1.5, 0)
		elif _move_vec.length() > 0.1:
			var spd := 6.8 if _is_sprinting else 5.2
			var fwd := -_player.transform.basis.z * -_move_vec.y + _player.transform.basis.x * _move_vec.x
			_player.velocity.x = fwd.x * spd
			_player.velocity.z = fwd.z * spd
			_player.move_and_slide()
			_hud.add_spread(6.0 * delta)
		var target_fov: float = float(_weapon_ctrl.computed_stats["ads_fov"]) if _is_ads else 75.0
		_cam.fov = lerpf(_cam.fov, target_fov, minf(1.0, delta / 0.25))

		# Frame-sliced AI update
		if not _bots.is_empty():
			var n := mini(4, _bots.size())
			for _i in range(n):
				var b := _bots[_bot_cursor]
				if is_instance_valid(b) and b.state != AIBotAgent.AIState.DEAD:
					b.tick_ai_sliced(delta)
				_bot_cursor = (_bot_cursor + 1) % _bots.size()

		# Zone damage outside safe radius
		if Vector2(_player.global_position.x - _zone.zone_center.x, _player.global_position.z - _zone.zone_center.z).length() > _zone.current_radius:
			_hp = maxf(0.0, _hp - 1.5 * delta)
			if _hp <= 0.0:
				_finish_match(false)

func _on_jump_plane_pressed() -> void:
	if phase == MatchPhase.SPAWN_WAIT:
		_enter_plane()
	elif phase == MatchPhase.PLANE:
		phase = MatchPhase.FREEFALL
		_jump_plane_btn.visible = false
		_banner_label.text = "自由落体中 (150米自动开伞)"

func _on_fire_pressed() -> void:
	if phase != MatchPhase.COMBAT or _in_vehicle: return
	if _weapon_ctrl.current_ammo > 0 and not _weapon_ctrl.is_reloading:
		_weapon_ctrl.current_ammo -= 1
		_hud.set_ammo(_weapon_ctrl.current_ammo, int(_weapon_ctrl.computed_stats["mag_size"]))
		_hud.add_spread(3.5)
		_hud.trigger_haptic(50)
		if has_node("/root/AudioManager"):
			get_node("/root/AudioManager").play_gunshot_3d(AudioPaths.GUN_M416, _player.global_position, _player.global_position)
		_ballistics.spawn_bullet(_cam.global_position, -_cam.global_transform.basis.z, _weapon_ctrl.base_data.muzzle_velocity, float(_weapon_ctrl.computed_stats["damage"]), 100.0, 300.0)
		_recoil_pitch += float(_weapon_ctrl.computed_stats["vert_recoil"])

		# Direct raycast check against AI bots
		var space := get_world_3d().direct_space_state
		var q := PhysicsRayQueryParameters3D.create(_cam.global_position, _cam.global_position - _cam.global_transform.basis.z * 180.0)
		var hit := space.intersect_ray(q)
		if not hit.is_empty() and hit["collider"] is AIBotAgent:
			var bot := hit["collider"] as AIBotAgent
			bot.hp -= 41.0
			total_damage += 41.0
			_hud.trigger_haptic(90)
			if bot.hp <= 0.0 and bot.state != AIBotAgent.AIState.DEAD:
				bot.state = AIBotAgent.AIState.DEAD
				bot.visible = false
				kills += 1
				alive_bots = maxi(0, alive_bots - 1)
				if has_node("/root/AudioManager"):
					get_node("/root/AudioManager").play_2d(AudioPaths.KILL_CONFIRM)
				if alive_bots == 0:
					_finish_match(true)

func _on_hit_confirmed(dmg: float, _head: bool, _pos: Vector3) -> void:
	total_damage += dmg

func _on_ads_pressed() -> void:
	_is_ads = not _is_ads
	_touch.is_ads = _is_ads
	_player.set_aiming(_is_ads)
	_hud.set_ads(_is_ads)

func _on_reload_pressed() -> void:
	_weapon_ctrl.start_reload(_weapon_ctrl.current_ammo == 0)
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").play_2d(AudioPaths.RELOAD_BOLT)

func _on_vehicle_pressed() -> void:
	if _vehicle == null: return
	if _in_vehicle:
		_in_vehicle = false
		_player.global_position = _vehicle.global_position + Vector3(-2.5, 1.0, 0)
		_vehicle_btn.text = "上车/加油"
	elif _player.global_position.distance_to(_vehicle.global_position) < 6.0:
		if _vehicle.fuel < 30.0 and gas_cans > 0:
			gas_cans -= 1
			_vehicle.refuel_with_gascan()
		_in_vehicle = true
		_vehicle_btn.text = "下车"

func _on_med_pressed() -> void:
	if _medkits > 0 and _hp < 100.0:
		_medkits -= 1
		_hp = minf(100.0, _hp + 60.0)
		if has_node("/root/AudioManager"):
			get_node("/root/AudioManager").play_2d(AudioPaths.MED_USE)

func _finish_match(won: bool) -> void:
	phase = MatchPhase.MATCH_OVER
	_result_panel.visible = true
	var title := "大吉大利，今晚吃鸡！" if won else "遗憾淘汰，再接再厉"
	_result_label.text = "%s\n击杀: %d | 伤害: %.0f | 存活时间: %.0f秒" % [title, kills, total_damage, match_time]

func _on_back_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game_entry.tscn")
