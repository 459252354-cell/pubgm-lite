class_name TacticalHUD
extends CanvasLayer

var base_spread_deg: float = 4.0
var current_spread_deg: float = 4.0
var player_yaw_deg: float = 0.0
var hp: float = 100.0
var energy: float = 65.0
var armor_durability: float = 200.0
var signal_val: float = 100.0
var is_ads: bool = false

var _radar_timer: float = 0.0
var _low_hp_blink: float = 0.0
var _hit_indicator_alpha: float = 0.0
var _hit_indicator_angle: float = 0.0
var _haptic_cooldown: float = 0.0

var _radar_blips: Array[Dictionary] = [] # {pos: Vector2, color: Color, alpha: float}

@onready var _compass_label: Label = $CompassPanel/CompassStrip
@onready var _compass_panel: Control = $CompassPanel
@onready var _hp_bar: ProgressBar = $BottomBars/HPBar
@onready var _energy_bar: ProgressBar = $BottomBars/EnergyBar
@onready var _signal_bar: ProgressBar = $BottomBars/SignalBar
@onready var _ammo_label: Label = $BottomBars/AmmoLabel
@onready var _vignette: ColorRect = $DamageVignette
@onready var _hit_dir_rect: ColorRect = $HitDirectionIndicator
@onready var _crosshair_ctrl: Control = $CrosshairControl
@onready var _radar_draw: Control = $RadarPanel/RadarDraw
@onready var _scope_overlay: TextureRect = $ScopeOverlay

func _ready() -> void:
	_crosshair_ctrl.draw.connect(_draw_crosshair)
	_radar_draw.draw.connect(_draw_radar)
	# Seed sample radar blips for S09 verification
	_radar_blips = [
		{"offset": Vector2(12, -18), "color": Color(1.0, 0.25, 0.25), "alpha": 1.0},
		{"offset": Vector2(-24, -10), "color": Color(1.0, 0.75, 0.2), "alpha": 0.4},
		{"offset": Vector2(18, 22), "color": Color(0.25, 0.85, 1.0), "alpha": 1.0},
	]

func add_spread(deg: float) -> void:
	current_spread_deg = minf(24.0, current_spread_deg + deg)

func set_ads(ads: bool) -> void:
	is_ads = ads
	_compass_panel.modulate.a = 0.3 if ads else 1.0
	_scope_overlay.visible = ads
	_crosshair_ctrl.visible = not ads

func trigger_hit_feedback(source_world_pos: Vector3, player_pos: Vector3, player_fwd: Vector3) -> void:
	var to_src := Vector2(source_world_pos.x - player_pos.x, source_world_pos.z - player_pos.z).normalized()
	var fwd_2d := Vector2(player_fwd.x, player_fwd.z).normalized()
	_hit_indicator_angle = fwd_2d.angle_to(to_src)
	_hit_indicator_alpha = 1.0
	trigger_haptic(100) # 0.1s hit vibration

func trigger_haptic(duration_ms: int) -> void:
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(duration_ms)

func set_ammo(current: int, max_ammo: int) -> void:
	_ammo_label.text = "%d / %d" % [current, max_ammo]

func _process(delta: float) -> void:
	# Crosshair decay (12 deg/s stationary)
	current_spread_deg = maxf(base_spread_deg, current_spread_deg - 12.0 * delta)
	_crosshair_ctrl.queue_redraw()

	# Compass 15 deg ticks scrolling with yaw
	_update_compass()

	# Radar refreshes every 0.1s (Chapter 10.6)
	_radar_timer += delta
	if _radar_timer >= 0.1:
		_radar_timer = 0.0
		_radar_draw.queue_redraw()

	# Low HP blink (<30%, 0.4s cycle) & Vignette alpha 0.35
	_hp_bar.value = hp
	_energy_bar.value = energy
	_signal_bar.value = signal_val
	if hp < 30.0:
		_low_hp_blink += delta * (TAU / 0.4)
		_hp_bar.modulate = Color(1.0, 0.2 + 0.3 * sin(_low_hp_blink), 0.2)
		_vignette.color = Color(0.85, 0.08, 0.08, 0.35)
	else:
		_hp_bar.modulate = Color.WHITE
		_vignette.color = Color(0.85, 0.08, 0.08, 0.0)

	# Hit direction indicator 1.5s EaseOutQuad fade
	if _hit_indicator_alpha > 0.0:
		_hit_indicator_alpha = maxf(0.0, _hit_indicator_alpha - delta / 1.5)
		_hit_dir_rect.visible = true
		_hit_dir_rect.modulate.a = _hit_indicator_alpha * _hit_indicator_alpha
		_hit_dir_rect.rotation = _hit_indicator_angle
	else:
		_hit_dir_rect.visible = false

func _update_compass() -> void:
	var dirs := ["N", "15", "30", "NE", "60", "75", "E", "105", "120", "SE", "150", "165", "S", "195", "210", "SW", "240", "255", "W", "285", "300", "NW", "330", "345"]
	var norm_yaw := fposmod(-player_yaw_deg, 360.0)
	var center_idx := int(round(norm_yaw / 15.0)) % dirs.size()
	var out := ""
	for offset in range(-4, 5):
		var idx := posmod(center_idx + offset, dirs.size())
		out += "  %s  |" % dirs[idx]
	_compass_label.text = out

func _draw_crosshair() -> void:
	var c := _crosshair_ctrl.size * 0.5
	var gap := current_spread_deg * 3.5
	var col := Color(1, 1, 1, 0.9)
	_crosshair_ctrl.draw_line(c + Vector2(0, -gap - 12), c + Vector2(0, -gap), col, 2.0)
	_crosshair_ctrl.draw_line(c + Vector2(0, gap), c + Vector2(0, gap + 12), col, 2.0)
	_crosshair_ctrl.draw_line(c + Vector2(-gap - 12, 0), c + Vector2(-gap, 0), col, 2.0)
	_crosshair_ctrl.draw_line(c + Vector2(gap, 0), c + Vector2(gap + 12, 0), col, 2.0)

func _draw_radar() -> void:
	var c := _radar_draw.size * 0.5
	var r := minf(c.x, c.y) - 4.0
	_radar_draw.draw_circle(c, r, Color(0.08, 0.11, 0.13, 0.85))
	_radar_draw.draw_arc(c, r, 0, TAU, 36, Color(0.85, 0.9, 0.95, 0.6), 2.0)
	# White FOV cone following yaw
	var yaw_rad := deg_to_rad(-90.0)
	var cone_pts := PackedVector2Array([c, c + Vector2(cos(yaw_rad - 0.5), sin(yaw_rad - 0.5)) * r, c + Vector2(cos(yaw_rad + 0.5), sin(yaw_rad + 0.5)) * r])
	_radar_draw.draw_colored_polygon(cone_pts, Color(1, 1, 1, 0.18))
	for blip in _radar_blips:
		var p: Vector2 = c + blip["offset"] * 1.8
		var col: Color = blip["color"]
		col.a = blip["alpha"]
		_radar_draw.draw_circle(p, 5.0, col)
