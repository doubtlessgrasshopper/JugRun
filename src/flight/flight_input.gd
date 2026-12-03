class_name FlightInput
extends RefCounted
## One frame of the pilot's flight controls, already resolved from controller or
## keyboard and mouse. Keeps FlightModel free of any input device.

## x: steer right (+) / left (-), blending roll and yaw. y: nose up (+) / down (-).
## Each axis is in -1..1.
var steer := Vector2.ZERO
var boost := false
var airbrake := false
