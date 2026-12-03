class_name BenchmarkSegment
extends RefCounted
## One stretch of the benchmark flight: what the autopilot does, and for how long.

var name: StringName
var duration := 10.0
## Hold this altitude (metres)...
var target_altitude := 200.0
## ...unless this is set: hold this pitch instead (degrees, negative dives).
var target_pitch := NAN
## Constant steer, -1..1. Keeps the route circling inside the map.
var steer := 0.35
## If above 0, steer flips side every half period (seconds): S-turns.
var weave_period := 0.0
var boost := false
## Free-look deflection held for the whole segment.
var look := Vector2.ZERO
## Sweep free look around instead of holding `look`.
var look_sweep := false
## Warm-up segments are flown but left out of the results.
var measured := true


static func make(segment_name: StringName, seconds: float, settings := {}) -> BenchmarkSegment:
	var segment := BenchmarkSegment.new()
	segment.name = segment_name
	segment.duration = seconds
	for key: String in settings:
		segment.set(key, settings[key])
	return segment
