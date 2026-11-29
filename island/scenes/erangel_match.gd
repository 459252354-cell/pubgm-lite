extends Node3D

enum MatchPhase { PLANE, FREEFALL, PARACHUTE, COMBAT, MATCH_OVER }

var phase: int = MatchPhase.COMBAT
var match_time: float = 0.0
var kills: int = 0
var total_damage: float = 0.0
var alive_bots: int = 8
var gas_cans: int = 1
var medkits: int = 2
var grenades: int = 3
var is_tpp: bool = true

var weapon_slots: Array[String] = ["m416", "awm"]
var active_slot: int = 0
var slot_ammo: Array[int] = [30, 5]
var slot_max: Array[int] = [30, 5]

var _player: CharacterLocomotion
var _cam: Camera3D
var _tp_skel: Skeleton3D
var _tp_weapon_socket: Node3D
var _fp_weapon_socket: Node3D
var _ballistics: BallisticsManager
var _chunk_loader: ChunkLoader
var _zone: ZoneManager
var _plane: Node3D
var _chute: Node3D
var _vehicle: ProceduralVehicle
var _in_vehicle: bool = false

var _yaw_deg: float = 0.0
var _pitch_deg: float = -6.0
var _recoil_pitch: float = 0.0
var _move_vec: Vector2 = Vector2.ZERO
var _is_sprinting: bool = false
var _is_ads: bool = false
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
@onready var _vehicle_btn: Button = $TacticalHUD/VehicleBtn
@onready var _view_btn: Button = $TacticalHUD/ViewToggleBtn
@onready var _slot1_btn: Button = $TacticalHUD/WeaponSlots/Slot1Btn
@onready var _slot2_btn: Button = $TacticalHUD/WeaponSlots/Slot2Btn
@onready var _med_btn: Button = $TacticalHUD/LeftBottom/MedBtn
@onready var _grenade_btn: Button = $TacticalHUD/RightCluster/GrenadeBtn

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
		_enter_combat_direct_pochinki()
	else:
		_enter_plane()

func _setup_environment() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.18, 0.28, 0.40)
	sky_mat.sky_horizon_color = Color(0.50, 0.56, 0.62)
	sky_mat.ground_bottom_color = Color(0.22, 0.25, 0.20)
	sky_mat.ground_horizon_color = Color(0.42, 0.46, 0.42)
	sky_mat.sky_energy_multiplier = 0.85
	var sky := Sky.new(); sky.sky_material = sky_mat

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#8A9AAA")
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = Color("#8C98A2")
	env.fog_density = 0.00045 # Light realistic haze so ground is ALWAYS clearly visible from plane!
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)

func _setup_world() -> void:
	var ocean := MeshInstance3D.new()
	ocean.mesh = MeshBuilder.new().add_plane(22000.0, 22000.0, 1).to_mesh("SM_Ocean", false)
	ocean.position.y = TerrainDB.SEA_LEVEL
	var omat := StandardMaterial3D.new()
	omat.albedo_color = Color(0.11, 0.26, 0.36, 0.95)
	omat.roughness = 0.2
	omat.cull_mode = BaseMaterial3D.CULL_DISABLED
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

	# Third-person soldier with Survival Backpack + Pan on back
	_tp_skel = CharacterSkeletonBuilder.build_humanoid_skeleton()
	var camo := StandardMaterial3D.new()
	camo.albedo_texture = load("res://Generated/Textures/T01_Camo_Woodland.png")
	CharacterSkeletonBuilder.build_third_person_character(_tp_skel, camo)
	_player.add_child(_tp_skel)
	_player.skeleton = _tp_skel

	var w_attach := BoneAttachment3D.new()
	w_attach.bone_name = "RightHand"
	_tp_skel.add_child(w_attach)
	_tp_weapon_socket = Node3D.new()
	_tp_weapon_socket.position = Vector3(0, 0.05, -0.18)
	w_attach.add_child(_tp_weapon_socket)

	var pivot := Node3D.new(); pivot.position = Vector3(0, 1.55, 0)
	_player.add_child(pivot); _player.camera_pivot = pivot

	_cam = Camera3D.new(); _cam.far = 900.0; _cam.fov = 75.0
	pivot.add_child(_cam)

	_fp_weapon_socket = Node3D.new()
	_fp_weapon_socket.position = Vector3(0.24, -0.22, -0.45)
	pivot.add_child(_fp_weapon_socket)
	_player.fps_weapon_mount = _fp_weapon_socket

	_equip_slot(0)

	_chute = ModelCatalog.instantiate_fbx("res://Models/Parachute/Parachute.obj", 4.8)
	if _chute == null:
		_chute = Node3D.new()
	_chute.position = Vector3(0, 3.4, 0)
	_chute.visible = false
	_player.add_child(_chute)

	add_child(_player)
	_chunk_loader.set_target(_player)
	_update_hud_labels()

