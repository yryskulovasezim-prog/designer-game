class_name OrbitCamera
extends Camera3D

## Orbit / zoom camera with smooth transitions between the house view and a
## focused room.

var target := Vector3.ZERO
var yaw := deg_to_rad(30.0)
var pitch := deg_to_rad(48.0)
var distance := 26.0

var min_pitch := deg_to_rad(12.0)
var max_pitch := deg_to_rad(85.0)
var min_dist := 5.0
var max_dist := 80.0
var orbit_speed := 0.008
var zoom_speed := 2.0
var pan_scale := 0.0016
var smooth := 6.0
var in_place := false
var base_fov := 75.0
var _t_fov := 75.0

var _t_target := Vector3.ZERO
var _t_yaw := deg_to_rad(30.0)
var _t_pitch := deg_to_rad(48.0)
var _t_distance := 26.0
var _started := false

func _ready() -> void:
	near = 0.03

func set_limits(p_min: float, p_max: float, d_min: float, d_max: float) -> void:
	min_pitch = p_min
	max_pitch = p_max
	min_dist = d_min
	max_dist = d_max

func orbit(dx: float, dy: float) -> void:
	_t_yaw -= dx * orbit_speed
	_t_pitch = clampf(_t_pitch + dy * orbit_speed, min_pitch, max_pitch)

func zoom(amount: float) -> void:
	if in_place:
		_t_fov = clampf(_t_fov - amount * 5.0, 26.0, 88.0)
	else:
		_t_distance = clampf(_t_distance - amount * zoom_speed, min_dist, max_dist)

## Stand-inside mode: the camera rotates ON THE SPOT at its target instead of
## orbiting around it, so the player can simply turn around inside the room.
func set_in_place(on: bool) -> void:
	in_place = on
	if not on:
		_t_fov = base_fov

func turn(dyaw: float, dpitch: float) -> void:
	_t_yaw += dyaw
	_t_pitch = clampf(_t_pitch + dpitch, min_pitch, max_pitch)

func pan(dx: float, dy: float) -> void:
	var right := Vector3(cos(yaw), 0, -sin(yaw))
	var fwd := Vector3(sin(yaw), 0, cos(yaw))
	var sc := pan_scale if in_place else distance * pan_scale
	_t_target += (-right * dx + fwd * dy) * sc

func set_view(pos: Vector3, y: float, p: float, d: float, instant := false) -> void:
	_t_target = pos
	_t_yaw = y
	_t_pitch = clampf(p, min_pitch, max_pitch)
	_t_distance = clampf(d, min_dist, max_dist)
	if instant or not _started:
		target = _t_target
		yaw = _t_yaw
		pitch = _t_pitch
		distance = _t_distance
		_started = true
		_apply()

func _process(delta: float) -> void:
	var k := 1.0 - exp(-smooth * delta)
	target = target.lerp(_t_target, k)
	yaw = lerp_angle(yaw, _t_yaw, k)
	pitch = lerpf(pitch, _t_pitch, k)
	distance = lerpf(distance, _t_distance, k)
	fov = lerpf(fov, _t_fov, k)
	_apply()

func _apply() -> void:
	if in_place:
		global_position = target
		var d := Vector3(-sin(yaw) * cos(pitch), -sin(pitch), -cos(yaw) * cos(pitch))
		look_at(target + d, Vector3.UP)
		return
	var offset := Vector3(
		sin(yaw) * cos(pitch),
		sin(pitch),
		cos(yaw) * cos(pitch)) * distance
	global_position = target + offset
	look_at(target, Vector3.UP)