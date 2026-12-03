class_name FlightModel
extends RefCounted
## Arcade flight for the P-47 (spec §4.1), as plain data so it can be tested
## without a scene. The plane always flies forward: no stalls, no spins, and its
## pitch is limited so it can never loop.
##
## Attitude is heading (yaw) plus pitch; bank is cosmetic and follows the stick.
## Forward is -Z at yaw 0. Positive pitch is nose up, positive yaw turns left,
## negative bank is right wing down.

var tuning: FlightTuning

var position := Vector3.ZERO
var speed: float
var yaw := 0.0
var pitch := 0.0
var bank := 0.0
## 0..1. Full at the start of a Mission.
var boost_meter := 1.0

var _boost_cooldown := 0.0
var _boost_exhausted := false
var _time_outside := 0.0
var _turning_back := false


func _init(flight_tuning: FlightTuning) -> void:
	tuning = flight_tuning
	speed = tuning.cruise_speed


## Advances the plane by `delta` seconds. `ground_height` is the terrain height
## under the plane, used for the minimum-altitude floor.
func step(input: FlightInput, delta: float, ground_height := 0.0) -> void:
	var steer := input.steer.clampf(-1.0, 1.0)
	var at_floor := position.y <= ground_height + tuning.min_altitude
	var at_ceiling := position.y >= tuning.ceiling - tuning.ceiling_push_band
	# The limits stop the player pushing further into them.
	if (at_floor and steer.y < 0.0) or (at_ceiling and steer.y > 0.0):
		steer.y = 0.0
	_update_edge(delta)
	if _turning_back:
		_steer_back_to_map(delta)
		steer = Vector2.ZERO
	else:
		yaw -= steer.x * deg_to_rad(tuning.turn_rate) * delta
		pitch += steer.y * deg_to_rad(tuning.pitch_rate) * delta
	yaw = wrapf(yaw, -PI, PI)
	pitch = clampf(pitch, -deg_to_rad(tuning.max_dive_angle), deg_to_rad(tuning.max_climb_angle))
	_apply_altitude_limits_to_attitude(delta, at_floor, at_ceiling)

	var target_bank := -steer.x * deg_to_rad(tuning.max_bank)
	bank = lerpf(bank, target_bank, 1.0 - exp(-tuning.bank_response * delta))

	var boosting := _update_boost(input, delta)
	_update_speed(input, boosting, delta)

	position += forward() * speed * delta
	position.y = clampf(position.y, ground_height + tuning.min_altitude, tuning.ceiling)


## Unit vector the nose points along (ignores bank).
func forward() -> Vector3:
	return Basis.from_euler(Vector3(pitch, yaw, 0.0)) * Vector3.FORWARD


## Full orientation including the cosmetic bank, for the plane's node.
func get_basis() -> Basis:
	return Basis.from_euler(Vector3(pitch, yaw, bank))


## True while the plane is past the map edge (the warning is showing).
func is_outside_map() -> bool:
	var limit := tuning.map_half_extent
	return absf(position.x) > limit or absf(position.z) > limit


## True while the automatic turn-back has taken over steering.
func is_turning_back() -> bool:
	return _turning_back


## Seconds left before the automatic turn-back; 0 once it has started.
func edge_time_remaining() -> float:
	return maxf(tuning.edge_turn_back_delay - _time_outside, 0.0)


func _update_edge(delta: float) -> void:
	if not is_outside_map():
		_time_outside = 0.0
		_turning_back = false
		return
	_time_outside += delta
	if _time_outside >= tuning.edge_turn_back_delay:
		_turning_back = true


func _steer_back_to_map(delta: float) -> void:
	var to_centre := Vector2(-position.x, -position.z)
	var target_yaw := atan2(-to_centre.x, -to_centre.y)
	var max_turn := deg_to_rad(tuning.turn_back_rate) * delta
	yaw += clampf(angle_difference(yaw, target_yaw), -max_turn, max_turn)
	pitch = move_toward(pitch, 0.0, deg_to_rad(tuning.pitch_rate) * delta)


## At minimum height the nose is lifted to level; at the ceiling it is eased
## gently down.
func _apply_altitude_limits_to_attitude(delta: float, at_floor: bool, at_ceiling: bool) -> void:
	if at_floor and pitch < 0.0:
		pitch = move_toward(pitch, 0.0, deg_to_rad(tuning.floor_pullup_rate) * delta)
	if at_ceiling:
		var push_to := -deg_to_rad(tuning.ceiling_push_angle)
		if pitch > push_to:
			pitch = move_toward(pitch, push_to, deg_to_rad(tuning.ceiling_push_rate) * delta)


func _update_boost(input: FlightInput, delta: float) -> bool:
	if not input.boost:
		_boost_exhausted = false
	var boosting := input.boost and not input.airbrake and boost_meter > 0.0 \
			and not _boost_exhausted
	if boosting:
		boost_meter = maxf(boost_meter - delta / tuning.boost_duration, 0.0)
		_boost_cooldown = tuning.boost_refill_delay
		# Once empty, boost needs a fresh press, so holding it can't stutter.
		_boost_exhausted = boost_meter <= 0.0
	elif _boost_cooldown > 0.0:
		_boost_cooldown -= delta
	else:
		boost_meter = minf(boost_meter + delta / tuning.boost_refill_time, 1.0)
	return boosting


func _update_speed(input: FlightInput, boosting: bool, delta: float) -> void:
	var target := tuning.cruise_speed
	if input.airbrake:
		target = tuning.airbrake_speed
	elif boosting:
		target = tuning.boost_speed

	var gravity := -sin(pitch) * tuning.dive_acceleration
	if speed > target:
		# The airbrake always wins; otherwise any dive keeps adding speed, and
		# level flight or a climb bleeds it off.
		var accel := gravity - tuning.overspeed_drag
		if input.airbrake:
			accel = -tuning.airbrake_drag
		elif gravity > 0.0:
			accel = gravity
		speed += accel * delta
		if accel < 0.0:
			speed = maxf(speed, target)
	else:
		speed += (tuning.throttle_acceleration + maxf(gravity, 0.0)) * delta
		if gravity <= 0.0:
			speed = minf(speed, target)
	speed = clampf(speed, tuning.airbrake_speed, tuning.max_dive_speed)