func _apply_camera_mode() -> void:
	if phase == MatchPhase.PLANE:
		_tp_skel.visible = false
		_fp_weapon_socket.visible = false
		return
	var show_tp := (is_tpp or phase in [MatchPhase.FREEFALL, MatchPhase.PARACHUTE]) and not _is_ads
	_tp_skel.visible = show_tp
	_fp_weapon_socket.visible = not show_tp
	if phase == MatchPhase.FREEFALL or phase == MatchPhase.PARACHUTE:
		_cam.position = Vector3(0.3, 1.2, 4.8)
	elif show_tp:
		_cam.position = Vector3(0.55, 0.35, 2.8)
	else:
		_cam.position = Vector3.ZERO
	_cam.rotation = Vector3.ZERO

func _equip_slot(idx: int) -> void:
	active_slot = idx
	var wid: String = weapon_slots[active_slot]
	for sock in [_fp_weapon_socket, _tp_weapon_socket]:
		for c in sock.get_children(): c.queue_free()
		var fbx_path: String = ModelCatalog.WEAPON_FBX.get(wid, "res://Models/FBX/Weapons/AssaultRifle2_1.fbx")
		var w := ModelCatalog.instantiate_fbx(fbx_path, 0.80)
		if w != null:
			w.rotation_degrees.y = 90.0
			sock.add_child(w)
			# Attach real Scope_2.fbx on top!
			var scope := ModelCatalog.instantiate_fbx(ModelCatalog.ACCESSORY_FBX["scope_4x"], 0.16)
			if scope != null:
				scope.position = Vector3(0, 0.08, 0)
				w.add_child(scope)
	_update_hud_labels()

func _enter_plane() -> void:
	phase = MatchPhase.PLANE
	_plane = ModelCatalog.instantiate_fbx("res://Models/C130/scene.gltf", 26.0)
	if _plane == null:
		_plane = C130Plane.new()
	else:
		# C130 GLTF is Z-up (fuselage along Y); rotate -90 deg on X so it flies HORIZONTALLY!
		_plane.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	_plane.position = Vector3(-200.0, 180.0, 560.0)
	add_child(_plane)
	_chunk_loader.force_load_around(Vector3(-200, 0, 300))
	_chunk_loader.force_load_around(Vector3(-200, 0, 560))
	_player.set_physics_process(false)
	_jump_plane_btn.visible = true
	_jump_plane_btn.text = "跳伞 (JUMP)"
	_apply_camera_mode()

func _enter_combat_direct_pochinki() -> void:
	var p := Vector3(-200.0, TerrainDB.height_at(Vector3(-200, 0, 300)) + 0.5, 300.0)
	_player.global_position = p
	_enter_combat()

func _enter_combat() -> void:
	phase = MatchPhase.COMBAT
	_chute.visible = false
	_jump_plane_btn.visible = false
	_chunk_loader.force_load_around(_player.global_position)
	_player.set_physics_process(true)
	_apply_camera_mode()
	_banner_label.text = "已进入 P城 (Pochinki) — 搜集地上真枪/汽油桶，淘汰全部敌人"
	_spawn_nearby_vehicle_loot_and_bots()
	get_tree().create_timer(4.0).timeout.connect(func():
		if is_instance_valid(_banner_label): _banner_label.text = ""
	)

