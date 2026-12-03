class_name FrameStats
extends RefCounted
## Collects frame times and summarises them the way a performance check needs:
## average fps hides hitches, so minimum and 1%-low fps are reported too.

## Frames within this share of the target frame time count as hitting it, so
## normal vsync jitter (16.9 ms against 16.7 ms) is not reported as a miss.
const JITTER_TOLERANCE := 0.05

var _frames: PackedFloat32Array = []
var _total := 0.0
var _longest := 0.0


func add_frame(seconds: float) -> void:
	_frames.append(seconds)
	_total += seconds
	_longest = maxf(_longest, seconds)


func frame_count() -> int:
	return _frames.size()


func average_fps() -> float:
	return _frames.size() / _total if _total > 0.0 else 0.0


## The single slowest frame, as fps.
func min_fps() -> float:
	return 1.0 / _longest if _longest > 0.0 else 0.0


## Average fps over the slowest 1% of frames.
func low_1_percent_fps() -> float:
	if _frames.is_empty():
		return 0.0
	var sorted := _frames.duplicate()
	sorted.sort()
	var count := ceili(sorted.size() * 0.01)
	var worst := 0.0
	for i in count:
		worst += sorted[sorted.size() - 1 - i]
	return count / worst


func max_frame_ms() -> float:
	return _longest * 1000.0


## How many frames were slower than `fps`, allowing for vsync jitter.
func frames_below(fps: float) -> int:
	var limit := (1.0 / fps) * (1.0 + JITTER_TOLERANCE)
	var count := 0
	for seconds in _frames:
		if seconds > limit:
			count += 1
	return count


func to_dict() -> Dictionary:
	return {
		"frames": frame_count(),
		"seconds": snappedf(_total, 0.01),
		"avg_fps": snappedf(average_fps(), 0.1),
		"min_fps": snappedf(min_fps(), 0.1),
		"low_1pct_fps": snappedf(low_1_percent_fps(), 0.1),
		"max_frame_ms": snappedf(max_frame_ms(), 0.1),
		"frames_below_60fps": frames_below(60.0),
		"frames_below_40fps": frames_below(40.0),
	}
