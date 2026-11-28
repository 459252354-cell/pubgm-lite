class_name AudioSynthCore
extends RefCounted

const SAMPLE_RATE := 44100
const PEAK_NORM := 0.891 # ~ -1 dBFS

static func build_wav(samples: PackedFloat32Array, stereo: bool = false, loop_mode: int = AudioStreamWAV.LOOP_DISABLED) -> AudioStreamWAV:
	var normalized := _normalize_peak(samples, PEAK_NORM)
	var pcm := PackedByteArray()
	pcm.resize(normalized.size() * 2)
	for i in range(normalized.size()):
		var v := clampi(int(round(normalized[i] * 32767.0)), -32768, 32767)
		pcm.encode_s16(i * 2, v)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = stereo
	wav.loop_mode = loop_mode
	if loop_mode != AudioStreamWAV.LOOP_DISABLED:
		wav.loop_begin = 0
		wav.loop_end = normalized.size() / (2 if stereo else 1)
	wav.data = pcm
	return wav

static func _normalize_peak(buf: PackedFloat32Array, target: float) -> PackedFloat32Array:
	var peak := 0.0001
	for s in buf:
		var a := absf(s)
		if a > peak:
			peak = a
	var scale := target / peak
	var out := PackedFloat32Array()
	out.resize(buf.size())
	for i in range(buf.size()):
		out[i] = clampf(buf[i] * scale, -1.0, 1.0)
	return out

static func _bandpass_filter(buf: PackedFloat32Array, low_hz: float, high_hz: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(buf.size())
	var dt := 1.0 / float(SAMPLE_RATE)
	var rc_hp := 1.0 / (TAU * maxf(20.0, low_hz))
	var alpha_hp := rc_hp / (rc_hp + dt)
	var rc_lp := 1.0 / (TAU * minf(18000.0, high_hz))
	var alpha_lp := dt / (rc_lp + dt)

	var prev_in := 0.0
	var hp_out := 0.0
	var lp_out := 0.0
	for i in range(buf.size()):
		var x := buf[i]
		hp_out = alpha_hp * (hp_out + x - prev_in)
		prev_in = x
		lp_out = lp_out + alpha_lp * (hp_out - lp_out)
		out[i] = lp_out
	return out

static func synth_gunshot(params: Dictionary, seed_val: int) -> PackedFloat32Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var dur: float = params.get("duration", 0.42)
	var n := int(dur * SAMPLE_RATE)
	var low_hz: float = params.get("low_hz", 800.0)
	var high_hz: float = params.get("high_hz", 2500.0)
	var transient_ms: float = params.get("transient_ms", 10.0)
	var tail_decay: float = params.get("tail_decay", 9.0)
	var metal_ring: float = params.get("metal_ring", 0.12)
	var punch_hz: float = params.get("punch_hz", 140.0)
	var punch_gain: float = params.get("punch_gain", 0.35)
	var gain_db: float = params.get("gain_db", 0.0)
	var grit: float = params.get("grit", 0.0)
	var suppressed: bool = params.get("suppressed", false)

	if suppressed:
		high_hz = minf(high_hz, 1200.0)
		transient_ms *= 0.25
		tail_decay *= 1.65
		metal_ring *= 0.25
		gain_db -= 7.0

	var raw_noise := PackedFloat32Array()
	raw_noise.resize(n)
	for i in range(n):
		raw_noise[i] = rng.randf_range(-1.0, 1.0)

	var body := _bandpass_filter(raw_noise, low_hz, high_hz)
	var out := PackedFloat32Array()
	out.resize(n)
	var t_samples := int((transient_ms / 1000.0) * SAMPLE_RATE)
	var lin_gain := db_to_linear(gain_db)

	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var trans := (raw_noise[i] * (1.0 - float(i) / maxf(1.0, float(t_samples)))) if i < t_samples else 0.0
		var punch := sin(TAU * punch_hz * exp(-t * 18.0) * t) * exp(-t * 22.0) * punch_gain
		var env_body := exp(-t * (tail_decay * 1.35))
		var env_tail := exp(-t * tail_decay)
		var ring := sin(TAU * 1450.0 * t) * exp(-t * (tail_decay * 1.2)) * metal_ring
		var s := (trans * (0.3 if suppressed else 0.95) + body[i] * env_body * 1.2 + punch + ring * env_tail)
		if grit > 0.0:
			s = tanh(s * (1.0 + grit * 2.5))
		out[i] = s * exp(-t * 2.5) * lin_gain
	return out

static func synth_mechanical(dur: float, freq_a: float, freq_b: float, seed_val: int) -> PackedFloat32Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var click1 := sin(TAU * freq_a * t) * exp(-t * 45.0)
		var click2 := sin(TAU * freq_b * t) * exp(-maxf(0.0, t - dur * 0.38) * 40.0) if t > dur * 0.38 else 0.0
		var scrape := rng.randf_range(-0.25, 0.25) * exp(-t * 24.0)
		out[i] = click1 + click2 + scrape
	return out

static func synth_footstep(material: String, seed_val: int) -> PackedFloat32Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var n := int(0.18 * SAMPLE_RATE)
	var noise := PackedFloat32Array()
	noise.resize(n)
	for i in range(n):
		noise[i] = rng.randf_range(-1.0, 1.0)
	var low := 200.0; var high := 1600.0; var decay := 24.0; var ring_f := 0.0
	match material:
		"grass": low = 500.0; high = 2600.0; decay = 22.0
		"concrete": low = 300.0; high = 3800.0; decay = 36.0
		"sand": low = 900.0; high = 4200.0; decay = 18.0
		"wood": low = 120.0; high = 950.0; decay = 28.0; ring_f = 185.0
		"metal": low = 600.0; high = 5200.0; decay = 16.0; ring_f = 1120.0
	var filt := _bandpass_filter(noise, low, high)
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var thud := sin(TAU * ring_f * t) * 0.35 if ring_f > 0.0 else 0.0
		filt[i] = (filt[i] + thud) * exp(-t * decay)
	return filt

static func synth_ui_tone(freq: float, dur: float, arpeggio: bool = false) -> PackedFloat32Array:
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var f := freq * (1.5 if (arpeggio and t > dur * 0.45) else 1.0)
		out[i] = sin(TAU * f * t) * exp(-t * (10.0 / dur))
	return out

static func synth_bgm_stereo(dur: float, combat_mode: bool) -> PackedFloat32Array:
	var frames := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(frames * 2)
	var chord_roots := [110.0, 130.81, 98.0, 123.47] if combat_mode else [130.81, 164.81, 146.83, 196.0]
	var step_dur := 0.25 if combat_mode else 1.0
	for i in range(frames):
		var t := float(i) / float(SAMPLE_RATE)
		var chord_idx := int(t / 4.0) % chord_roots.size()
		var root: float = float(chord_roots[chord_idx])
		var step_t := fmod(t, step_dur)
		var arp_mults := [1.0, 1.25, 1.5, 2.0]
		var arp_mult: float = float(arp_mults[int(t / step_dur) % 4])
		var pad := (sin(TAU * root * t) + 0.5 * sin(TAU * root * 1.5 * t)) * 0.35
		var arp := sin(TAU * root * arp_mult * t) * exp(-step_t * (9.0 if combat_mode else 3.5)) * 0.4
		# Seamless fade at 0.05s boundaries
		var edge := minf(1.0, minf(t / 0.05, (dur - t) / 0.05))
		var s := (pad + arp) * edge
		out[i * 2] = s
		out[i * 2 + 1] = s * 0.96
	return out