func _spawn_nearby_vehicle_loot_and_bots() -> void:
	var p := _player.global_position
	var v_pos := Vector3(p.x + 8.0, TerrainDB.height_at(Vector3(p.x + 8.0, 0, p.z - 8.0)) + 0.6, p.z - 8.0)
	_vehicle = ProceduralVehicle.new()
	_vehicle.position = v_pos
	_vehicle.build_vehicle("jeep")
	add_child(_vehicle)

	var starter_loot := ["akm", "kar98k", "p90", "deagle", "gas_can", "first_aid", "med_kit", "frag"]
	for i in range(starter_loot.size()):
		var lx := p.x + (i - 3.5) * 2.0
		var lz := p.z - 5.0
		var ly := TerrainDB.height_at(Vector3(lx, 0, lz))
		ErangelLootSpawner.spawn_specific(self, Vector3(lx, ly, lz), starter_loot[i])

	for i in range(alive_bots):
		var ang := float(i) / float(alive_bots) * TAU
		var dist := randf_range(26.0, 72.0)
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
	_alive_label.text = "存活 %d  |  淘汰 %d  |  油量 %.0f%%" % [alive_bots, kills, _vehicle.fuel if _vehicle != null else 100.0]

	if phase == MatchPhase.PLANE:
		_plane.position.z -= 55.0 * delta
		# Authentic PUBG Mobile C-130 Chase Camera: 32m behind, 10m above, looking down at plane + Pochinki!
		_player.global_position = _plane.position + Vector3(0, 10.0, 32.0)
		_player.camera_pivot.rotation = Vector3.ZERO
		_cam.position = Vector3.ZERO
		_cam.look_at(_plane.global_position + Vector3(0, -4.0, -10.0), Vector3.UP)
		_banner_label.text = "C-130 运输机飞越海岛 — 点击跳伞"
		if _plane.position.z < 120.0:
			_on_jump_plane_pressed()
		return
	elif phase == MatchPhase.FREEFALL or phase == MatchPhase.PARACHUTE:
		var fall_spd := 42.0 if phase == MatchPhase.FREEFALL else 16.0
		var ground_y := TerrainDB.height_at(_player.global_position)
		_player.global_position.y -= fall_spd * delta
		_player.global_position.x += _move_vec.x * 16.0 * delta
		_player.global_position.z += _move_vec.y * 16.0 * delta
		if phase == MatchPhase.FREEFALL and (_player.global_position.y - ground_y) <= 130.0:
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
		if _vehicle != null:
			_vehicle_btn.visible = _in_vehicle or (_player.global_position.distance_to(_vehicle.global_position) < 7.0)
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
		var target_fov := 32.0 if _is_ads else 75.0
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

func _update_hud_labels() -> void:
	_hud.set_ammo(slot_ammo[active_slot], slot_max[active_slot])
	_slot1_btn.text = "1. %s (%d/%d)" % [weapon_slots[0].to_upper(), slot_ammo[0], slot_max[0]]
	_slot2_btn.text = "2. %s (%d/%d)" % [weapon_slots[1].to_upper(), slot_ammo[1], slot_max[1]]
	_med_btn.text = "打药(%d)" % medkits
	_grenade_btn.text = "雷(%d)" % grenades

func _on_pickup_pressed() -> void:
	if _nearby_loot == null or not is_instance_valid(_nearby_loot): return
	var lid: String = str(_nearby_loot.get_meta("loot_id"))
	var lcat: String = str(_nearby_loot.get_meta("loot_cat"))
	if lcat == "weapon":
		weapon_slots[active_slot] = lid
		slot_max[active_slot] = 5 if lid in ["awm", "kar98k"] else (50 if lid == "p90" else 30)
		slot_ammo[active_slot] = slot_max[active_slot]
		_equip_slot(active_slot)
	elif lcat == "med": medkits += 1
	elif lcat == "fuel": gas_cans += 1
	elif lcat == "throw": grenades += 1
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").play_2d(AudioPaths.ITEM_PICKUP)
	_nearby_loot.queue_free()
	_nearby_loot = null
	_update_hud_labels()

func _on_slot1_pressed() -> void: _equip_slot(0)
func _on_slot2_pressed() -> void: _equip_slot(1)

func _on_jump_plane_pressed() -> void:
	if phase == MatchPhase.PLANE:
		phase = MatchPhase.FREEFALL
		_jump_plane_btn.visible = false
		_player.global_position = _plane.position + Vector3(0, -4.0, 0)
		_plane.queue_free()
		_apply_camera_mode()
		_banner_label.text = "自由落体中 (130米自动开伞)"

