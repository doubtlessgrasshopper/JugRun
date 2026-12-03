class_name BenchmarkRoute
extends RefCounted
## The fixed benchmark flight: the same worst cases for rendering, in the same
## order, every run, so Steam Deck results can be compared between milestones.

const START_POSITION := Vector3(0, 300, 0)

var segments: Array[BenchmarkSegment] = []


## A short warm-up (shaders compiling, not measured), then `laps` laps of:
## - low_level: just above the minimum height, looking at the horizon
##   (longest draw distance)
## - climb: boosted climb to set up the dive
## - long_dive: steep dive down to the minimum height
## - pull_out: low after the dive
## - free_look_sweep: the camera swinging all around
## - boost_tight_turns: boosted figure-eights at full stick (a full circle
##   each way at the 55 deg/s turn rate)
## - high_look_down: near the ceiling, looking down over the whole map
static func standard(laps := 2) -> BenchmarkRoute:
	var route := BenchmarkRoute.new()
	route.segments.append(BenchmarkSegment.make(&"warm_up", 6.0, {measured = false}))
	for lap in laps:
		route.segments.append_array([
			BenchmarkSegment.make(&"low_level", 30.0, {target_altitude = 20.0}),
			BenchmarkSegment.make(&"climb", 25.0, {target_altitude = 1400.0, boost = true}),
			BenchmarkSegment.make(&"long_dive", 12.0, {target_pitch = -75.0, steer = 0.1}),
			BenchmarkSegment.make(&"pull_out", 10.0, {target_altitude = 40.0}),
			BenchmarkSegment.make(&"free_look_sweep", 20.0, {target_altitude = 200.0, look_sweep = true}),
			BenchmarkSegment.make(&"boost_tight_turns", 20.0,
				{target_altitude = 150.0, steer = 1.0, weave_period = 13.1, boost = true}),
			BenchmarkSegment.make(&"high_look_down", 30.0,
				{target_altitude = 1250.0, look = Vector2(0.0, 0.6)}),
		])
	return route


func total_duration() -> float:
	var total := 0.0
	for segment in segments:
		total += segment.duration
	return total


## Seconds into the route at which segment `index` starts.
func segment_start(index: int) -> float:
	var start := 0.0
	for i in index:
		start += segments[i].duration
	return start


## The segment flown at `time`; the last one once the route is over.
func segment_index_at(time: float) -> int:
	var end := 0.0
	for i in segments.size():
		end += segments[i].duration
		if time < end:
			return i
	return segments.size() - 1
