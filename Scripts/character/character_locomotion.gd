class_name CharacterLocomotion
extends CharacterBody3D

enum BaseState {
	IDLE, IDLE_AIM, WALK, WALK_AIM, RUN, RUN_AIM, SPRINT,
	CROUCH, CROUCH_WALK, PRONE, PRONE_CRAWL, JUMP, FALL, LAND,
	LAND_ROLL, HIT_STIFF, CLIMB, SWIM, ENTER_VEHICLE, EXIT_VEHICLE,
	REVIVE, KNOCK, DEATH
}

enum UpperState {
	NONE, AIM_IN, AIM_OUT, FIRE_SINGLE, FIRE_LOOP,
	RELOAD_EMPTY, RELOAD_TACTICAL, RELOAD_SNIPER_BOLT,
	RELOAD_LEVER, RELOAD_REVOLVER, SWITCH_WEAPON, USE_MEDICAL,
	THROW_UNDERHAND, THROW_OVERHAND,
	PARACHUTE_FREEFALL, PARACHUTE_DIVE, PARACHUTE_OPEN, PARACHUTE_GLIDE, PARACHUTE_LAND
}

enum Posture { STAND, CROUCH, PRONE }

@export var config: GameConfig
@export var walk_speed: float = 3.2
@export var run_speed: float = 5.6
@export var sprint_speed: float = 6.8
@export var crouch_speed: float = 2.2
@export var prone_speed: float = 1.2
@export var jump_velocity: float = 5.2

var base_state: int = BaseState.IDLE
var upper_state: int = UpperState.NONE
var posture: int = Posture.STAND
var is_aiming: bool = false
var is_in_water: bool = false

var skeleton: Skeleton3D
var collider: CollisionShape3D
var camera_pivot: Node3D
var fps_weapon_mount: Node3D
var climb_ray: RayCast3D
var left_foot_ray: RayCast3D
var right_foot_ray: RayCast3D

var _anim_time: float = 0.0
var _hit_stiff_timer: float = 0.0
var _hit_stiff_cooldown: float = 0.0
var _climb_timer: float = 0.0
var _left_hand_ik_offset: Vector3 = Vector3(-0.08, 0.02, -0.32)

const DEFAULT_WEAPON_POS := Vector3(0.26, -0.20, -0.42)
const ADS_WEAPON_POS := Vector3(0.10, -0.12, -0.30)

func _ready() -> void:
	if config == null:
		config = GameConfig.load_runtime_config()
	_setup_rays()

func _setup_rays() -> void:
	climb_ray = RayCast3D.new()
	climb_ray.position = Vector3(0, 1.4, 0)
	climb_ray.target_position = Vector3(0, 1.5, -0.8)
	add_child(climb_ray)

	left_foot_ray = RayCast3D.new()
	left_foot_ray.position = Vector3(-0.1, 0.4, 0)
	left_foot_ray.target_position = Vector3(0, -0.8, 0)
	add_child(left_foot_ray)

	right_foot_ray = RayCast3D.new()
	right_foot_ray.position = Vector3(0.1, 0.4, 0)
	right_foot_ray.target_position = Vector3(0, -0.8, 0)
	add_child(right_foot_ray)

func set_posture(new_posture: int) -> void:
	posture = new_posture
	if collider == null or not (collider.shape is CapsuleShape3D):
		return
	var cap := collider.shape as CapsuleShape3D
	match posture:
		Posture.STAND:
			cap.height = config.stand_height
			collider.position.y = config.stand_height * 0.5
			if camera_pivot: camera_pivot.position.y = 1.62
		Posture.CROUCH:
			cap.height = config.crouch_height
			collider.position.y = config.crouch_height * 0.5
			if camera_pivot: camera_pivot.position.y = 1.05
		Posture.PRONE:
			cap.height = config.prone_height
			collider.position.y = config.prone_height * 0.5
			if camera_pivot: camera_pivot.position.y = 0.42

func set_aiming(aim: bool) -> void:
	is_aiming = aim
	upper_state = UpperState.AIM_IN if aim else UpperState.AIM_OUT

func set_foregrip_ik_offset(local_offset: Vector3) -> void:
	_left_hand_ik_offset = local_offset

func trigger_hit_stiff() -> void:
	if _hit_stiff_cooldown > 0.0:
		return
	_hit_stiff_timer = 0.25
	_hit_stiff_cooldown = 15.0
	base_state = BaseState.HIT_STIFF

func _physics_process(delta: float) -> void:
	if _hit_stiff_cooldown > 0.0:
		_hit_stiff_cooldown = maxf(0.0, _hit_stiff_cooldown - delta)
	if _hit_stiff_timer > 0.0:
		_hit_stiff_timer = maxf(0.0, _hit_stiff_timer - delta)
		return

	if base_state == BaseState.CLIMB:
		_climb_timer -= delta
		velocity = Vector3(0, 1.2, -0.4)
		move_and_slide()
		if _climb_timer <= 0.0:
			base_state = BaseState.IDLE
		return

	if not is_on_floor():
		velocity.y -= config.gravity * delta
	elif Input.is_action_just_pressed("ui_accept") and posture == Posture.STAND:
		if climb_ray.is_colliding():
			base_state = BaseState.CLIMB
			_climb_timer = 0.9
			return
		velocity.y = jump_velocity

	var input_dir := Vector2.ZERO
	if Input.is_action_pressed("ui_up"): input_dir.y -= 1.0
	if Input.is_action_pressed("ui_down"): input_dir.y += 1.0
	if Input.is_action_pressed("ui_left"): input_dir.x -= 1.0
	if Input.is_action_pressed("ui_right"): input_dir.x += 1.0
	input_dir = input_dir.normalized()

	var speed := run_speed
	if posture == Posture.CROUCH: speed = crouch_speed
	elif posture == Posture.PRONE: speed = prone_speed
	elif is_aiming: speed = walk_speed
	if is_in_water: speed *= 0.8

	var move_dir := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	velocity.x = move_dir.x * speed
	velocity.z = move_dir.z * speed
	move_and_slide()

	_update_base_state(input_dir.length())

