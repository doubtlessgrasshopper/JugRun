# Chase camera (spec §4.2): behind and slightly above the plane, lagging a little
# on turns, tilting down in dives, with free look that snaps back on release.
extends GdUnitTestSuite

const DT := 1.0 / 60.0
const PLANE_POS := Vector3(100, 500, -200)
const TUNING_PATH := "res://data/camera/chase_camera_tuning.tres"


func _rig() -> ChaseRig:
	var rig := ChaseRig.new(load(TUNING_PATH))
	rig.reset(0.0, 0.0)
	return rig


func _run(rig: ChaseRig, yaw: float, pitch: float, look: Vector2, seconds: float) -> Transform3D:
	var xform := Transform3D()
	for i in int(round(seconds / DT)):
		xform = rig.update(PLANE_POS, yaw, pitch, look, DT)
	return xform


static func _heading(xform: Transform3D) -> Vector3:
	return -xform.basis.z


func test_sits_behind_and_above_the_plane_looking_forward() -> void:
	var xform := _run(_rig(), 0.0, 0.0, Vector2.ZERO, 0.5)
	var offset := xform.origin - PLANE_POS
	assert_float(offset.z).is_greater(10.0)  # behind (plane faces -Z)
	assert_float(offset.y).is_greater(1.0)  # slightly above
	assert_float(offset.x).is_equal_approx(0.0, 0.01)
	assert_float(_heading(xform).z).is_less(-0.9)


func test_lags_behind_a_turn_then_catches_up() -> void:
	var rig := _rig()
	var turned := deg_to_rad(90.0)  # plane now faces -X
	var first := _run(rig, turned, 0.0, Vector2.ZERO, DT)
	assert_float(_heading(first).x).is_greater(-0.5)  # still mostly facing -Z
	var later := _run(rig, turned, 0.0, Vector2.ZERO, 3.0)
	assert_float(_heading(later).x).is_less(-0.95)


func test_tilts_down_to_follow_a_dive() -> void:
	var level := _run(_rig(), 0.0, 0.0, Vector2.ZERO, 3.0)
	var diving := _run(_rig(), 0.0, deg_to_rad(-60.0), Vector2.ZERO, 3.0)
	assert_float(_heading(diving).y).is_less(_heading(level).y - 0.3)
	# Climbs don't tilt the camera up.
	var climbing := _run(_rig(), 0.0, deg_to_rad(45.0), Vector2.ZERO, 3.0)
	assert_float(_heading(climbing).y).is_equal_approx(_heading(level).y, 0.01)


func test_free_look_turns_the_view() -> void:
	var xform := _run(_rig(), 0.0, 0.0, Vector2(1, 0), 1.0)  # look right
	assert_float(_heading(xform).x).is_greater(0.5)


func test_free_look_snaps_back_when_released() -> void:
	var rig := _rig()
	_run(rig, 0.0, 0.0, Vector2(1, 0), 1.0)
	var released := _run(rig, 0.0, 0.0, Vector2.ZERO, 0.5)
	assert_float(_heading(released).x).is_equal_approx(0.0, 0.02)


func test_camera_distance_comes_from_tuning_data() -> void:
	var tuning: ChaseCameraTuning = load(TUNING_PATH).duplicate()
	tuning.distance = 40.0
	var rig := ChaseRig.new(tuning)
	rig.reset(0.0, 0.0)
	var xform := _run(rig, 0.0, 0.0, Vector2.ZERO, 0.5)
	assert_float(xform.origin.z - PLANE_POS.z).is_greater(35.0)
