# The benchmark route flies the same worst-case scenarios every time: low over
# the ground, a long dive, free-look sweeps, boosted tight turns, high and looking down.
extends GdUnitTestSuite

const TUNING_PATH := "res://data/flight/p47_flight_tuning.tres"
const DT := 1.0 / 60.0


## Flies a whole route open-loop with the autopilot, calling `check` every frame.
func _fly_route(route: BenchmarkRoute, check: Callable) -> FlightModel:
	var model := FlightModel.new(load(TUNING_PATH))
	model.position = BenchmarkRoute.START_POSITION
	var time := 0.0
	while time < route.total_duration():
		var index := route.segment_index_at(time)
		var segment := route.segments[index]
		var segment_time := time - route.segment_start(index)
		model.step(BenchmarkPilot.compute_input(segment, model, segment_time), DT)
		check.call(segment, model)
		time += DT
	return model


func test_standard_lap_covers_the_worst_cases() -> void:
	var names := []
	for segment in BenchmarkRoute.standard(1).segments:
		names.append(segment.name)
	assert_array(names).contains([
		&"low_level", &"long_dive", &"free_look_sweep", &"boost_tight_turns", &"high_look_down",
	])


func test_warm_up_is_first_and_not_measured() -> void:
	var route := BenchmarkRoute.standard(1)
	assert_bool(route.segments[0].measured).is_false()
	for i in range(1, route.segments.size()):
		assert_bool(route.segments[i].measured).is_true()


func test_laps_repeat_the_measured_segments() -> void:
	var one := BenchmarkRoute.standard(1)
	var two := BenchmarkRoute.standard(2)
	assert_int(two.segments.size()).is_equal(one.segments.size() * 2 - 1)
	assert_float(two.total_duration()).is_greater(one.total_duration() * 1.8)


func test_standard_two_laps_runs_long_enough_for_the_deck_to_heat_up() -> void:
	assert_float(BenchmarkRoute.standard(2).total_duration()).is_between(180.0, 330.0)


func test_segment_lookup_by_time() -> void:
	var route := BenchmarkRoute.standard(1)
	assert_int(route.segment_index_at(0.0)).is_equal(0)
	var second_start := route.segment_start(1)
	assert_int(route.segment_index_at(second_start + 0.01)).is_equal(1)
	assert_int(route.segment_index_at(route.total_duration() + 5.0)) \
		.is_equal(route.segments.size() - 1)


func test_autopilot_flies_each_scenario_as_named() -> void:
	var lowest := {}
	var steepest := {}
	var highest := {}
	_fly_route(BenchmarkRoute.standard(1), func(segment: BenchmarkSegment, model: FlightModel) -> void:
		var key := segment.name
		lowest[key] = minf(lowest.get(key, INF), model.position.y)
		highest[key] = maxf(highest.get(key, -INF), model.position.y)
		steepest[key] = minf(steepest.get(key, INF), model.pitch))
	assert_float(lowest[&"low_level"]).is_less(40.0)
	assert_float(steepest[&"long_dive"]).is_less(deg_to_rad(-55.0))
	assert_float(highest[&"high_look_down"]).is_greater(1000.0)


func test_route_stays_inside_the_map_so_turn_back_never_takes_over() -> void:
	_fly_route(BenchmarkRoute.standard(2), func(_segment: BenchmarkSegment, model: FlightModel) -> void:
		assert_bool(model.is_turning_back()).is_false())


func test_free_look_sweeps_only_in_the_sweep_segment() -> void:
	var sweep := BenchmarkSegment.new()
	sweep.look_sweep = true
	var still := BenchmarkSegment.new()
	assert_float(BenchmarkPilot.compute_look(sweep, 1.5).length()).is_greater(0.3)
	assert_vector(BenchmarkPilot.compute_look(still, 1.5)).is_equal(Vector2.ZERO)
