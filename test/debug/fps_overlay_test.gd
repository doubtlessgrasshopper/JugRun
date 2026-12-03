# The FPS overlay is hidden by default and can be toggled from keyboard or controller.
extends GdUnitTestSuite

const OverlayScript := preload("res://src/debug/fps_overlay.gd")


func test_overlay_starts_hidden() -> void:
	var overlay: CanvasLayer = auto_free(OverlayScript.new())
	add_child(overlay)
	assert_bool(overlay.visible).is_false()


func test_toggle_action_is_bound_to_f3_and_controller_back() -> void:
	var overlay: CanvasLayer = auto_free(OverlayScript.new())
	add_child(overlay)
	var key := InputEventKey.new()
	key.physical_keycode = KEY_F3
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_BACK
	assert_bool(InputMap.action_has_event(OverlayScript.TOGGLE_ACTION, key)).is_true()
	assert_bool(InputMap.action_has_event(OverlayScript.TOGGLE_ACTION, pad)).is_true()


func test_toggle_action_shows_then_hides_overlay() -> void:
	var overlay: CanvasLayer = auto_free(OverlayScript.new())
	add_child(overlay)
	var press := InputEventAction.new()
	press.action = OverlayScript.TOGGLE_ACTION
	press.pressed = true
	overlay._unhandled_input(press)
	assert_bool(overlay.visible).is_true()
	overlay._unhandled_input(press)
	assert_bool(overlay.visible).is_false()
