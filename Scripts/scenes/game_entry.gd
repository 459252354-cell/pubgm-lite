extends Control

@onready var _quality_label: Label = $CenterPanel/VBox/QualityLabel
@onready var _settings_panel: Panel = $SettingsPanel
@onready var _master_slider: HSlider = $SettingsPanel/VBox/MasterSlider
@onready var _sfx_slider: HSlider = $SettingsPanel/VBox/SfxSlider
@onready var _bgm_slider: HSlider = $SettingsPanel/VBox/BgmSlider

var _scaler: QualityAutoScaler

func _ready() -> void:
	_scaler = QualityAutoScaler.new()
	add_child(_scaler)
	if has_node("/root/AudioManager"):
		var am := get_node("/root/AudioManager")
		am.play_bgm(0) # MENU BGM
		_master_slider.value = am.master_volume
		_sfx_slider.value = am.sfx_volume
		_bgm_slider.value = am.bgm_volume

func _process(_delta: float) -> void:
	var tier_name: String = str(GameConfig.get_tier_params(_scaler.current_tier)["name"])
	_quality_label.text = "画质档位: %s (FPS: %.0f) | 机型: %s" % [tier_name, _scaler.average_fps, OS.get_name()]

func _play_click() -> void:
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").play_2d(AudioPaths.UI_CLICK)

func _on_start_full_match_pressed() -> void:
	_play_click()
	get_tree().set_meta("quick_drop", false)
	get_tree().change_scene_to_file("res://island/scenes/erangel_match.tscn")

func _on_start_quick_drop_pressed() -> void:
	_play_click()
	get_tree().set_meta("quick_drop", true)
	get_tree().change_scene_to_file("res://island/scenes/erangel_match.tscn")

func _on_settings_pressed() -> void:
	_play_click()
	_settings_panel.visible = not _settings_panel.visible

func _on_volume_changed(_val: float) -> void:
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").apply_volumes(_master_slider.value, _sfx_slider.value, _bgm_slider.value, true)

func _on_dev_tools_pressed() -> void:
	_play_click()
	get_tree().change_scene_to_file("res://scenes/main_scene.tscn")
