# Arcade flight (spec §4.1): always flying forward, boost/airbrake/dive speeds,
# altitude floor and ceiling, and the map-edge warning with automatic turn-back.
extends GdUnitTestSuite

const TUNING_PATH := "res://data/flight/p47_flight_tuning.tres"
const DT := 1.0 / 60.0


func _model(start := Vector3(0, 500, 0)) -> FlightModel:
	var model := FlightModel.new(load(TUNING_PATH))
	model.position = start
	return model


func _flight_input(steer := Vector2.ZERO, boost := false, airbrake := false) -> FlightInput:
	var input := FlightInput.new()
	input.steer = steer
	input.boost = boost
	input.airbrake = airbrake
	return input


## ground_height defaults far below so long dives test speed, not the altitude floor.
func _fly(model: FlightModel, input: FlightInput, seconds: float, ground_height := -10000.0) -> void:
	for i in int(round(seconds / DT)):
		model.step(input, DT, ground_height)


# --- Tuning data -----------------------------------------------------------------

func test_tuning_file_holds_the_spec_starting_values() -> void:
	var tuning: FlightTuning = load(TUNING_PATH)
	assert_float(tuning.cruise_speed).is_equal(120.0)
	assert_float(tuning.boost_speed).is_equal(160.0)
	assert_float(tuning.airbrake_speed).is_equal(80.0)
	assert_float(tuning.max_dive_speed).is_equal(200.0)
	assert_float(tuning.min_altitude).is_equal(15.0)
	assert_float(tuning.ceiling).is_equal(1500.0)
	assert_float(tuning.map_half_extent).is_equal(2000.0)
	assert_float(tuning.edge_turn_back_delay).is_equal(5.0)


func test_model_uses_tuning_values_it_is_given() -> void:
	var tuning: FlightTuning = load(TUNING_PATH).duplicate()
	tuning.cruise_speed = 90.0
	var model := FlightModel.new(tuning)
	assert_float(model.speed).is_equal(90.0)


# --- Speed -----------------------------------------------------------------------

func test_starts_at_cruise_and_flies_forward_along_minus_z() -> void:
	var model := _model()
	_fly(model, _flight_input(), 1.0)
	assert_float(model.speed).is_equal_approx(120.0, 0.01)
	assert_float(model.position.z).is_equal_approx(-120.0, 0.5)
	assert_float(model.position.x).is_equal_approx(0.0, 0.01)
	assert_float(model.position.y).is_equal_approx(500.0, 0.01)


func test_boost_raises_speed_to_boost_speed() -> void:
	var model := _model()
	_fly(model, _flight_input(Vector2.ZERO, true), 2.5)
	assert_float(model.speed).is_equal_approx(160.0, 0.01)


func test_boost_drains_the_meter_and_ends_when_empty() -> void:
	var model := _model()
	_fly(model, _flight_input(Vector2.ZERO, true), 1.0)
	assert_float(model.boost_meter).is_less(1.0)
	_fly(model, _flight_input(Vector2.ZERO, true), 3.5)
	assert_float(model.boost_meter).is_equal(0.0)
	_fly(model, _flight_input(Vector2.ZERO, true), 6.0)
	assert_float(model.speed).is_equal_approx(120.0, 0.01)


func test_boost_meter_refills_when_released() -> void:
	var model := _model()
	_fly(model, _flight_input(Vector2.ZERO, true), 10.0)
	_fly(model, _flight_input(), 20.0)
	assert_float(model.boost_meter).is_equal(1.0)


func test_airbrake_slows_to_airbrake_speed() -> void:
	var model := _model()
	_fly(model, _flight_input(Vector2.ZERO, false, true), 4.0)
	assert_float(model.speed).is_equal_approx(80.0, 0.01)


func test_airbrake_wins_over_boost_and_does_not_drain_meter() -> void:
	var model := _model()
	_fly(model, _flight_input(Vector2.ZERO, true, true), 4.0)
	assert_float(model.speed).is_equal_approx(80.0, 0.01)
	assert_float(model.boost_meter).is_equal(1.0)


func test_diving_builds_speed_up_to_max_dive_speed() -> void:
	var model := _model(Vector3(0, 1400, 0))
	_fly(model, _flight_input(Vector2(0, -1)), 2.0)  # nose down
	var early := model.speed
	assert_float(early).is_greater(120.0)
	_fly(model, _flight_input(), 8.0)  # hold the dive
	assert_float(model.speed).is_equal_approx(200.0, 0.01)


func test_climbing_bleeds_dive_speed_back_to_cruise() -> void:
	var model := _model(Vector3(0, 1400, 0))
	_fly(model, _flight_input(Vector2(0, -1)), 2.0)
	_fly(model, _flight_input(), 6.0)
	assert_float(model.speed).is_greater(180.0)
	_fly(model, _flight_input(Vector2(0, 1)), 3.0)  # pull up into a climb
	var climbing := model.speed
	_fly(model, _flight_input(), 1.0)
	assert_float(model.speed).is_less(climbing)
	model.pitch = 0.0  # level off
	_fly(model, _flight_input(), 20.0)
	assert_float(model.speed).is_equal_approx(120.0, 0.01)


