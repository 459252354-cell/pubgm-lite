extends Node3D

var _scaler: QualityAutoScaler
var _fps_history: PackedFloat32Array = PackedFloat32Array()
var _elapsed: float = 0.0
var _cubes: MultiMeshInstance3D

@onready var _panel_label: Label = $HUD/PanelLabel

func _ready() -> void:
	_scaler = QualityAutoScaler.new()
	add_child(_scaler)

	# Stress test scene (~100k tris) to verify sustained frame rate & DrawCalls
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = MeshBuilder.new().add_box(1.0, 1.0, 1.0, 8).to_mesh("SM_S13_StressCube", false)
	mm.instance_count = 150
	for i in range(150):
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3((i % 15) * 2.2 - 15.0, 1.0, -(i / 15) * 2.2)))
	_cubes = MultiMeshInstance3D.new()
	_cubes.multimesh = mm
	add_child(_cubes)

func _process(delta: float) -> void:
	_elapsed += delta
	var fps := Performance.get_monitor(Performance.TIME_FPS)
	if fps > 0.0:
		_fps_history.append(fps)
		if _fps_history.size() > 300:
			_fps_history.remove_at(0)

	var one_percent_low := _compute_1_percent_low()
	var draw_calls := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var mem_mb := Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
	var tier_name: String = GameConfig.get_tier_params(_scaler.current_tier)["name"]

	_panel_label.text = "S13 60帧性能验收面板 (运行 %.1fs / 300s)\nFPS: %.1f | 1%% Low: %.1f | DrawCalls: %d | 内存: %.1f MB\n画质档位: %s | 缩放: %.2f\n%s" % [
		_elapsed, fps, one_percent_low, draw_calls, mem_mb, tier_name, _scaler.current_render_scale, _scaler.device_summary
	]

func _compute_1_percent_low() -> float:
	if _fps_history.is_empty(): return 0.0
	var sorted := Array(_fps_history)
	sorted.sort()
	return sorted[maxi(0, int(sorted.size() * 0.01))]

func _on_screenshot_pressed() -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png("user://s13_check.png")
	print("[S13 Screenshot] Saved user://s13_check.png")
