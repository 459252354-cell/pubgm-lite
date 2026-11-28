class_name LootItemNode
extends Area3D

enum LootCategory { ARMOR = 4, MEDS = 3, AMMO = 2, ATTACHMENT = 1, WEAPON = 0 }

@export var item_id: String = "first_aid"
@export var category: int = LootCategory.MEDS
@export var is_high_tier: bool = false
@export var weight: float = 10.0

var _visual: Node3D
var _light_col: MeshInstance3D
var _light_mat: StandardMaterial3D
var _t: float = 0.0
var _picked: bool = false

func _ready() -> void:
	_build_visual()
	var col := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 0.45
	col.shape = sph
	add_child(col)

func _build_visual() -> void:
	_visual = Node3D.new()
	add_child(_visual)

	var mat := StandardMaterial3D.new()
	var mb := MeshBuilder.new()

	match item_id:
		"bandage":
			mat.albedo_color = Color(0.92, 0.90, 0.85)
			mb.add_cylinder(0.08, 0.14, 10)
		"first_aid":
			mat.albedo_color = Color(0.90, 0.92, 0.94)
			mb.add_box(0.28, 0.10, 0.22, 1)
			_add_cross_badge(Color(0.85, 0.15, 0.15), Vector3(0, 0.055, 0))
		"energy_drink":
			mat.albedo_color = Color(0.15, 0.55, 0.92)
			mb.add_cylinder(0.055, 0.18, 10)
		"painkiller":
			mat.albedo_color = Color(0.88, 0.52, 0.16)
			mb.add_cylinder(0.06, 0.16, 10)
		"adrenaline":
			mat.albedo_color = Color(0.20, 0.82, 0.45)
			mb.add_cylinder(0.025, 0.24, 8)
		"med_kit":
			mat.albedo_color = Color(0.18, 0.48, 0.24)
			mb.add_box(0.34, 0.14, 0.26, 1)
			_add_cross_badge(Color(0.3, 1.0, 0.4), Vector3(0, 0.075, 0))
		"ammo_556":
			mat.albedo_color = Color(0.28, 0.36, 0.22)
			mb.add_box(0.22, 0.12, 0.14, 1)
		"vest_lv3":
			mat.albedo_color = Color(0.18, 0.20, 0.22)
			mb.add_box(0.34, 0.40, 0.20, 1)
			mb.combine(MeshBuilder.new().add_box(0.46, 0.12, 0.18, 1), Vector3(0, 0.16, 0))
		"helmet_lv3":
			mat.albedo_color = Color(0.16, 0.18, 0.20)
			mb.add_sphere(0.16, 10, 8)
			mb.combine(MeshBuilder.new().add_box(0.34, 0.14, 0.08, 1), Vector3(0, -0.04, 0))
		_:
			mat.albedo_color = Color(0.72, 0.62, 0.30)
			mb.add_box(0.24, 0.12, 0.18, 1)

	var mi := MeshInstance3D.new()
	mi.mesh = mb.to_mesh("SM_Loot_" + item_id, false)
	mi.material_override = mat
	_visual.add_child(mi)

	if is_high_tier:
		_light_col = MeshInstance3D.new()
		_light_col.mesh = MeshBuilder.new().add_cylinder(0.20, 1.4, 10, false, false).to_mesh("SM_LootBeam", false)
		_light_col.position.y = 0.7
		_light_mat = StandardMaterial3D.new()
		_light_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_light_mat.albedo_color = Color(1.0, 0.80, 0.25, 0.28)
		_light_mat.emission_enabled = true
		_light_mat.emission = Color(1.0, 0.75, 0.20)
		_light_col.material_override = _light_mat
		add_child(_light_col)

func _add_cross_badge(col: Color, pos: Vector3) -> void:
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = col
	cmat.emission_enabled = true
	cmat.emission = col
	var mb := MeshBuilder.new().add_box(0.10, 0.01, 0.03, 1).combine(MeshBuilder.new().add_box(0.03, 0.01, 0.10, 1))
	var mi := MeshInstance3D.new()
	mi.mesh = mb.to_mesh("SM_Cross", false)
	mi.material_override = cmat
	mi.position = pos
	_visual.add_child(mi)

func _process(delta: float) -> void:
	if _picked:
		return
	_t += delta
	_visual.rotation_degrees.y += 30.0 * delta # 30 deg/s spin
	_visual.position.y = 0.22 + sin(_t * 3.0) * 0.05 # +-0.05m bob
	if _light_mat != null:
		# 1.2s breathing emission pulse
		var pulse := 0.5 + 0.5 * sin(_t * (TAU / 1.2))
		_light_mat.emission_energy_multiplier = 0.5 + pulse * 1.5

func play_pickup(on_done: Callable) -> void:
	if _picked:
		return
	_picked = true
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector3.ZERO, 0.2)
	tw.tween_callback(func():
		on_done.call()
		queue_free()
	)