func test_never_stalls_in_a_sustained_climb() -> void:
	var model := _model(Vector3(0, 100, 0))
	_fly(model, _flight_input(Vector2(0, 1), false, true), 8.0)
	assert_float(model.speed).is_greater_equal(80.0)
	assert_float(model.forward().dot(Vector3.FORWARD)).is_greater(0.0)


# --- Steering --------------------------------------------------------------------

func test_steering_right_turns_heading_right_and_banks() -> void:
	var model := _model()
	_fly(model, _flight_input(Vector2(1, 0)), 0.5)
	assert_float(model.forward().x).is_greater(0.1)
	assert_float(model.bank).is_less(0.0)  # right wing down


func test_pitch_is_limited_so_the_plane_cannot_loop() -> void:
	var model := _model(Vector3(0, 800, 0))
	_fly(model, _flight_input(Vector2(0, 1)), 5.0)
	assert_float(model.pitch).is_less(deg_to_rad(90.0))
	_fly(model, _flight_input(Vector2(0, -1)), 8.0)
	assert_float(model.pitch).is_greater(deg_to_rad(-90.0))


# --- Altitude limits -------------------------------------------------------------

func test_cannot_fly_below_minimum_height_above_ground() -> void:
	var model := _model(Vector3(0, 60, 0))
	for i in 600:
		model.step(_flight_input(Vector2(0, -1)), DT, 10.0)  # ground at y = 10
		assert_float(model.position.y).is_greater_equal(25.0 - 0.001)


func test_cannot_fly_above_the_ceiling_and_is_pushed_back_down() -> void:
	var model := _model(Vector3(0, 1400, 0))
	for i in 600:
		model.step(_flight_input(Vector2(0, 1)), DT)
		assert_float(model.position.y).is_less_equal(1500.0 + 0.001)
	_fly(model, _flight_input(), 3.0)  # hands off: the ceiling noses the plane down
	assert_float(model.pitch).is_less(0.0)
	assert_float(model.position.y).is_less(1490.0)


# --- Map edge --------------------------------------------------------------------

func test_inside_the_map_there_is_no_edge_warning() -> void:
	var model := _model()
	_fly(model, _flight_input(), 1.0)
	assert_bool(model.is_outside_map()).is_false()
	assert_bool(model.is_turning_back()).is_false()


func test_leaving_the_map_warns_then_turns_back_after_delay() -> void:
	var model := _model(Vector3(0, 500, -1990))
	_fly(model, _flight_input(), 1.0)
	assert_bool(model.is_outside_map()).is_true()
	assert_bool(model.is_turning_back()).is_false()
	assert_float(model.edge_time_remaining()).is_equal_approx(4.0 + 1.0 / 12.0, 0.1)
	_fly(model, _flight_input(), 3.5)
	assert_bool(model.is_turning_back()).is_false()
	assert_float(model.forward().z).is_less(-0.99)  # still the player's heading
	_fly(model, _flight_input(), 1.0)
	assert_bool(model.is_turning_back()).is_true()


func test_turn_back_overrides_steering_and_returns_the_plane_inside() -> void:
	var model := _model(Vector3(0, 500, -1990))
	_fly(model, _flight_input(), 6.0)
	assert_bool(model.is_turning_back()).is_true()
	# The player pulls hard toward the edge; the turn-back ignores it.
	var heading_before := model.forward().z
	_fly(model, _flight_input(Vector2(0, -1)), 0.5)
	_fly(model, _flight_input(Vector2(-1, 1)), 1.0)
	assert_float(model.forward().z).is_greater(heading_before + 0.2)
	_fly(model, _flight_input(), 15.0)
	assert_bool(model.is_outside_map()).is_false()
	assert_bool(model.is_turning_back()).is_false()
	assert_float(absf(model.position.z)).is_less(2000.0)


# --- Review fixes ----------------------------------------------------------------

func test_holding_boost_on_an_empty_meter_does_not_stutter() -> void:
	var model := _model()
	_fly(model, _flight_input(Vector2.ZERO, true), 5.0)  # drain it
	_fly(model, _flight_input(Vector2.ZERO, true), 4.0)  # back to cruise
	for i in 300:  # keep holding for 5 s more: boost must not kick back in
		model.step(_flight_input(Vector2.ZERO, true), DT)
		assert_float(model.speed).is_less_equal(120.0 + 0.001)


func test_boost_works_again_after_release_and_refill() -> void:
	var model := _model()
	_fly(model, _flight_input(Vector2.ZERO, true), 5.0)
	_fly(model, _flight_input(), 3.0)
	_fly(model, _flight_input(Vector2.ZERO, true), 1.0)
	assert_float(model.speed).is_greater(125.0)


func test_airbrake_slows_the_plane_even_in_a_steep_dive() -> void:
	var model := _model(Vector3(0, 1400, 0))
	_fly(model, _flight_input(Vector2(0, -1)), 2.0)
	_fly(model, _flight_input(), 4.0)
	assert_float(model.speed).is_greater(180.0)
	_fly(model, _flight_input(Vector2.ZERO, false, true), 4.0)
	assert_float(model.speed).is_less(100.0)


func test_even_a_shallow_dive_builds_speed() -> void:
	var model := _model()
	model.pitch = deg_to_rad(-10.0)
	_fly(model, _flight_input(), 3.0)
	assert_float(model.speed).is_greater(125.0)