func _on_view_toggle_pressed() -> void:
	is_tpp = not is_tpp
	_view_btn.text = "TPP" if is_tpp else "FPP"
	_apply_camera_mode()

func _on_fire_pressed() -> void:
	if phase != MatchPhase.COMBAT or _in_vehicle: return
	if slot_ammo[active_slot] > 0:
		slot_ammo[active_slot] -= 1
		_update_hud_labels()
		_hud.add_spread(3.5)
		_hud.trigger_haptic(50)
		if has_node("/root/AudioManager"):
			var sfx := AudioPaths.GUN_AWM if weapon_slots[active_slot] == "awm" else AudioPaths.GUN_M416
			get_node("/root/AudioManager").play_gunshot_3d(sfx, _player.global_position, _player.global_position)
		_ballistics.spawn_bullet(_cam.global_position, -_cam.global_transform.basis.z, 880.0, 41.0, 100.0, 300.0)
		_recoil_pitch += 0.8

		var space := get_world_3d().direct_space_state
		var q := PhysicsRayQueryParameters3D.create(_cam.global_position, _cam.global_position - _cam.global_transform.basis.z * 220.0)
		var hit := space.intersect_ray(q)
		if not hit.is_empty() and hit["collider"] is AIBotAgent:
			var bot := hit["collider"] as AIBotAgent
			var dmg := 120.0 if weapon_slots[active_slot] in ["awm", "kar98k"] else 41.0
			bot.hp -= dmg
			total_damage += dmg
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
	_apply_camera_mode()

func _on_reload_pressed() -> void:
	slot_ammo[active_slot] = slot_max[active_slot]
	_update_hud_labels()
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").play_2d(AudioPaths.RELOAD_BOLT)

func _on_jump_pressed() -> void:
	if phase == MatchPhase.COMBAT and _player.is_on_floor():
		_player.velocity.y = 6.5

func _on_crouch_pressed() -> void:
	_player.set_posture(CharacterLocomotion.Posture.STAND if _player.posture == CharacterLocomotion.Posture.CROUCH else CharacterLocomotion.Posture.CROUCH)

func _on_prone_pressed() -> void:
	_player.set_posture(CharacterLocomotion.Posture.STAND if _player.posture == CharacterLocomotion.Posture.PRONE else CharacterLocomotion.Posture.PRONE)

func _on_grenade_pressed() -> void:
	if phase != MatchPhase.COMBAT or grenades <= 0: return
	grenades -= 1
	_update_hud_labels()
	var dir := -_cam.global_transform.basis.z
	ThrowableSystem.spawn_throwable(self, ThrowableSystem.Kind.FRAG, _cam.global_position + dir * 1.2, dir * 14.0 + Vector3(0, 5.0, 0))

func _on_vehicle_pressed() -> void:
	if _vehicle == null: return
	if _in_vehicle:
		_in_vehicle = false
		_player.global_position = _vehicle.global_position + Vector3(-2.5, 1.0, 0)
		_vehicle_btn.text = "驾驶 / 加油"
	elif _player.global_position.distance_to(_vehicle.global_position) < 7.0:
		if _vehicle.fuel < 50.0 and gas_cans > 0:
			gas_cans -= 1
			_vehicle.refuel_with_gascan()
		_in_vehicle = true
		_vehicle_btn.text = "下车"

func _on_med_pressed() -> void:
	if medkits > 0 and _hp < 100.0:
		medkits -= 1
		_hp = minf(100.0, _hp + 60.0)
		_update_hud_labels()
		if has_node("/root/AudioManager"):
			get_node("/root/AudioManager").play_2d(AudioPaths.MED_USE)

func _finish_match(won: bool) -> void:
	phase = MatchPhase.MATCH_OVER
	_result_panel.visible = true
	var title := "大吉大利，今晚吃鸡！" if won else "遗憾淘汰，再接再厉"
	_result_label.text = "%s\n淘汰: %d | 伤害: %.0f | 存活时间: %.0f秒" % [title, kills, total_damage, match_time]

func _on_back_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game_entry.tscn")