func _update_base_state(move_mag: float) -> void:
	if not is_on_floor():
		base_state = BaseState.JUMP if velocity.y > 0.0 else BaseState.FALL
		return
	match posture:
		Posture.CROUCH:
			base_state = BaseState.CROUCH_WALK if move_mag > 0.1 else BaseState.CROUCH
		Posture.PRONE:
			base_state = BaseState.PRONE_CRAWL if move_mag > 0.1 else BaseState.PRONE
		_:
			if move_mag > 0.1:
				base_state = BaseState.RUN_AIM if is_aiming else BaseState.RUN
			else:
				base_state = BaseState.IDLE_AIM if is_aiming else BaseState.IDLE

func _process(delta: float) -> void:
	_anim_time += delta
	# Smooth ADS weapon mount lerp (Chapter 6.3)
	if fps_weapon_mount != null:
		var target := ADS_WEAPON_POS if is_aiming else DEFAULT_WEAPON_POS
		fps_weapon_mount.position = fps_weapon_mount.position.lerp(target, minf(1.0, delta * 10.0))

	if skeleton != null:
		_update_procedural_pose(delta)

func _update_procedural_pose(delta: float) -> void:
	var blend_w := minf(1.0, delta / 0.15) # 0.15s transition (Chapter 9)
	var hips_idx := skeleton.find_bone("Hips")
	var spine_idx := skeleton.find_bone("Spine")
	var l_ul := skeleton.find_bone("LeftUpperLeg")
	var r_ul := skeleton.find_bone("RightUpperLeg")
	var l_ll := skeleton.find_bone("LeftLowerLeg")
	var r_ll := skeleton.find_bone("RightLowerLeg")
	var head_idx := skeleton.find_bone("Head")
	var ik_l := skeleton.find_bone("LeftHandIK_Target")

	var target_hips_y := 0.95
	var target_hips_rot := Quaternion.IDENTITY
	var stride := 0.0

	if posture == Posture.CROUCH:
		target_hips_y = 0.62
	elif posture == Posture.PRONE:
		target_hips_y = 0.22
		target_hips_rot = Quaternion(Vector3.RIGHT, deg_to_rad(-82.0))

	if base_state in [BaseState.WALK, BaseState.RUN, BaseState.CROUCH_WALK, BaseState.PRONE_CRAWL, BaseState.RUN_AIM]:
		stride = sin(_anim_time * 9.0) * 0.45

	if hips_idx >= 0:
		var pos := skeleton.get_bone_pose_position(hips_idx)
		pos.y = lerpf(pos.y, target_hips_y, blend_w)
		skeleton.set_bone_pose_position(hips_idx, pos)
		skeleton.set_bone_pose_rotation(hips_idx, skeleton.get_bone_pose_rotation(hips_idx).slerp(target_hips_rot, blend_w))

	if l_ul >= 0 and r_ul >= 0:
		var bend := deg_to_rad(42.0) if posture == Posture.CROUCH else 0.0
		skeleton.set_bone_pose_rotation(l_ul, Quaternion(Vector3.RIGHT, stride + bend))
		skeleton.set_bone_pose_rotation(r_ul, Quaternion(Vector3.RIGHT, -stride + bend))
	if l_ll >= 0 and r_ll >= 0:
		var knee := deg_to_rad(-75.0) if posture == Posture.CROUCH else deg_to_rad(-absf(stride) * 35.0)
		skeleton.set_bone_pose_rotation(l_ll, Quaternion(Vector3.RIGHT, knee))
		skeleton.set_bone_pose_rotation(r_ll, Quaternion(Vector3.RIGHT, knee))

	if spine_idx >= 0:
		var aim_pitch := deg_to_rad(-8.0) if is_aiming else 0.0
		skeleton.set_bone_pose_rotation(spine_idx, skeleton.get_bone_pose_rotation(spine_idx).slerp(Quaternion(Vector3.RIGHT, aim_pitch), blend_w))

	if head_idx >= 0 and camera_pivot != null:
		# Head LookAt weight 0.3 (Chapter 6.4)
		var look_q := Quaternion(Vector3.RIGHT, camera_pivot.rotation.x * 0.3)
		skeleton.set_bone_pose_rotation(head_idx, look_q)

	if ik_l >= 0:
		# Left hand IK target interp 8 (Chapter 6.4)
		var cur := skeleton.get_bone_pose_position(ik_l)
		skeleton.set_bone_pose_position(ik_l, cur.lerp(_left_hand_ik_offset, minf(1.0, delta * 8.0)))
