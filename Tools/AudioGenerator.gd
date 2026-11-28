@tool
extends EditorScript

const GUN_PROFILES := {
	"m416": {"duration": 0.40, "low_hz": 800.0, "high_hz": 2500.0, "transient_ms": 9.0, "tail_decay": 10.0, "metal_ring": 0.14, "punch_hz": 145.0, "gain_db": 0.0},
	"akm": {"duration": 0.48, "low_hz": 220.0, "high_hz": 3200.0, "transient_ms": 12.0, "tail_decay": 8.0, "metal_ring": 0.22, "punch_hz": 120.0, "gain_db": 2.0, "grit": 0.6},
	"scar_l": {"duration": 0.38, "low_hz": 500.0, "high_hz": 1800.0, "transient_ms": 7.0, "tail_decay": 11.0, "metal_ring": 0.08, "punch_hz": 135.0, "gain_db": -0.5},
	"m16a4": {"duration": 0.36, "low_hz": 900.0, "high_hz": 4000.0, "transient_ms": 11.0, "tail_decay": 12.0, "metal_ring": 0.18, "punch_hz": 160.0, "gain_db": 0.5},
	"aug": {"duration": 0.30, "low_hz": 850.0, "high_hz": 2400.0, "transient_ms": 8.0, "tail_decay": 14.0, "metal_ring": 0.06, "punch_hz": 150.0, "gain_db": -0.5},
	"groza": {"duration": 0.46, "low_hz": 150.0, "high_hz": 1200.0, "transient_ms": 10.0, "tail_decay": 8.5, "metal_ring": 0.12, "punch_hz": 95.0, "punch_gain": 0.65, "gain_db": 1.5},
	"ump45": {"duration": 0.28, "low_hz": 400.0, "high_hz": 1500.0, "transient_ms": 6.0, "tail_decay": 16.0, "metal_ring": 0.04, "punch_hz": 130.0, "gain_db": -2.5},
	"vector": {"duration": 0.25, "low_hz": 1800.0, "high_hz": 5000.0, "transient_ms": 5.0, "tail_decay": 20.0, "metal_ring": 0.05, "punch_hz": 190.0, "gain_db": -2.0},
	"uzi": {"duration": 0.25, "low_hz": 2000.0, "high_hz": 4800.0, "transient_ms": 5.0, "tail_decay": 22.0, "metal_ring": 0.03, "punch_hz": 210.0, "gain_db": -3.0},
	"tommy": {"duration": 0.34, "low_hz": 260.0, "high_hz": 1400.0, "transient_ms": 8.0, "tail_decay": 13.0, "metal_ring": 0.20, "punch_hz": 115.0, "gain_db": -1.0},
	"awm": {"duration": 0.88, "low_hz": 80.0, "high_hz": 1600.0, "transient_ms": 15.0, "tail_decay": 4.2, "metal_ring": 0.25, "punch_hz": 75.0, "punch_gain": 0.80, "gain_db": 3.0},
	"kar98k": {"duration": 0.62, "low_hz": 950.0, "high_hz": 3500.0, "transient_ms": 13.0, "tail_decay": 6.5, "metal_ring": 0.16, "punch_hz": 125.0, "gain_db": 1.5},
	"m24": {"duration": 0.72, "low_hz": 450.0, "high_hz": 2600.0, "transient_ms": 14.0, "tail_decay": 5.4, "metal_ring": 0.18, "punch_hz": 100.0, "gain_db": 2.0},
	"mini14": {"duration": 0.38, "low_hz": 1100.0, "high_hz": 3600.0, "transient_ms": 9.0, "tail_decay": 11.0, "metal_ring": 0.10, "punch_hz": 155.0, "gain_db": 0.0},
	"sks": {"duration": 0.48, "low_hz": 350.0, "high_hz": 2100.0, "transient_ms": 10.0, "tail_decay": 8.5, "metal_ring": 0.14, "punch_hz": 115.0, "gain_db": 0.8},
	"slr": {"duration": 0.50, "low_hz": 700.0, "high_hz": 3300.0, "transient_ms": 12.0, "tail_decay": 8.0, "metal_ring": 0.16, "punch_hz": 120.0, "gain_db": 1.2},
	"vss": {"duration": 0.26, "low_hz": 180.0, "high_hz": 750.0, "transient_ms": 3.0, "tail_decay": 19.0, "metal_ring": 0.02, "punch_hz": 110.0, "suppressed": true},
	"s686": {"duration": 0.60, "low_hz": 40.0, "high_hz": 6000.0, "transient_ms": 15.0, "tail_decay": 6.5, "metal_ring": 0.22, "punch_hz": 65.0, "punch_gain": 0.85, "gain_db": 2.5},
	"s12k": {"duration": 0.48, "low_hz": 60.0, "high_hz": 5200.0, "transient_ms": 14.0, "tail_decay": 8.0, "metal_ring": 0.18, "punch_hz": 75.0, "punch_gain": 0.75, "gain_db": 2.0},
	"p92": {"duration": 0.26, "low_hz": 1200.0, "high_hz": 3800.0, "transient_ms": 7.0, "tail_decay": 18.0, "metal_ring": 0.06, "punch_hz": 180.0, "gain_db": -2.0},
	"p18c": {"duration": 0.25, "low_hz": 1300.0, "high_hz": 4000.0, "transient_ms": 6.0, "tail_decay": 20.0, "metal_ring": 0.05, "punch_hz": 190.0, "gain_db": -2.5},
	"deagle": {"duration": 0.46, "low_hz": 250.0, "high_hz": 3200.0, "transient_ms": 13.0, "tail_decay": 8.5, "metal_ring": 0.20, "punch_hz": 95.0, "punch_gain": 0.60, "gain_db": 1.5},
}

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(AudioPaths.DIR_GENERATED))
	var count := 0

	for key in GUN_PROFILES.keys():
		var p: Dictionary = GUN_PROFILES[key]
		for v in range(1, 4):
			var wav := AudioSynthCore.build_wav(AudioSynthCore.synth_gunshot(p, key.hash() + v * 131))
			wav.save_to_file("%sgun_%s_%d.wav" % [AudioPaths.DIR_GENERATED, key, v])
			count += 1

	for sup_key in ["m416", "akm", "kar98k", "ump45"]:
		var sp: Dictionary = GUN_PROFILES[sup_key].duplicate()
		sp["suppressed"] = true
		for v in range(1, 4):
			var wav := AudioSynthCore.build_wav(AudioSynthCore.synth_gunshot(sp, sup_key.hash() + v * 997))
			wav.save_to_file("%sgun_%s_sup_%d.wav" % [AudioPaths.DIR_GENERATED, sup_key, v])
			count += 1

	# Bolts, Mechanics, Melee
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.26, 1800, 2600, 11)).save_to_file(AudioPaths.BOLT_AWM)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.22, 2200, 3100, 12)).save_to_file(AudioPaths.BOLT_KAR98K)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.24, 1950, 2800, 13)).save_to_file(AudioPaths.BOLT_M24)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.16, 2400, 3200, 14)).save_to_file(AudioPaths.MECH_DEAGLE_SLIDE)
	for v in range(1, 4):
		AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.65, 1120 + v * 35, 2240, 20 + v)).save_to_file("%smelee_pan_%d.wav" % [AudioPaths.DIR_GENERATED, v])
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.28, 1200, 1800, 31)).save_to_file(AudioPaths.CROSSBOW_DRAW)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.20, 900, 400, 32)).save_to_file(AudioPaths.CROSSBOW_FIRE)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.16, 260, 180, 33)).save_to_file(AudioPaths.CROSSBOW_HIT)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.22, 600, 350, 34)).save_to_file(AudioPaths.MELEE_SWING)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.15, 220, 140, 35)).save_to_file(AudioPaths.MELEE_HIT)

	# Reload & Common
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.18, 320, 220, 41)).save_to_file(AudioPaths.RELOAD_MAG_OUT)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.15, 500, 280, 42)).save_to_file(AudioPaths.RELOAD_MAG_DROP)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(1.20, 750, 950, 43), false, AudioStreamWAV.LOOP_FORWARD).save_to_file(AudioPaths.RELOAD_LOOP)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.20, 2100, 2900, 44)).save_to_file(AudioPaths.RELOAD_BOLT)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.12, 3200, 2800, 45)).save_to_file(AudioPaths.EMPTY_CHAMBER)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.22, 850, 1400, 46)).save_to_file(AudioPaths.WEAPON_SWITCH)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.10, 1900, 2200, 47)).save_to_file(AudioPaths.ADS_TOGGLE)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.10, 2400, 2600, 48)).save_to_file(AudioPaths.FIRE_MODE_SWITCH)

	# Footsteps
	for mat_name in ["grass", "concrete", "sand", "wood", "metal"]:
		for v in range(1, 4):
			AudioSynthCore.build_wav(AudioSynthCore.synth_footstep(mat_name, mat_name.hash() + v * 53)).save_to_file("%sstep_%s_%d.wav" % [AudioPaths.DIR_GENERATED, mat_name, v])

	# Combat / UI
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.20, 180, 120, 51)).save_to_file(AudioPaths.JUMP_LAND)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.16, 400, 320, 52)).save_to_file(AudioPaths.STANCE_CHANGE)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.32, 300, 200, 53)).save_to_file(AudioPaths.VAULT_CLIMB)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.24, 240, 150, 54)).save_to_file(AudioPaths.PLAYER_HURT)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.38, 160, 90, 55)).save_to_file(AudioPaths.PLAYER_KNOCKED)
	AudioSynthCore.build_wav(AudioSynthCore.synth_ui_tone(880.0, 0.25, true)).save_to_file(AudioPaths.KILL_CONFIRM)
	AudioSynthCore.build_wav(AudioSynthCore.synth_ui_tone(660.0, 0.14, false)).save_to_file(AudioPaths.ITEM_PICKUP)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.22, 520, 820, 56)).save_to_file(AudioPaths.ARMOR_EQUIP)
	AudioSynthCore.build_wav(AudioSynthCore.synth_mechanical(0.35, 700, 450, 57)).save_to_file(AudioPaths.MED_USE)
	AudioSynthCore.build_wav(AudioSynthCore.synth_gunshot({"duration": 0.85, "low_hz": 30.0, "high_hz": 1200.0, "tail_decay": 3.5, "punch_hz": 55.0, "punch_gain": 0.9}, 58)).save_to_file(AudioPaths.EXPLOSION_FRAG)

	AudioSynthCore.build_wav(AudioSynthCore.synth_ui_tone(1200.0, 0.08)).save_to_file(AudioPaths.UI_CLICK)
	AudioSynthCore.build_wav(AudioSynthCore.synth_ui_tone(960.0, 0.10)).save_to_file(AudioPaths.UI_TAB)
	AudioSynthCore.build_wav(AudioSynthCore.synth_ui_tone(640.0, 0.12)).save_to_file(AudioPaths.UI_PANEL)
	AudioSynthCore.build_wav(AudioSynthCore.synth_ui_tone(1500.0, 0.06)).save_to_file(AudioPaths.UI_TICK)
	AudioSynthCore.build_wav(AudioSynthCore.synth_ui_tone(780.0, 0.18, true)).save_to_file(AudioPaths.UI_TEAM)
	AudioSynthCore.build_wav(AudioSynthCore.synth_ui_tone(1046.5, 0.20, true)).save_to_file(AudioPaths.UI_CONFIRM)

	# BGM & Ambient (Stereo Seamless Loop)
	AudioSynthCore.build_wav(AudioSynthCore.synth_bgm_stereo(32.0, false), true, AudioStreamWAV.LOOP_FORWARD).save_to_file(AudioPaths.BGM_MENU)
	AudioSynthCore.build_wav(AudioSynthCore.synth_bgm_stereo(32.0, true), true, AudioStreamWAV.LOOP_FORWARD).save_to_file(AudioPaths.BGM_COMBAT)
	AudioSynthCore.build_wav(AudioSynthCore.synth_bgm_stereo(8.0, false), true, AudioStreamWAV.LOOP_FORWARD).save_to_file(AudioPaths.AMB_WIND)
	AudioSynthCore.build_wav(AudioSynthCore.synth_gunshot({"duration": 0.6, "low_hz": 200.0, "high_hz": 800.0, "tail_decay": 5.0, "suppressed": true}, 71)).save_to_file(AudioPaths.AMB_DISTANT_GUN)
	AudioSynthCore.build_wav(AudioSynthCore.synth_bgm_stereo(6.0, true), true, AudioStreamWAV.LOOP_FORWARD).save_to_file(AudioPaths.AMB_TOXIC_ZONE)
	AudioSynthCore.build_wav(AudioSynthCore.synth_bgm_stereo(6.0, false), true, AudioStreamWAV.LOOP_FORWARD).save_to_file(AudioPaths.AMB_PLANE_C130)

	print("[AudioGenerator] Generated all WAV assets in " + AudioPaths.DIR_GENERATED)
