class_name HitTarget
extends Node3D

@export var max_hp: float = 100.0
@export var vest_level: int = 2
@export var helmet_level: int = 2

var hp: float = 100.0
var vest: ArmorData
var helmet: ArmorData

func _ready() -> void:
	hp = max_hp
	vest = ArmorData.create_vest(vest_level)
	helmet = ArmorData.create_helmet(helmet_level)
	_build_target_visuals()

func _build_target_visuals() -> void:
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.25, 0.45, 0.65)
	var head_mat := StandardMaterial3D.new()
	head_mat.albedo_color = Color(0.85, 0.35, 0.25)

	# Torso hitbox (1.0x)
	_add_zone("Body", Vector3(0, 1.0, 0), Vector3(0.45, 0.70, 0.25), body_mat, "torso")
	# Head hitbox (2.5x)
	_add_zone("Head", Vector3(0, 1.55, 0), Vector3(0.24, 0.26, 0.24), head_mat, "head")
	# Limb hitbox (0.8x)
	_add_zone("Limb", Vector3(0, 0.40, 0), Vector3(0.36, 0.50, 0.22), body_mat, "limb")

func _add_zone(z_name: String, pos: Vector3, size: Vector3, mat: Material, zone_tag: String) -> void:
	var sb := StaticBody3D.new()
	sb.name = z_name
	sb.position = pos
	sb.set_meta("hit_target", self)
	sb.set_meta("hit_zone", zone_tag)
	var mi := MeshInstance3D.new()
	mi.mesh = MeshBuilder.new().add_box(size.x, size.y, size.z, 1).to_mesh("SM_Target_" + z_name, false)
	mi.material_override = mat
	sb.add_child(mi)
	MeshBuilder.auto_collider(sb, mi.mesh.get_aabb(), MeshBuilder.ColliderKind.BOX)
	add_child(sb)

func apply_bullet_hit(raw_damage: float, zone_tag: String) -> Dictionary:
	var mult := 1.0
	var is_head := false
	if zone_tag == "head":
		mult = 2.5
		is_head = true
	elif zone_tag == "limb":
		mult = 0.8

	var scaled := raw_damage * mult
	var res := {"final_damage": scaled, "broke": false}
	if is_head and helmet != null:
		res = helmet.absorb_damage(scaled, true)
	elif zone_tag == "torso" and vest != null:
		res = vest.absorb_damage(scaled, false)

	var dmg: float = res["final_damage"]
	hp -= dmg
	if hp <= 0.0:
		hp = max_hp
		vest = ArmorData.create_vest(vest_level)
		helmet = ArmorData.create_helmet(helmet_level)
	return {"damage": dmg, "is_head": is_head, "broke": res["broke"], "hp_left": hp}
