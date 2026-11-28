class_name ZoneManager
extends Node3D

signal zone_updated(stage: int, radius: float, time_left: float, outside_dps: float)

const STAGE_DURATIONS := [160.0, 120.0, 84.0, 20.0, 13.0, 2.8]
const STAGE_RADII := [180.0, 110.0, 65.0, 32.0, 14.0, 3.0]

var current_stage: int = 1
var current_radius: float = 180.0
var target_radius: float = 110.0
var stage_timer: float = 160.0
var zone_center: Vector3 = Vector3.ZERO
var is_shrinking: bool = false

var _ring_mesh: MeshInstance3D

func _ready() -> void:
	_ring_mesh = MeshInstance3D.new()
	_ring_mesh.mesh = MeshBuilder.new().add_cylinder(1.0, 40.0, 32, false, false).to_mesh("SM_BlueZoneWall", false)
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = Color(0.15, 0.50, 1.0, 0.28)
	mat.emission_enabled = true
	mat.emission = Color(0.15, 0.55, 1.0)
	_ring_mesh.material_override = mat
	add_child(_ring_mesh)
	_apply_ring_scale()

func start_shrink_now() -> void:
	is_shrinking = true
	stage_timer = 0.0

func _process(delta: float) -> void:
	if not is_shrinking:
		stage_timer = maxf(0.0, stage_timer - delta)
		if stage_timer <= 0.0:
			is_shrinking = true
	else:
		# Chapter 17.1: smooth lerp 0.1
		current_radius = lerpf(current_radius, target_radius, minf(1.0, delta * 0.5))
		_apply_ring_scale()
		if absf(current_radius - target_radius) < 0.5 and current_stage < 6:
			current_stage += 1
			is_shrinking = false
			stage_timer = STAGE_DURATIONS[current_stage - 1]
			target_radius = STAGE_RADII[current_stage - 1]

	var dps := 0.5 * float(current_stage)
	zone_updated.emit(current_stage, current_radius, stage_timer, dps)

func _apply_ring_scale() -> void:
	_ring_mesh.scale = Vector3(current_radius, 1.0, current_radius)
