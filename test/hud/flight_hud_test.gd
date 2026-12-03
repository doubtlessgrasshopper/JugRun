# Flight HUD: the map-edge warning with its countdown, and the boost meter.
extends GdUnitTestSuite

const TUNING_PATH := "res://data/flight/p47_flight_tuning.tres"


func _hud() -> FlightHud:
	var hud: FlightHud = auto_free(FlightHud.new())
	add_child(hud)
	return hud


func _model_at(position: Vector3) -> FlightModel:
	var model := FlightModel.new(load(TUNING_PATH))
	model.position = position
	return model


func _fly(model: FlightModel, seconds: float) -> void:
	var input := FlightInput.new()
	for i in int(round(seconds * 60.0)):
		model.step(input, 1.0 / 60.0)


func test_no_edge_warning_inside_the_map() -> void:
	var hud := _hud()
	hud.refresh(_model_at(Vector3(0, 500, 0)))
	assert_bool(hud.edge_warning_visible()).is_false()


func test_edge_warning_counts_down_outside_the_map() -> void:
	var hud := _hud()
	var model := _model_at(Vector3(0, 500, -2010))
	_fly(model, 1.5)  # 3.5 s left, shown rounded up
	hud.refresh(model)
	assert_bool(hud.edge_warning_visible()).is_true()
	assert_str(hud.edge_warning_text()).contains("4")


func test_edge_warning_says_when_the_plane_is_turning_back() -> void:
	var hud := _hud()
	var model := _model_at(Vector3(0, 500, -2010))
	_fly(model, 5.5)
	hud.refresh(model)
	assert_str(hud.edge_warning_text().to_upper()).contains("TURNING BACK")


func test_boost_meter_shows_the_model_meter() -> void:
	var hud := _hud()
	var model := _model_at(Vector3(0, 500, 0))
	model.boost_meter = 0.25
	hud.refresh(model)
	assert_float(hud.boost_fraction()).is_equal_approx(0.25, 0.001)
