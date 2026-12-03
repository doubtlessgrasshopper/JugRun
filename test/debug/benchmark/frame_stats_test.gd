# Frame statistics for the benchmark flight: average, minimum and 1%-low fps,
# plus how many frames missed the 60 fps target and the 40 fps floor.
extends GdUnitTestSuite


func _stats(frame_seconds: Array) -> FrameStats:
	var stats := FrameStats.new()
	for dt: float in frame_seconds:
		stats.add_frame(dt)
	return stats


func _repeat(dt: float, count: int) -> Array:
	var frames := []
	frames.resize(count)
	frames.fill(dt)
	return frames


func test_steady_60_fps() -> void:
	var stats := _stats(_repeat(1.0 / 60.0, 600))
	assert_int(stats.frame_count()).is_equal(600)
	assert_float(stats.average_fps()).is_equal_approx(60.0, 0.01)
	assert_float(stats.min_fps()).is_equal_approx(60.0, 0.01)
	assert_float(stats.low_1_percent_fps()).is_equal_approx(60.0, 0.01)
	assert_int(stats.frames_below(60.0)).is_equal(0)
	assert_int(stats.frames_below(40.0)).is_equal(0)


func test_spikes_show_in_minimum_and_1_percent_low_but_barely_in_average() -> void:
	var frames := _repeat(1.0 / 60.0, 990)
	frames.append_array(_repeat(1.0 / 20.0, 10))  # ten 50 ms hitches
	var stats := _stats(frames)
	assert_float(stats.average_fps()).is_greater(55.0)
	assert_float(stats.min_fps()).is_equal_approx(20.0, 0.01)
	assert_float(stats.low_1_percent_fps()).is_equal_approx(20.0, 0.01)
	assert_float(stats.max_frame_ms()).is_equal_approx(50.0, 0.01)
	assert_int(stats.frames_below(40.0)).is_equal(10)


func test_vsync_jitter_just_over_16_7_ms_is_not_counted_as_missing_60() -> void:
	var stats := _stats(_repeat(0.0170, 100))
	assert_int(stats.frames_below(60.0)).is_equal(0)


func test_empty_stats_are_zero_not_errors() -> void:
	var stats := FrameStats.new()
	assert_int(stats.frame_count()).is_equal(0)
	assert_float(stats.average_fps()).is_equal(0.0)
	assert_float(stats.min_fps()).is_equal(0.0)
	assert_float(stats.low_1_percent_fps()).is_equal(0.0)


func test_summary_dictionary_has_every_figure() -> void:
	var summary := _stats(_repeat(1.0 / 50.0, 100)).to_dict()
	for key in ["frames", "seconds", "avg_fps", "min_fps", "low_1pct_fps",
			"max_frame_ms", "frames_below_60fps", "frames_below_40fps"]:
		assert_bool(summary.has(key)).override_failure_message("missing " + key).is_true()
	assert_float(summary["avg_fps"]).is_equal_approx(50.0, 0.01)
