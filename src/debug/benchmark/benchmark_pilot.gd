class_name BenchmarkPilot
extends FlightControls
## Stands in for the player's controls during the benchmark: flies the plane
## and the camera's free look along a BenchmarkRoute. It ignores real input.

## Radians of pitch asked for per metre off the target altitude.
const ALTITUDE_GAIN := 0.005
## Steepest climb or descent used to change altitude, in degrees.
const MAX_ALTITUDE_PITCH := 35.0
## Stick per radian of pitch error.
const PITCH_GAIN := 3.0
## Beyond this distance from the map centre (metres) the autopilot heads home.
const HOME_RADIUS := 1200.0

var route: BenchmarkRoute
var plane: PlaneController

var _time := 0.0


func _init() -> void:
	mouse_needs_capture = false


func _ready() -> void:
	pass  # No input actions or mouse capture: this pilot reads no devices.


func _unhandled_input(_event: InputEvent) -> void:
	pass


func advance(delta: float) -> void:
	_time += delta


func elapsed() -> float:
	return _time


func is_finished() -> bool:
	return _time >= route.total_duration()


func current_segment() -> BenchmarkSegment:
	return route.segments[route.segment_index_at(_time)]


func read_flight(_delta: float) -> FlightInput:
	var index := route.segment_index_at(_time)
	return compute_input(route.segments[index], plane.model, _time - route.segment_start(index))


func read_look() -> Vector2:
	var index := route.segment_index_at(_time)
	return compute_look(route.segments[index], _time - route.segment_start(index))


## The stick the autopilot holds `segment_time` seconds into `segment`.
static func compute_input(segment: BenchmarkSegment, model: FlightModel,
		segment_time: float) -> FlightInput:
	var wanted_pitch: float
	if is_nan(segment.target_pitch):
		var limit := deg_to_rad(MAX_ALTITUDE_PITCH)
		wanted_pitch = clampf((segment.target_altitude - model.position.y) * ALTITUDE_GAIN,
			-limit, limit)
	else:
		wanted_pitch = deg_to_rad(segment.target_pitch)

	var steer := segment.steer
	if segment.weave_period > 0.0 and fmod(segment_time, segment.weave_period) >= segment.weave_period * 0.5:
		steer = -steer
	var from_centre := Vector2(model.position.x, model.position.z)
	if from_centre.length() > HOME_RADIUS:
		# Too far out: turn for the map centre so the edge turn-back never
		# takes over and every run flies over the same ground.
		var centre_yaw := atan2(from_centre.x, from_centre.y)
		steer = clampf(-angle_difference(model.yaw, centre_yaw) * 2.0, -1.0, 1.0)

	var input := FlightInput.new()
	input.steer = Vector2(steer, clampf((wanted_pitch - model.pitch) * PITCH_GAIN, -1.0, 1.0))
	input.boost = segment.boost
	return input


## The free look the autopilot holds `segment_time` seconds into `segment`.
static func compute_look(segment: BenchmarkSegment, segment_time: float) -> Vector2:
	if segment.look_sweep:
		return Vector2(sin(segment_time * TAU / 6.0), 0.5 * sin(segment_time * TAU / 4.0))
	return segment.look
