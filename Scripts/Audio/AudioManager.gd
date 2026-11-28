extends Node

enum BGMState { MENU, LOBBY, COMBAT, ELIMINATED }

# Configurable constants (Sections 6 & 7)
const DEBUG_AUDIO_LOG: bool = false
const THROTTLE_MS: int = 80
const DIST_NEAR: float = 10.0
const DIST_MID: float = 50.0
const SPEED_OF_SOUND: float = 340.0
const ENABLE_SPEED_OF_SOUND_DELAY: bool = true
const DUCKING_DB: float = -4.5
const CROSSFADE_DURATION: float = 1.5
const SETTINGS_PATH := "user://settings.cfg"

const POOL_2D_SIZE := 12
const POOL_3D_SIZE := 24

var master_volume: float = 1.0
var sfx_volume: float = 1.0
var bgm_volume: float = 0.8
var audio_enabled: bool = true

var _pool_2d: Array[AudioStreamPlayer] = []
var _pool_3d: Array[AudioStreamPlayer3D] = []
var _bgm_a: AudioStreamPlayer
var _bgm_b: AudioStreamPlayer
var _bgm_using_a: bool = true
var _bgm_state: int = -1

var _cache: Dictionary = {}
var _last_play_ms: Dictionary = {}
var _duck_timer: float = 0.0
var _sfx_lpf: AudioEffectLowPassFilter

func _ready() -> void:
	_setup_buses()
	_setup_pools()
	load_settings()

func _setup_buses() -> void:
	for b_name in ["SFX", "BGM"]:
		if AudioServer.get_bus_index(b_name) == -1:
			var idx := AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, b_name)

	var sfx_idx := AudioServer.get_bus_index("SFX")
	if AudioServer.get_bus_effect_count(sfx_idx) == 0:
		_sfx_lpf = AudioEffectLowPassFilter.new()
		_sfx_lpf.cutoff_hz = 18000.0
		AudioServer.add_bus_effect(sfx_idx, _sfx_lpf)
	else:
		_sfx_lpf = AudioServer.get_bus_effect(sfx_idx, 0) as AudioEffectLowPassFilter

	var bgm_idx := AudioServer.get_bus_index("BGM")
	if AudioServer.get_bus_effect_count(bgm_idx) == 0:
		var rev := AudioEffectReverb.new()
		rev.room_size = 0.45
		rev.wet = 0.22
		AudioServer.add_bus_effect(bgm_idx, rev)

func _setup_pools() -> void:
	for _i in range(POOL_2D_SIZE):
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_pool_2d.append(p)
	for _i in range(POOL_3D_SIZE):
		var p3 := AudioStreamPlayer3D.new()
		p3.bus = "SFX"
		p3.unit_size = 2.0
		p3.max_distance = 300.0
		p3.attenuation_model = AudioStreamPlayer3D.ATTENUATION_LOGARITHMIC
		add_child(p3)
		_pool_3d.append(p3)
	_bgm_a = AudioStreamPlayer.new(); _bgm_a.bus = "BGM"; add_child(_bgm_a)
	_bgm_b = AudioStreamPlayer.new(); _bgm_b.bus = "BGM"; add_child(_bgm_b)

func _get_stream(path: String) -> AudioStream:
	if _cache.has(path):
		return _cache[path]
	if ResourceLoader.exists(path):
		var loaded := load(path)
		if loaded != null:
			_cache[path] = loaded
			return loaded
	# Runtime fallback: synthesize WAV in memory so game never errors or goes silent
	var fallback := AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.18, 900.0, 450.0, path.hash()))
	_cache[path] = fallback
	return fallback

