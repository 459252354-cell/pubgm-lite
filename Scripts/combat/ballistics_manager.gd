class_name BallisticsManager
extends Node3D

signal hit_confirmed(damage: float, is_head: bool, world_pos: Vector3)

const MAX_BULLETS := 20
const MAX_DECALS := 30
const MAX_SHELLS := 50

class ActiveBullet:
	var active: bool = false
	var pos: Vector3 = Vector3.ZERO
	var vel: Vector3 = Vector3.ZERO
	var base_damage: float = 41.0
	var falloff_start: float = 100.0
	var falloff_end: float = 300.0
	var traveled: float = 0.0
	var pen_left: int = 1
	var age: float = 0.0
	var visual: MeshInstance3D

var _bullets: Array[ActiveBullet] = []
var _decals: Array[Decal] = []
var _decal_cursor: int = 0
var _blood_decals: Array[Decal] = []
var _blood_cursor: int = 0
var _ray_params: PhysicsRayQueryParameters3D

var _tex_bullet_hole: Texture2D
var _tex_blood: Texture2D

func _ready() -> void:
	_tex_bullet_hole = load("res://Generated/Textures/T14_Decal_BulletHole.png")
	_tex_blood = load("res://Generated/Textures/T15_Decal_Blood.png")
	_ray_params = PhysicsRayQueryParameters3D.new()

	var bullet_mesh := MeshBuilder.new().add_cylinder(0.008, 0.08, 6).to_mesh("SM_Pool_Bullet", false)
	var bullet_mat := StandardMaterial3D.new()
	bullet_mat.albedo_color = Color(1.0, 0.85, 0.3)
	bullet_mat.emission_enabled = true
	bullet_mat.emission = Color(1.0, 0.7, 0.2)

	for _i in range(MAX_BULLETS):
		var b := ActiveBullet.new()
		b.visual = MeshInstance3D.new()
		b.visual.mesh = bullet_mesh
		b.visual.material_override = bullet_mat
		b.visual.hide()
		add_child(b.visual)
		_bullets.append(b)

	for _i in range(MAX_DECALS):
		var d := Decal.new()
		d.texture_albedo = _tex_bullet_hole
		d.size = Vector3(0.18, 0.18, 0.18)
		d.hide()
		add_child(d)
		_decals.append(d)

	for _i in range(20):
		var bd := Decal.new()
		bd.texture_albedo = _tex_blood
		bd.size = Vector3(0.35, 0.35, 0.35)
		bd.hide()
		add_child(bd)
		_blood_decals.append(bd)

func spawn_bullet(origin: Vector3, dir: Vector3, speed: float, damage: float, f_start: float, f_end: float, pen_level: int = 1) -> void:
	for b in _bullets:
		if not b.active:
			b.active = true
			b.pos = origin
			b.vel = dir.normalized() * speed
			b.base_damage = damage
			b.falloff_start = f_start
			b.falloff_end = f_end
			b.traveled = 0.0
			b.pen_left = pen_level
			b.age = 0.0
			b.visual.global_position = origin
			b.visual.show()
			return

func _physics_process(delta: float) -> void:
	var space := get_world_3d().direct_space_state
	for b in _bullets:
		if not b.active:
			continue
		b.age += delta
		if b.age > 3.0:
			_recycle_bullet(b)
			continue

		b.vel.y -= 9.8 * delta
		var next_pos := b.pos + b.vel * delta
		_ray_params.from = b.pos
		_ray_params.to = next_pos
		var hit := space.intersect_ray(_ray_params)
		if hit.is_empty():
			b.traveled += b.pos.distance_to(next_pos)
			b.pos = next_pos
			b.visual.global_position = b.pos
		else:
			var hit_pos: Vector3 = hit["position"]
			var hit_norm: Vector3 = hit["normal"]
			var collider: Object = hit["collider"]
			b.traveled += b.pos.distance_to(hit_pos)

			var dist_t := clampf((b.traveled - b.falloff_start) / maxf(1.0, b.falloff_end - b.falloff_start), 0.0, 1.0)
			var dmg := lerpf(b.base_damage, b.base_damage * 0.55, dist_t)

			if collider is Node and collider.has_meta("hit_target"):
				var target: HitTarget = collider.get_meta("hit_target")
				var zone: String = collider.get_meta("hit_zone")
				var res := target.apply_bullet_hit(dmg, zone)
				_spawn_blood_decal(hit_pos, hit_norm)
				hit_confirmed.emit(res["damage"], res["is_head"], hit_pos)
				_recycle_bullet(b)
			else:
				_spawn_bullet_hole(hit_pos, hit_norm)
				var mat_type: String = str(collider.get_meta("surface_type")) if (collider is Node and collider.has_meta("surface_type")) else "concrete"
				if mat_type == "wood" and b.pen_left > 0:
					b.pen_left -= 1
					b.base_damage *= 0.65 # 35% attenuation through wood
					b.pos = hit_pos + b.vel.normalized() * 0.15
				elif mat_type == "vehicle" and b.pen_left > 0:
					b.pen_left -= 1
					b.base_damage *= 0.50 # 50% attenuation through vehicle
					b.pos = hit_pos + b.vel.normalized() * 0.25
				else:
					_recycle_bullet(b)

func _recycle_bullet(b: ActiveBullet) -> void:
	b.active = false
	b.visual.hide()

func _spawn_bullet_hole(pos: Vector3, normal: Vector3) -> void:
	var d := _decals[_decal_cursor]
	_decal_cursor = (_decal_cursor + 1) % _decals.size()
	d.global_position = pos + normal * 0.02
	d.show()

func _spawn_blood_decal(pos: Vector3, normal: Vector3) -> void:
	var d := _blood_decals[_blood_cursor]
	_blood_cursor = (_blood_cursor + 1) % _blood_decals.size()
	d.global_position = pos + normal * 0.02
	d.show()
