extends Node3D

enum MatchPhase { SPAWN_WAIT, PLANE, FREEFALL, PARACHUTE, COMBAT, MATCH_OVER }

var phase: int = MatchPhase.SPAWN_WAIT
var phase_timer: float = 6.0
var match_time: float = 0.0
var kills: int = 0
var total_damage: float = 0.0
var alive_bots: int = 8
var gas_cans: int = 1
var current_weapon_id: String = "m416"

var _player: CharacterLocomotion
var _cam: Camera3D
var _weapon_node: Node3D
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
var _ammo: int = 30
var _mag_size: int = 30
var _medkits: int = 2
var _hp: float = 100.0
var _bots: Array[AIBotAgent] = []
var _bot_cursor: int = 0
var _nearby_loot: Area3D = null

@onready var _touch: TouchInputController = $TouchInputController
@onready var _hud: TacticalHUD = $TacticalHUD
@onready var _banner_label: Label = $TacticalHUD/BannerLabel
@onready var _jump_plane_btn: Button = $TacticalHUD/JumpPlaneBtn
@onready var _pickup_btn: Button = $TacticalHUD/PickupBtn
@onready var _alive_label: Label = $TacticalHUD/AliveLabel
@onready var _result_panel: Panel = $TacticalHUD/ResultPanel
@onready var _result_label: Label = $TacticalHUD/ResultPanel/VBox/ResultLabel
@onready var _vehicle_btn: Button = $TacticalHUD/ActionButtons/VehicleBtn

func _ready() -> void:
	_setup_environment()
	_setup_world()
	_setup_player()
	_touch.move_vector_changed.connect(_on_move_vec)
	_touch.look_delta.connect(_on_look_delta)

	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").play_bgm(2)

	var quick_drop: bool = get_tree().has_meta("quick_drop") and bool(get_tree().get_meta("quick_drop"))
	if quick_drop:
		_enter_parachute_over_pochinki()
	else:
		_enter_spawn_wait()

func _setup_environment() -> void:
	# Real ProceduralSkyMaterial so sky is atmospheric blue-grey, NEVER blown-out white!
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.28, 0.36, 0.44)
	sky_mat.sky_horizon_color = Color(0.62, 0.66, 0.68)
	sky_mat.ground_bottom_color = Color(0.22, 0.24, 0.20)
	sky_mat.ground_horizon_color = Color(0.50, 0.52, 0.48)
	var sky := Sky.new()
	sky.sky_material = sky_mat

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#8A9AAA")
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = Color("#9EA8B0")
	env.fog_density = 0.0012
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)

func _setup_world() -> void:
	var ocean := MeshInstance3D.new()
	ocean.mesh = MeshBuilder.new().add_plane(22000.0, 22000.0, 1).to_mesh("SM_Ocean", false)
	ocean.position.y = TerrainDB.SEA_LEVEL
	var omat := StandardMaterial3D.new()
	omat.albedo_color = Color(0.11, 0.28, 0.38, 0.95)
	omat.roughness = 0.2
	ocean.material_override = omat
	add_child(ocean)

	_ballistics = BallisticsManager.new()
	add_child(_ballistics)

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

	_cam = Camera3D.new(); _cam.far = 450.0; _cam.fov = 75.0
	pivot.add_child(_cam)

	# Real FBX Weapon mounted cleanly in FPS view (No boxy placeholders!)
	var mount := Node3D.new()
	mount.name = "FPS_WeaponMount"
	mount.position = Vector3(0.24, -0.22, -0.45)
	pivot.add_child(mount)
	_player.fps_weapon_mount = mount
	_equip_fbx_weapon("m416")

	# Real Parachute.obj model
	_chute = ModelCatalog.instantiate_fbx("res://Models/Parachute/Parachute.obj", 4.5)
	if _chute == null:
		_chute = Node3D.new()
	_chute.position = Vector3(0, 3.0, 0)
	_chute.visible = false
	_player.add_child(_chute)

	add_child(_player)
	_chunk_loader.set_target(_player)
	_hud.set_ammo(_ammo, _mag_size)

func _equip_fbx_weapon(wid: String) -> void:
	current_weapon_id = wid
	if _weapon_node != null and is_instance_valid(_weapon_node):
		_weapon_node.queue_free()
	var fbx_path: String = ModelCatalog.WEAPON_FBX.get(wid, "res://Models/FBX/Weapons/AssaultRifle2_1.fbx")
	_weapon_node = ModelCatalog.instantiate_fbx(fbx_path, 0.78)
	if _weapon_node != null:
		_weapon_node.rotation_degrees.y = 90.0 # align FBX barrel forward (-Z)
		_player.fps_weapon_mount.add_child(_weapon_node)

