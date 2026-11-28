class_name GameConfig
extends Resource

enum QualityTier {
	LOW = 0,
	MEDIUM = 1,
	HIGH = 2,
	ULTRA = 3,
}

@export_group("Core Simulation & Frame Budget")
@export var target_frame_rate: int = 60
@export var physics_ticks_per_second: int = 50
@export var network_send_hz: float = 30.0

@export_group("Character Dimensions (Meters)")
@export var stand_height: float = 1.80
@export var crouch_height: float = 1.20
@export var prone_height: float = 0.55
@export var door_height: float = 2.10
@export var door_width: float = 0.90
@export var step_height: float = 0.18
@export var fps_camera_anchor_offset: Vector3 = Vector3(0.0, 0.16, 0.05)

@export_group("Physics & Parachute")
@export var gravity: float = 9.8
@export var air_drag: float = 0.2
@export var terminal_velocity: float = 65.0
@export var forced_parachute_open_height: float = 150.0
@export var parachute_descent_speed: float = 12.0

@export_group("Blue Zone Durations (Seconds) & DPS")
@export var zone_durations: PackedFloat32Array = PackedFloat32Array([160.0, 120.0, 84.0, 20.0, 13.0, 2.8])
@export var zone_dps_per_stage: float = 0.5

@export_group("Hearing Distances (Meters)")
@export var hear_character_max: float = 325.0
@export var hear_vehicle_max: float = 500.0
@export var hear_smoke_max: float = 490.0
@export var hear_grass_footstep: float = 140.0
@export var hear_wheat_footstep: float = 110.0
@export var hear_bush_footstep: float = 90.0
@export var hear_gunshot: float = 100.0
@export var hear_suppressed_gunshot: float = 50.0
@export var hear_parachute_wind: float = 200.0

@export_group("LOD & Pool Capacities")
@export var lod_full_dist: float = 50.0
@export var lod_half_dist: float = 100.0
@export var lod_billboard_dist: float = 250.0
@export var pool_bullets: int = 20
@export var pool_shells: int = 50
@export var pool_impact_decals: int = 30
@export var pool_damage_numbers: int = 20
@export var pool_particles: int = 20
@export var pool_minimap_icons: int = 20

static func get_tier_params(tier: int) -> Dictionary:
	match tier:
		QualityTier.ULTRA:
			return {
				"name": "Ultra",
				"target_fps": 60,
				"render_scale": 1.0,
				"texture_size": 2048,
				"msaa": Viewport.MSAA_2X,
				"soft_shadows": true,
				"max_particles": 400,
				"far_clip": 300.0,
				"max_draw_calls": 120,
				"max_tris": 200000,
				"tex_budget_mb": 180,
			}
		QualityTier.HIGH:
			return {
				"name": "High",
				"target_fps": 60,
				"render_scale": 0.95,
				"texture_size": 1024,
				"msaa": Viewport.MSAA_DISABLED,
				"soft_shadows": true,
				"max_particles": 300,
				"far_clip": 250.0,
				"max_draw_calls": 120,
				"max_tris": 200000,
				"tex_budget_mb": 180,
			}
		QualityTier.MEDIUM:
			return {
				"name": "Medium",
				"target_fps": 45,
				"render_scale": 0.85,
				"texture_size": 1024,
				"msaa": Viewport.MSAA_DISABLED,
				"soft_shadows": false,
				"max_particles": 200,
				"far_clip": 180.0,
				"max_draw_calls": 90,
				"max_tris": 120000,
				"tex_budget_mb": 110,
			}
		_:
			return {
				"name": "Low",
				"target_fps": 30,
				"render_scale": 0.75,
				"texture_size": 512,
				"msaa": Viewport.MSAA_DISABLED,
				"soft_shadows": false,
				"max_particles": 120,
				"far_clip": 120.0,
				"max_draw_calls": 60,
				"max_tris": 60000,
				"tex_budget_mb": 70,
			}

func export_to_json() -> String:
	var dict := {
		"target_frame_rate": target_frame_rate,
		"physics_ticks_per_second": physics_ticks_per_second,
		"network_send_hz": network_send_hz,
		"stand_height": stand_height,
		"crouch_height": crouch_height,
		"prone_height": prone_height,
		"door_height": door_height,
		"door_width": door_width,
		"step_height": step_height,
		"gravity": gravity,
		"air_drag": air_drag,
		"terminal_velocity": terminal_velocity,
		"forced_parachute_open_height": forced_parachute_open_height,
		"parachute_descent_speed": parachute_descent_speed,
		"zone_dps_per_stage": zone_dps_per_stage,
		"hear_gunshot": hear_gunshot,
		"hear_suppressed_gunshot": hear_suppressed_gunshot,
	}
	return JSON.stringify(dict, "\t")

static func load_runtime_config() -> GameConfig:
	var cfg := GameConfig.new()
	var path := "res://data/game_config.json"
	if FileAccess.file_exists(path):
		var file := FileAccess.open(path, FileAccess.READ)
		var parsed = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			for k in parsed.keys():
				if k in cfg:
					cfg.set(k, parsed[k])
	return cfg
