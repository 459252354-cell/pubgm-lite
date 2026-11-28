class_name QualityAutoScaler
extends Node

var config: GameConfig
var current_tier: int = GameConfig.QualityTier.MEDIUM
var current_render_scale: float = 0.85
var average_fps: float = 60.0
var device_summary: String = ""

var _benchmark_done: bool = false
var _low_fps_timer: float = 0.0
var _high_fps_timer: float = 0.0
var _bench_multimesh: MultiMeshInstance3D

const CFG_PATH := "user://quality_config.cfg"

@onready var _status_label: Label = get_node_or_null("../HUD/StatusLabel")

func _ready() -> void:
	config = GameConfig.load_runtime_config()
	Engine.max_fps = config.target_frame_rate
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.physics_ticks_per_second = config.physics_ticks_per_second

	var mem_info := OS.get_memory_info()
	var physical_mb := int(mem_info.get("physical", 4096 * 1048576) / 1048576)
	var budget_mb := mini(1228, int(physical_mb * 0.18))
	var screen_size := DisplayServer.screen_get_size()
	var refresh := DisplayServer.screen_get_refresh_rate()
	device_summary = "%s | GPU: %s | RAM: %dMB (Budget %dMB) | %dx%d@%.0fHz" % [
		OS.get_name(), RenderingServer.get_video_adapter_name(), physical_mb, budget_mb, screen_size.x, screen_size.y, refresh
	]

	var cfg_file := ConfigFile.new()
	if cfg_file.load(CFG_PATH) == OK and cfg_file.has_section_key("quality", "tier"):
		apply_tier(int(cfg_file.get_value("quality", "tier")))
		_benchmark_done = true
	else:
		_run_startup_benchmark()

func redetect_quality() -> void:
	_benchmark_done = false
	_run_startup_benchmark()

func _run_startup_benchmark() -> void:
	var box_mesh := MeshBuilder.new().add_box(0.8, 0.8, 0.8, 12).to_mesh("SM_Bench_Cube", false)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = box_mesh
	mm.instance_count = 200
	for i in range(200):
		var pos := Vector3((i % 20) * 1.5 - 15.0, (i / 20) * 1.5, -20.0)
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, pos))

	_bench_multimesh = MultiMeshInstance3D.new()
	_bench_multimesh.multimesh = mm
	add_child(_bench_multimesh)

	var elapsed := 0.0
	var frames := 0
	var total_dt := 0.0
	while elapsed < 2.0:
		await get_tree().process_frame
		var dt := get_process_delta_time()
		elapsed += dt
		total_dt += dt
		frames += 1

	var avg_ms := (total_dt / maxf(1.0, float(frames))) * 1000.0
	var mem_mb := int(OS.get_memory_info().get("physical", 4096 * 1048576) / 1048576)

	var chosen := GameConfig.QualityTier.LOW
	if avg_ms <= 16.8 and mem_mb >= 6000:
		chosen = GameConfig.QualityTier.ULTRA
	elif avg_ms <= 19.5 and mem_mb >= 4000:
		chosen = GameConfig.QualityTier.HIGH
	elif avg_ms <= 26.0 and mem_mb >= 2500:
		chosen = GameConfig.QualityTier.MEDIUM

	apply_tier(chosen)
	var cfg_file := ConfigFile.new()
	cfg_file.set_value("quality", "tier", chosen)
	cfg_file.save(CFG_PATH)

	_bench_multimesh.queue_free()
	_benchmark_done = true

func apply_tier(tier: int) -> void:
	current_tier = tier
	var p := GameConfig.get_tier_params(tier)
	Engine.max_fps = p["target_fps"]
	current_render_scale = p["render_scale"]
	var vp := get_viewport()
	vp.scaling_3d_scale = current_render_scale
	vp.msaa_3d = p["msaa"]
	var cam := vp.get_camera_3d()
	if cam != null:
		cam.far = p["far_clip"]

func _process(delta: float) -> void:
	average_fps = Performance.get_monitor(Performance.TIME_FPS)
	if _status_label != null:
		var draw_calls := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		var tier_name: String = GameConfig.get_tier_params(current_tier)["name"]
		_status_label.text = "FPS: %.1f | DrawCalls: %d | Tier: %s | Scale: %.2f\n%s" % [
			average_fps, draw_calls, tier_name, current_render_scale, device_summary
		]

	if not _benchmark_done:
		return

	var frame_ms := delta * 1000.0
	var max_scale: float = GameConfig.get_tier_params(current_tier)["render_scale"]
	if frame_ms > 20.0:
		_low_fps_timer += delta
		_high_fps_timer = 0.0
		if _low_fps_timer >= 3.0:
			current_render_scale = maxf(0.65, current_render_scale - 0.05)
			get_viewport().scaling_3d_scale = current_render_scale
			_low_fps_timer = 0.0
	elif frame_ms < 14.0:
		_high_fps_timer += delta
		_low_fps_timer = 0.0
		if _high_fps_timer >= 5.0:
			current_render_scale = minf(max_scale, current_render_scale + 0.05)
			get_viewport().scaling_3d_scale = current_render_scale
			_high_fps_timer = 0.0
	else:
		_low_fps_timer = 0.0
		_high_fps_timer = 0.0
