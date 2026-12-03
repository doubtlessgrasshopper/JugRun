# Control layout (spec §4.3): controller and keyboard-and-mouse bindings are
# InputMap actions (so they can be remapped), and the mouse steers toward its cursor.
extends GdUnitTestSuite


func before() -> void:
	FlightControls.ensure_actions()


func after_test() -> void:
	for action in FlightControls.ALL_ACTIONS:
		Input.action_release(action)


func _pad_button(button: JoyButton) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	return event


func _pad_axis(axis: JoyAxis, direction: float) -> InputEventJoypadMotion:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = direction
	return event


func _key(keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	return event


func _has(action: StringName, event: InputEvent) -> bool:
	return InputMap.action_has_event(action, event)


func _controls() -> FlightControls:
	var controls: FlightControls = auto_free(FlightControls.new())
	controls.mouse_needs_capture = false  # headless tests can't capture the mouse
	add_child(controls)
	return controls


func _mouse_motion(relative: Vector2) -> InputEventMouseMotion:
	var event := InputEventMouseMotion.new()
	event.relative = relative
	return event


# --- Bindings --------------------------------------------------------------------

func test_left_stick_steers() -> void:
	assert_bool(_has(FlightControls.STEER_LEFT, _pad_axis(JOY_AXIS_LEFT_X, -1))).is_true()
	assert_bool(_has(FlightControls.STEER_RIGHT, _pad_axis(JOY_AXIS_LEFT_X, 1))).is_true()
	# Pull back to climb, push forward to dive.
	assert_bool(_has(FlightControls.NOSE_UP, _pad_axis(JOY_AXIS_LEFT_Y, 1))).is_true()
	assert_bool(_has(FlightControls.NOSE_DOWN, _pad_axis(JOY_AXIS_LEFT_Y, -1))).is_true()


func test_a_boosts_and_b_airbrakes() -> void:
	assert_bool(_has(FlightControls.BOOST, _pad_button(JOY_BUTTON_A))).is_true()
	assert_bool(_has(FlightControls.AIRBRAKE, _pad_button(JOY_BUTTON_B))).is_true()


func test_shift_boosts_and_ctrl_airbrakes() -> void:
	assert_bool(_has(FlightControls.BOOST, _key(KEY_SHIFT))).is_true()
	assert_bool(_has(FlightControls.AIRBRAKE, _key(KEY_CTRL))).is_true()


func test_right_stick_looks_around() -> void:
	assert_bool(_has(FlightControls.LOOK_LEFT, _pad_axis(JOY_AXIS_RIGHT_X, -1))).is_true()
	assert_bool(_has(FlightControls.LOOK_RIGHT, _pad_axis(JOY_AXIS_RIGHT_X, 1))).is_true()
	assert_bool(_has(FlightControls.LOOK_UP, _pad_axis(JOY_AXIS_RIGHT_Y, -1))).is_true()
	assert_bool(_has(FlightControls.LOOK_DOWN, _pad_axis(JOY_AXIS_RIGHT_Y, 1))).is_true()


func test_middle_mouse_holds_free_look() -> void:
	var mmb := InputEventMouseButton.new()
	mmb.button_index = MOUSE_BUTTON_MIDDLE
	assert_bool(_has(FlightControls.FREE_LOOK, mmb)).is_true()


func test_ensure_actions_keeps_existing_remapped_bindings() -> void:
	InputMap.action_erase_events(FlightControls.BOOST)
	InputMap.action_add_event(FlightControls.BOOST, _key(KEY_SPACE))
	FlightControls.ensure_actions()
	assert_bool(_has(FlightControls.BOOST, _key(KEY_SPACE))).is_true()
	assert_bool(_has(FlightControls.BOOST, _key(KEY_SHIFT))).is_false()
	# Restore the defaults for the other tests.
	InputMap.erase_action(FlightControls.BOOST)
	FlightControls.ensure_actions()


# --- Reading the controls --------------------------------------------------------

func test_stick_and_buttons_become_flight_input() -> void:
	var controls := _controls()
	Input.action_press(FlightControls.STEER_RIGHT, 0.5)
	Input.action_press(FlightControls.NOSE_UP, 1.0)
	Input.action_press(FlightControls.BOOST)
	var input := controls.read_flight(0.0)
	assert_float(input.steer.x).is_equal_approx(0.5, 0.01)
	assert_float(input.steer.y).is_equal_approx(1.0, 0.01)
	assert_bool(input.boost).is_true()
	assert_bool(input.airbrake).is_false()


func test_mouse_motion_steers_toward_the_cursor() -> void:
	var controls := _controls()
	controls._unhandled_input(_mouse_motion(Vector2(40, -40)))  # right and up
	var input := controls.read_flight(0.0)
	assert_float(input.steer.x).is_greater(0.0)
	assert_float(input.steer.y).is_greater(0.0)  # cursor up means nose up


func test_mouse_steer_is_limited_to_full_deflection() -> void:
	var controls := _controls()
	controls._unhandled_input(_mouse_motion(Vector2(100000, 0)))
	assert_float(controls.read_flight(0.0).steer.x).is_equal_approx(1.0, 0.001)


func test_mouse_steer_recentres_as_the_plane_follows_it() -> void:
	var controls := _controls()
	controls._unhandled_input(_mouse_motion(Vector2(80, 0)))
	var first := controls.read_flight(0.0).steer.x
	for i in 120:
		controls.read_flight(1.0 / 60.0)
	assert_float(controls.read_flight(0.0).steer.x).is_less(first * 0.2)


func test_mouse_looks_around_while_free_look_is_held_and_snaps_back_on_release() -> void:
	var controls := _controls()
	Input.action_press(FlightControls.FREE_LOOK)
	controls._unhandled_input(_mouse_motion(Vector2(60, 0)))
	assert_float(controls.read_look().x).is_greater(0.0)
	assert_float(controls.read_flight(0.0).steer.x).is_equal(0.0)  # not steering
	Input.action_release(FlightControls.FREE_LOOK)
	assert_vector(controls.read_look()).is_equal(Vector2.ZERO)


func test_right_stick_becomes_look_input() -> void:
	var controls := _controls()
	Input.action_press(FlightControls.LOOK_LEFT, 1.0)
	assert_float(controls.read_look().x).is_equal_approx(-1.0, 0.01)
