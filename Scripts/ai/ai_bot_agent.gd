class_name AIBotAgent
extends CharacterBody3D

enum AIState { PATROL, ALERT, COMBAT, RETREAT, DEAD }
enum Difficulty { BOT, NORMAL, HARD, ELITE }

@export var difficulty: int = Difficulty.NORMAL
var state: int = AIState.PATROL
var hp: float = 100.0
var cover_points: Array[Vector3] = []
var target_player: Node3D = null

var _patrol_target: Vector3 = Vector3.ZERO
var _pause_timer: float = 0.0
var _fire_timer: float = 0.8
var _skel: Skeleton3D

func _ready() -> void:
	_skel = CharacterSkeletonBuilder.build_humanoid_skeleton()
	add_child(_skel)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = load("res://Generated/Textures/T02_Camo_Desert.png")
	CharacterSkeletonBuilder.build_third_person_character(_skel, mat)

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.height = 1.80
	cap.radius = 0.35
	col.shape = cap
	col.position.y = 0.90
	add_child(col)
	_pick_patrol_point()

func _pick_patrol_point() -> void:
	_patrol_target = Vector3(randf_range(-18, 18), 0, randf_range(-18, 18))

func tick_ai_sliced(dt: float) -> void:
	if state == AIState.DEAD:
		return

	if hp < 30.0 and state != AIState.RETREAT:
		state = AIState.RETREAT

	match state:
		AIState.PATROL:
			var to_p := _patrol_target - global_position
			to_p.y = 0
			if to_p.length() < 1.0:
				_pause_timer -= dt
				if _pause_timer <= 0.0:
					_pause_timer = randf_range(2.0, 5.0)
					_pick_patrol_point()
			else:
				var dir := to_p.normalized()
				velocity = dir * 3.0
				look_at(global_position + dir, Vector3.UP)
				move_and_slide()

			if target_player != null and global_position.distance_to(target_player.global_position) < 25.0:
				state = AIState.COMBAT
		AIState.COMBAT:
			if target_player != null:
				look_at(Vector3(target_player.global_position.x, global_position.y, target_player.global_position.z), Vector3.UP)
			# Seek CoverPoint within 10m
			if not cover_points.is_empty():
				var c := cover_points[0]
				if global_position.distance_to(c) > 1.2:
					velocity = (c - global_position).normalized() * 4.2
					move_and_slide()
			_fire_timer -= dt
			if _fire_timer <= 0.0:
				_fire_timer = randf_range(0.5, 1.5)
				print("[AI Bot] %s firing from cover!" % name)
		AIState.RETREAT:
			if not cover_points.is_empty():
				velocity = (cover_points[0] - global_position).normalized() * 4.5
				move_and_slide()
			hp = minf(100.0, hp + 12.0 * dt)
			if hp >= 75.0:
				state = AIState.COMBAT
