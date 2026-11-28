class_name TouchInputController
extends Control

signal move_vector_changed(vec: Vector2, is_sprinting: bool)
signal look_delta(delta: Vector2)

@export var look_sensitivity: float = 0.15
@export var ads_sensitivity: float = 0.08
@export var gyro_enabled: bool = true
@export var gyro_smooth: float = 0.3

var is_ads: bool = false
var _joy_finger: int = -1
var _joy_origin: Vector2 = Vector2.ZERO
var _joy_current: Vector2 = Vector2.ZERO
var _joy_radius: float = 90.0
var _joy_vec: Vector2 = Vector2.ZERO

var _look_finger: int = -1
var _look_drag_time: float = 0.0
var _gyro_filtered: Vector3 = Vector3.ZERO
var _gyro_bias: Vector3 = Vector3.ZERO
var _gyro_still_timer: float = 0.0

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		var half_w := get_viewport_rect().size.x * 0.5
		if t.pressed:
			if t.position.x < half_w and _joy_finger == -1:
				_joy_finger = t.index
				_joy_origin = t.position
				_joy_current = t.position
				queue_redraw()
			elif t.position.x >= half_w and _look_finger == -1:
				_look_finger = t.index
				_look_drag_time = 0.0
		else:
			if t.index == _joy_finger:
				_joy_finger = -1
				_joy_vec = Vector2.ZERO
				move_vector_changed.emit(Vector2.ZERO, false)
				queue_redraw()
			elif t.index == _look_finger:
				_look_finger = -1

	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if d.index == _joy_finger:
			_joy_current = d.position
			var delta := _joy_current - _joy_origin
			var len_norm := clampf(delta.length() / _joy_radius, 0.0, 1.0)
			if len_norm < 0.15:
				_joy_vec = Vector2.ZERO
			else:
				_joy_vec = delta.normalized() * len_norm
			var is_sprint := len_norm >= 0.95
			move_vector_changed.emit(_joy_vec, is_sprint)
			queue_redraw()
		elif d.index == _look_finger:
			_look_drag_time += 0.016
			var accel := lerpf(0.6, 1.0, clampf(_look_drag_time / 0.2, 0.0, 1.0))
			var sens := ads_sensitivity if is_ads else look_sensitivity
			look_delta.emit(d.relative * sens * accel)

func _process(delta: float) -> void:
	if _joy_finger == -1 and _joy_vec.length_squared() > 0.001:
		_joy_vec = _joy_vec.lerp(Vector2.ZERO, minf(1.0, delta * 15.0))
		move_vector_changed.emit(_joy_vec, false)

	if gyro_enabled:
		var raw_gyro := Input.get_gyroscope()
		if raw_gyro.length() < 0.02:
			_gyro_still_timer += delta
			if _gyro_still_timer >= 3.0:
				_gyro_bias = _gyro_bias.lerp(raw_gyro, 0.1)
		else:
			_gyro_still_timer = 0.0
		_gyro_filtered = _gyro_filtered.lerp(raw_gyro - _gyro_bias, gyro_smooth)
		var g_mult := 1.5 if is_ads else 0.5
		if _gyro_filtered.length() > 0.001:
			look_delta.emit(Vector2(-_gyro_filtered.y, -_gyro_filtered.x) * g_mult * delta * 57.2958)

func _draw() -> void:
	if _joy_finger != -1:
		draw_circle(_joy_origin, _joy_radius, Color(1, 1, 1, 0.14))
		draw_arc(_joy_origin, _joy_radius, 0, TAU, 32, Color(1, 1, 1, 0.45), 2.0)
		var knob := _joy_origin + (_joy_current - _joy_origin).limit_length(_joy_radius)
		draw_circle(knob, 28.0, Color(1, 1, 1, 0.55))
