# The main scene flies the P-47 with the flight model and keeps the chase camera on it.
extends GdUnitTestSuite

const MAIN_SCENE := "res://scenes/main.tscn"


func _runner() -> GdUnitSceneRunner:
	var runner := scene_runner(MAIN_SCENE)
	# Leave the mouse uncaptured so the controls ignore it: the scene runner warps
	# the pointer, and on a real display that motion would steer the plane.
	var controls: FlightControls = runner.find_child("FlightControls")
	controls.mouse_needs_capture = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	return runner


func test_plane_flies_forward_on_its_own() -> void:
	var runner := _runner()
	var plane: PlaneController = runner.find_child("Plane")
	plane.controls = null  # no pilot input at all
	var start := plane.global_position
	await runner.simulate_frames(30, 16)
	assert_float(plane.global_position.z).is_less(start.z - 10.0)
	assert_float(plane.model.speed).is_equal_approx(120.0, 0.5)


func test_camera_follows_behind_the_plane() -> void:
	var runner := _runner()
	var plane: PlaneController = runner.find_child("Plane")
	var camera: Camera3D = runner.find_child("ChaseCamera")
	await runner.simulate_frames(30, 16)
	assert_bool(camera.current).is_true()
	var offset := camera.global_position - plane.global_position
	assert_float(offset.z).is_greater(5.0)
	assert_float(offset.length()).is_less(40.0)