func play_2d(path: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if not audio_enabled or _is_throttled(path):
		return
	for idx in range(_pool_2d.size()):
		var p := _pool_2d[idx]
		if not p.playing:
			p.stream = _get_stream(path)
			p.volume_db = volume_db
			p.pitch_scale = pitch
			p.play()
			if DEBUG_AUDIO_LOG:
				print("[Audio2D] %s | Player#%d" % [path, idx])
			return

func play_gunshot_3d(variants: Array, world_pos: Vector3, listener_pos: Vector3) -> void:
	if not audio_enabled or variants.is_empty():
		return
	var v_idx := randi() % variants.size()
	var path: String = variants[v_idx]
	if _is_throttled(path):
		return

	var dist := world_pos.distance_to(listener_pos)
	var delay := (dist / SPEED_OF_SOUND) if (ENABLE_SPEED_OF_SOUND_DELAY and dist > DIST_MID) else 0.0
	var vol_offset := randf_range(-1.0, 1.0)
	var pitch := randf_range(0.95, 1.05)

	if _sfx_lpf != null:
		if dist <= DIST_NEAR: _sfx_lpf.cutoff_hz = 18000.0
		elif dist <= DIST_MID: _sfx_lpf.cutoff_hz = lerpf(18000.0, 4000.0, (dist - DIST_NEAR) / (DIST_MID - DIST_NEAR))
		else: _sfx_lpf.cutoff_hz = 800.0

	_trigger_ducking()

	var play_fn := func():
		for idx in range(_pool_3d.size()):
			var p3 := _pool_3d[idx]
			if not p3.playing:
				p3.stream = _get_stream(path)
				p3.global_position = world_pos
				p3.volume_db = vol_offset
				p3.pitch_scale = pitch
				p3.play()
				if DEBUG_AUDIO_LOG:
					print("[Audio3D] %s (var %d) | Player#%d | Pos: %s | Dist: %.1fm" % [path, v_idx + 1, idx, str(world_pos), dist])
				return

	if delay > 0.01:
		get_tree().create_timer(delay).timeout.connect(play_fn)
	else:
		play_fn.call()

func play_bgm(state: int) -> void:
	if state == _bgm_state:
		return
	_bgm_state = state
	var path := AudioPaths.BGM_COMBAT if state == BGMState.COMBAT else AudioPaths.BGM_MENU
	var incoming := _bgm_b if _bgm_using_a else _bgm_a
	var outgoing := _bgm_a if _bgm_using_a else _bgm_b
	_bgm_using_a = not _bgm_using_a

	incoming.stream = _get_stream(path)
	incoming.volume_db = -40.0
	incoming.play()
	var tw := create_tween()
	tw.tween_property(incoming, "volume_db", 0.0, CROSSFADE_DURATION)
	if outgoing.playing:
		tw.parallel().tween_property(outgoing, "volume_db", -40.0, CROSSFADE_DURATION)
		tw.tween_callback(outgoing.stop)

func _trigger_ducking() -> void:
	_duck_timer = 1.2
	var bgm_idx := AudioServer.get_bus_index("BGM")
	AudioServer.set_bus_volume_db(bgm_idx, linear_to_db(maxf(0.001, bgm_volume)) + DUCKING_DB)

func _process(delta: float) -> void:
	if _duck_timer > 0.0:
		_duck_timer -= delta
		if _duck_timer <= 0.0:
			var bgm_idx := AudioServer.get_bus_index("BGM")
			AudioServer.set_bus_volume_db(bgm_idx, linear_to_db(maxf(0.001, bgm_volume)))

func _is_throttled(key: String) -> bool:
	var now := Time.get_ticks_msec()
	var prev: int = _last_play_ms.get(key, -9999)
	if now - prev < THROTTLE_MS:
		return true
	_last_play_ms[key] = now
	return false

func apply_volumes(master_v: float, sfx_v: float, bgm_v: float, enabled: bool) -> void:
	master_volume = clampf(master_v, 0.0, 1.0)
	sfx_volume = clampf(sfx_v, 0.0, 1.0)
	bgm_volume = clampf(bgm_v, 0.0, 1.0)
	audio_enabled = enabled
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(maxf(0.0001, master_volume if enabled else 0.0001)))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(maxf(0.0001, sfx_volume)))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("BGM"), linear_to_db(maxf(0.0001, bgm_volume)))
	save_settings()

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", master_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("audio", "bgm", bgm_volume)
	cfg.set_value("audio", "enabled", audio_enabled)
	cfg.save(SETTINGS_PATH)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		apply_volumes(
			cfg.get_value("audio", "master", 1.0),
			cfg.get_value("audio", "sfx", 1.0),
			cfg.get_value("audio", "bgm", 0.8),
			cfg.get_value("audio", "enabled", true)
		)
