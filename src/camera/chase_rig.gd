class_name ChaseRig
extends RefCounted
## Chase-camera maths (spec §4.2), kept apart from the Camera3D so it can be tested.
##
## The camera orbits the plane: its heading follows the plane's with a lag, tilts
## down in dives, and free look swings it around. Roll is ignored, so the horizon
## stays level while the plane banks.

var tuning: ChaseCameraTuning

var _yaw := 0.0
var _pitch := 0.0
var _look := Vector2.ZERO


func _init(camera_tuning: ChaseCameraTuning) -> void:
	tuning = camera_tuning


## Puts the camera straight behind the plane with no lag or free look.
func reset(plane_yaw: float, plane_pitch: float) -> void:
	_yaw = plane_yaw
	_pitch = _tilt_for(plane_pitch)
	_look = Vector2.ZERO


## Moves the camera one frame. `look` is free-look deflection, each axis -1..1
## (x right, y down). Returns the camera's global transform.
func update(plane_position: Vector3, plane_yaw: float, plane_pitch: float,
		look: Vector2, delta: float) -> Transform3D:
	var follow := 1.0 - exp(-tuning.follow_rate * delta)
	_yaw += angle_difference(_yaw, plane_yaw) * follow
	_pitch = lerpf(_pitch, _tilt_for(plane_pitch), follow)

	var look_target := Vector2(
		-look.x * deg_to_rad(tuning.look_yaw_max),
		-look.y * deg_to_rad(tuning.look_pitch_max),
	)
	_look = _look.lerp(look_target, 1.0 - exp(-tuning.look_rate * delta))

	var basis := Basis.from_euler(Vector3(
		_pitch + _look.y + deg_to_rad(tuning.base_pitch),
		_yaw + _look.x,
		0.0,
	))
	var offset := basis * Vector3(0.0, tuning.height, tuning.distance)
	return Transform3D(basis, plane_position + offset)


func _tilt_for(plane_pitch: float) -> float:
	return minf(plane_pitch, 0.0) * tuning.dive_tilt
