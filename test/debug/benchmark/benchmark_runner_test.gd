# The benchmark runner: started from the command line, it flies the route in the
# main scene, then writes a JSON report and hands the plane back to the player.
extends GdUnitTestSuite

const MAIN_SCENE := "res://scenes/main.tscn"
const TEST_RESULTS_DIR := "user://test_benchmarks"


func after_test() -> void:
	var dir := DirAccess.open(TEST_RESULTS_DIR)
	if dir:
		for file in dir.get_files():
			dir.remove(file)
		DirAccess.remove_absolute(TEST_RESULTS_DIR)


# --- Command line ----------------------------------------------------------------

func test_not_requested_without_the_flag() -> void:
	var options := BenchmarkRunner.parse_args(PackedStringArray(["--foo"]))
	assert_bool(options.run).is_false()


func test_flag_requests_two_laps_and_stays_open_by_default() -> void:
	var options := BenchmarkRunner.parse_args(PackedStringArray(["--benchmark"]))
	assert_bool(options.run).is_true()
	assert_int(options.laps).is_equal(2)
	assert_bool(options.quit).is_false()


func test_laps_and_quit_can_be_set() -> void:
	var options := BenchmarkRunner.parse_args(
		PackedStringArray(["--benchmark", "--benchmark-laps=3", "--benchmark-quit"]))
	assert_int(options.laps).is_equal(3)
	assert_bool(options.quit).is_true()


func test_bad_lap_count_falls_back_to_one() -> void:
	var options := BenchmarkRunner.parse_args(PackedStringArray(["--benchmark", "--benchmark-laps=x"]))
	assert_int(options.laps).is_equal(1)


# --- Report ----------------------------------------------------------------------

func _stats(fps: float, frames: int) -> FrameStats:
	var stats := FrameStats.new()
	for i in frames:
		stats.add_frame(1.0 / fps)
	return stats


func test_report_has_system_info_overall_and_per_segment_results() -> void:
	var report := BenchmarkRunner.build_report(
		_stats(55.0, 100), {&"low_level": _stats(50.0, 50), &"long_dive": _stats(60.0, 50)}, 2)
	assert_bool(report.has("system")).is_true()
	assert_bool(report.system.has("gpu")).is_true()
	assert_bool(report.system.has("debug_build")).is_true()
	assert_int(report.laps).is_equal(2)
	assert_float(report.overall.avg_fps).is_equal_approx(55.0, 0.1)
	assert_float(report.segments.low_level.avg_fps).is_equal_approx(50.0, 0.1)


func test_summary_names_the_worst_segment() -> void:
	var report := BenchmarkRunner.build_report(
		_stats(55.0, 100), {&"low_level": _stats(50.0, 50), &"long_dive": _stats(60.0, 50)}, 1)
	var summary := BenchmarkRunner.format_summary(report)
	assert_str(summary).contains("low_level")
	assert_str(summary).contains("Worst segment: low_level")


# --- In the main scene -----------------------------------------------------------

func test_runs_a_route_in_the_main_scene_and_writes_the_report() -> void:
	var runner := scene_runner(MAIN_SCENE)
	var controls: FlightControls = runner.find_child("FlightControls")
	# Mouse left uncaptured so the player controls ignore the runner's pointer warps.
	controls.mouse_needs_capture = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var benchmark: BenchmarkRunner = runner.find_child("BenchmarkRunner")
	var plane: PlaneController = runner.find_child("Plane")
	benchmark.results_dir = TEST_RESULTS_DIR

	var route := BenchmarkRoute.new()
	route.segments.append(BenchmarkSegment.make(&"warm_up", 0.1, {measured = false}))
	route.segments.append(BenchmarkSegment.make(&"low_level", 0.4, {target_altitude = 20.0}))
	benchmark.start(route)
	assert_bool(benchmark.is_running()).is_true()
	assert_object(plane.controls).is_not_same(controls)

	await runner.simulate_frames(60, 16)

	assert_bool(benchmark.is_running()).is_false()
	assert_object(plane.controls).is_same(controls)  # handed back to the player
	var files := DirAccess.get_files_at(TEST_RESULTS_DIR)
	assert_int(files.size()).is_equal(1)
	var report: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string(TEST_RESULTS_DIR.path_join(files[0])))
	assert_int(int(report.segments.low_level.frames)).is_greater(5)
	assert_bool(report.segments.has("warm_up")).is_false()
