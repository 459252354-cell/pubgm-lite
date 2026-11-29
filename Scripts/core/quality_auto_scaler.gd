class_name QualityAutoScaler
extends Node

var config: GameConfig
var current_tier: int = GameConfig.QualityTier.ULTRA
var current_render_scale: float = 1.0
var average_fps: float = 60.0
var device_summary: String = ""

const CFG_PATH := "user://quality_config.cfg"
@onready var _status_label: Label = get_node_or_null("../HUD/StatusLabel")

func _ready() -> void:
	config = GameConfig.load_runtime_config()
	Engine.max_fps = 60
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.physics_ticks_per_second = 50

	var mem_info := OS.get_memory_info()
	var physical_mb := int(mem_info.get("physical", 4096 * 1048576) / 1048576)
	var screen_size := DisplayServer.screen_get_size()
	device_summary = "%s | GPU: %s | RAM: %dMB | %dx%d" % [
		OS.get_name(), RenderingServer.get_video_adapter_name(), physical_mb, screen_size.x, screen_size.y
	]

	var cfg_file := ConfigFile.new()
	if cfg_file.load(CFG_PATH) == OK and cfg_file.has_section_key("quality", "tier"):
		apply_tier(int(cfg_file.get_value("quality", "tier")))
	else:
		# Default to ULTRA (Highest Quality) per user requirement
		apply_tier(GameConfig.QualityTier.ULTRA)

func redetect_quality() -> void:
	apply_tier(GameConfig.QualityTier.ULTRA)

func apply_tier(tier: int) -> void:
	current_tier = tier
	var p := GameConfig.get_tier_params(tier)
	Engine.max_fps = p["target_fps"]
	current_render_scale = p["render_scale"]
	var vp := get_viewport()
	if vp != null:
		vp.scaling_3d_scale = current_render_scale
		vp.msaa_3d = p["msaa"]
		var cam := vp.get_camera_3d()
		if cam != null:
			cam.far = maxf(450.0, float(p["far_clip"]))

func _process(_delta: float) -> void:
	average_fps = Performance.get_monitor(Performance.TIME_FPS)
	if _status_label != null:
		var draw_calls := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		var tier_name: String = str(GameConfig.get_tier_params(current_tier)["name"])
		_status_label.text = "FPS: %.1f | DrawCalls: %d | Tier: %s | Scale: %.2f\n%s" % [
			average_fps, draw_calls, tier_name, current_render_scale, device_summary
		]