func _enter_spawn_wait() -> void:
	phase = MatchPhase.SPAWN_WAIT
	phase_timer = 6.0
	var spawn_pos := Vector3(-200.0, TerrainDB.height_at(Vector3(-200, 0, 300)) + 1.5, 300.0)
	_player.global_position = spawn_pos
	_chunk_loader.force_load_around(spawn_pos)
	_jump_plane_btn.visible = true
	_jump_plane_btn.text = "立即登机起飞"

func _enter_plane() -> void:
	phase = MatchPhase.PLANE
	_plane = ModelCatalog.instantiate_fbx("res://Models/C130/scene.gltf", 22.0)
	if _plane == null:
		_plane = C130Plane.new()
	_plane.position = Vector3(-200.0, 260.0, 750.0)
	add_child(_plane)
	_chunk_loader.force_load_around(Vector3(-200, 0, 300))
	_player.set_physics_process(false)
	_jump_plane_btn.visible = true
	_jump_plane_btn.text = "跳伞 (JUMP!)"

func _enter_parachute_over_pochinki() -> void:
	phase = MatchPhase.PARACHUTE
	_jump_plane_btn.visible = false
	var start_pos := Vector3(-200.0, TerrainDB.height_at(Vector3(-200, 0, 300)) + 120.0, 300.0)
	_player.global_position = start_pos
	_chunk_loader.force_load_around(start_pos)
	_player.set_physics_process(false)
	_chute.visible = true
	_banner_label.text = "开伞滑翔中 — 即将着陆 Pochinki"

func _enter_combat() -> void:
	phase = MatchPhase.COMBAT
	_chute.visible = false
	_jump_plane_btn.visible = false
	_chunk_loader.force_load_around(_player.global_position)
	_player.set_physics_process(true)
	_banner_label.text = "已着陆 Pochinki — 搜物资 / 开吉普 / 淘汰敌人"
	_spawn_nearby_vehicle_loot_and_bots()
	get_tree().create_timer(4.0).timeout.connect(func():
		if is_instance_valid(_banner_label): _banner_label.text = ""
	)

func _spawn_nearby_vehicle_loot_and_bots() -> void:
	var p := _player.global_position
	# Spawn nearby Jeep + ground weapons/GasCan/FirstAid right in sight!
	var v_pos := Vector3(p.x + 10.0, TerrainDB.height_at(Vector3(p.x + 10.0, 0, p.z - 8.0)) + 0.6, p.z - 8.0)
	_vehicle = ProceduralVehicle.new()
	_vehicle.position = v_pos
	_vehicle.build_vehicle("jeep")
	add_child(_vehicle)

	var starter_loot := ["akm", "kar98k", "p90", "gas_can", "first_aid", "med_kit"]
	for i in range(starter_loot.size()):
		var lx := p.x + (i - 2.5) * 2.2
		var lz := p.z - 4.5
		var ly := TerrainDB.height_at(Vector3(lx, 0, lz))
		ErangelLootSpawner.spawn_specific(self, Vector3(lx, ly, lz), starter_loot[i])

	for i in range(alive_bots):
		var ang := float(i) / float(alive_bots) * TAU
		var dist := randf_range(30.0, 80.0)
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
	_alive_label.text = "存活: %d | 击杀: %d | 油量: %.0f%% | 油桶: %d | 药: %d" % [
		alive_bots, kills, _vehicle.fuel if _vehicle != null else 100.0, gas_cans, _medkits
	]

	if phase == MatchPhase.SPAWN_WAIT:
		phase_timer -= delta
		_banner_label.text = "出生岛等待登机: %.0f 秒" % ceilf(phase_timer)
		if phase_timer <= 0.0:
			_enter_plane()
	elif phase == MatchPhase.PLANE:
		_plane.position.z -= 62.0 * delta
		_player.global_position = _plane.position + Vector3(0, -3.5, 0)
		_banner_label.text = "C-130 航线飞行中 — 点击下方跳伞"
		if _plane.position.z < 50.0:
			_on_jump_plane_pressed()
	elif phase == MatchPhase.FREEFALL or phase == MatchPhase.PARACHUTE:
		var fall_spd := 42.0 if phase == MatchPhase.FREEFALL else 16.0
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

	_recoil_pitch = lerpf(_recoil_pitch, 0.0, minf(1.0, delta * 8.0))
	_player.rotation_degrees.y = _yaw_deg
	_player.camera_pivot.rotation_degrees.x = clampf(_pitch_deg + _recoil_pitch, -85.0, 85.0)
	_hud.player_yaw_deg = _yaw_deg
	_hud.hp = _hp

	if phase == MatchPhase.COMBAT:
		_check_nearby_loot()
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
		var target_fov := 40.0 if _is_ads else 75.0
		_cam.fov = lerpf(_cam.fov, target_fov, minf(1.0, delta / 0.25))

		if not _bots.is_empty():
			var n := mini(4, _bots.size())
			for _i in range(n):
				var b := _bots[_bot_cursor]
				if is_instance_valid(b) and b.state != AIBotAgent.AIState.DEAD:
					b.tick_ai_sliced(delta)
				_bot_cursor = (_bot_cursor + 1) % _bots.size()

func _check_nearby_loot() -> void:
	_nearby_loot = null
	var best_d := 3.2
	for node in get_tree().get_nodes_in_group("ground_loot"):
		if node is Area3D and is_instance_valid(node):
			var d := _player.global_position.distance_to(node.global_position)
			if d < best_d:
				best_d = d
				_nearby_loot = node
	if _nearby_loot != null:
		_pickup_btn.visible = true
		_pickup_btn.text = "拾取: " + str(_nearby_loot.get_meta("loot_name"))
	else:
		_pickup_btn.visible = false

func _on_pickup_pressed() -> void:
	if _nearby_loot == null or not is_instance_valid(_nearby_loot): return
	var lid: String = str(_nearby_loot.get_meta("loot_id"))
	var lcat: String = str(_nearby_loot.get_meta("loot_cat"))
	if lcat == "weapon":
		_equip_fbx_weapon(lid)
	elif lcat == "med":
		_medkits += 1
	elif lcat == "fuel":
		gas_cans += 1
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").play_2d(AudioPaths.ITEM_PICKUP)
	_nearby_loot.queue_free()
	_nearby_loot = null

func _on_jump_plane_pressed() -> void:
	if phase == MatchPhase.SPAWN_WAIT:
		_enter_plane()
	elif phase == MatchPhase.PLANE:
		phase = MatchPhase.FREEFALL
		_jump_plane_btn.visible = false
		_banner_label.text = "自由落体中 (150米自动开伞)"

func _on_fire_pressed() -> void:
	if phase != MatchPhase.COMBAT or _in_vehicle: return
	if _ammo > 0:
		_ammo -= 1
		_hud.set_ammo(_ammo, _mag_size)
		_hud.add_spread(3.5)
		_hud.trigger_haptic(50)
		if has_node("/root/AudioManager"):
			get_node("/root/AudioManager").play_gunshot_3d(AudioPaths.GUN_M416, _player.global_position, _player.global_position)
		_ballistics.spawn_bullet(_cam.global_position, -_cam.global_transform.basis.z, 880.0, 41.0, 100.0, 300.0)
		_recoil_pitch += 0.8

		var space := get_world_3d().direct_space_state
		var q := PhysicsRayQueryParameters3D.create(_cam.global_position, _cam.global_position - _cam.global_transform.basis.z * 180.0)
		var hit := space.intersect_ray(q)
		if not hit.is_empty() and hit["collider"] is AIBotAgent:
			var bot := hit["collider"] as AIBotAgent
			bot.hp -= 41.0
			total_damage += 41.0
			if bot.hp <= 0.0 and bot.state != AIBotAgent.AIState.DEAD:
				bot.state = AIBotAgent.AIState.DEAD
				bot.visible = false
				kills += 1
				alive_bots = maxi(0, alive_bots - 1)
				if has_node("/root/AudioManager"):
					get_node("/root/AudioManager").play_2d(AudioPaths.KILL_CONFIRM)
				if alive_bots == 0:
					_finish_match(true)

func _on_ads_pressed() -> void:
	_is_ads = not _is_ads
	_touch.is_ads = _is_ads
	_player.set_aiming(_is_ads)
	_hud.set_ads(_is_ads)

func _on_reload_pressed() -> void:
	_ammo = _mag_size
	_hud.set_ammo(_ammo, _mag_size)
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").play_2d(AudioPaths.RELOAD_BOLT)

func _on_vehicle_pressed() -> void:
	if _vehicle == null: return
	if _in_vehicle:
		_in_vehicle = false
		_player.global_position = _vehicle.global_position + Vector3(-2.5, 1.0, 0)
		_vehicle_btn.text = "上车/加油"
	elif _player.global_position.distance_to(_vehicle.global_position) < 6.0:
		if _vehicle.fuel < 50.0 and gas_cans > 0:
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
