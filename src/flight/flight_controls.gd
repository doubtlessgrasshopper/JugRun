class_name FlightControls
extends Node
## Reads the pilot's controls (spec §4.3) and turns them into a FlightInput for
## the plane and a look vector for the chase camera.
##
## Every binding is an InputMap action, so all of them can be remapped. Defaults:
## - Controller: left stick steers (pull back to climb), A boosts, B airbrakes,
##   right stick looks around.
## - Keyboard and mouse: the mouse steers toward a virtual cursor that recentres
##   as the plane follows it, Shift boosts, Ctrl airbrakes, and holding the middle
##   mouse button turns the mouse into free look.

const STEER_LEFT := &"flight_steer_left"
const STEER_RIGHT := &"flight_steer_right"
const NOSE_UP := &"flight_nose_up"
const NOSE_DOWN := &"flight_nose_down"
const BOOST := &"flight_boost"
const AIRBRAKE := &"flight_airbrake"
const LOOK_LEFT := &"look_left"
const LOOK_RIGHT := &"look_right"
const LOOK_UP := &"look_up"
const LOOK_DOWN := &"look_down"
const FREE_LOOK := &"look_free_hold"

const ALL_ACTIONS: Array[StringName] = [
	STEER_LEFT, STEER_RIGHT, NOSE_UP, NOSE_DOWN, BOOST, AIRBRAKE,
	LOOK_LEFT, LOOK_RIGHT, LOOK_UP, LOOK_DOWN, FREE_LOOK,
]

const STICK_DEADZONE := 0.15

## Pixels of mouse travel from centre for full steer.
@export var mouse_steer_radius := 200.0
## How fast the virtual cursor drifts back to centre (1/s) as the plane turns to it.
@export var mouse_recentre_rate := 1.5
## Pixels of mouse travel for full free-look deflection.
@export var mouse_look_range := 300.0
## Mouse motion only counts while the mouse is captured by the game window.
## Escape frees the mouse; clicking in the window captures it again.
@export var mouse_needs_capture := true

var _mouse_offset := Vector2.ZERO
var _mouse_look := Vector2.ZERO


func _ready() -> void:
	ensure_actions()
	if mouse_needs_capture:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if mouse_needs_capture:
		if event.is_action_pressed(&"ui_cancel"):
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			return
		if event is InputEventMouseButton and event.pressed \
				and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			return
	if event is InputEventMouseMotion and _mouse_active():
		var motion: Vector2 = event.relative
		if Input.is_action_pressed(FREE_LOOK):
			_mouse_look = (_mouse_look + motion / mouse_look_range).clampf(-1.0, 1.0)
		else:
			_mouse_offset = (_mouse_offset + motion).limit_length(mouse_steer_radius)


## The flight controls for this frame. `delta` lets the mouse cursor recentre.
func read_flight(delta: float) -> FlightInput:
	var mouse_steer := Vector2(_mouse_offset.x, -_mouse_offset.y) / mouse_steer_radius
	_mouse_offset *= exp(-mouse_recentre_rate * delta)
	var stick := Vector2(
		Input.get_axis(STEER_LEFT, STEER_RIGHT),
		Input.get_axis(NOSE_DOWN, NOSE_UP),
	)
	var input := FlightInput.new()
	input.steer = (stick + mouse_steer).clampf(-1.0, 1.0)
	input.boost = Input.is_action_pressed(BOOST)
	input.airbrake = Input.is_action_pressed(AIRBRAKE)
	return input


## Free-look deflection, each axis -1..1: x right, y down. Zero when released,
## which is what makes the camera snap back.
func read_look() -> Vector2:
	if not Input.is_action_pressed(FREE_LOOK):
		_mouse_look = Vector2.ZERO
	var stick := Input.get_vector(LOOK_LEFT, LOOK_RIGHT, LOOK_UP, LOOK_DOWN)
	return (stick + _mouse_look).clampf(-1.0, 1.0)


func _mouse_active() -> bool:
	return not mouse_needs_capture or Input.mouse_mode == Input.MOUSE_MODE_CAPTURED


## Adds the default bindings for any flight action that doesn't exist yet, so
## bindings the player has remapped are left alone.
static func ensure_actions() -> void:
	_ensure(STEER_LEFT, [_axis(JOY_AXIS_LEFT_X, -1.0)])
	_ensure(STEER_RIGHT, [_axis(JOY_AXIS_LEFT_X, 1.0)])
	_ensure(NOSE_UP, [_axis(JOY_AXIS_LEFT_Y, 1.0)])
	_ensure(NOSE_DOWN, [_axis(JOY_AXIS_LEFT_Y, -1.0)])
	_ensure(BOOST, [_button(JOY_BUTTON_A), _key(KEY_SHIFT)])
	_ensure(AIRBRAKE, [_button(JOY_BUTTON_B), _key(KEY_CTRL)])
	_ensure(LOOK_LEFT, [_axis(JOY_AXIS_RIGHT_X, -1.0)])
	_ensure(LOOK_RIGHT, [_axis(JOY_AXIS_RIGHT_X, 1.0)])
	_ensure(LOOK_UP, [_axis(JOY_AXIS_RIGHT_Y, -1.0)])
	_ensure(LOOK_DOWN, [_axis(JOY_AXIS_RIGHT_Y, 1.0)])
	var middle_mouse := InputEventMouseButton.new()
	middle_mouse.button_index = MOUSE_BUTTON_MIDDLE
	_ensure(FREE_LOOK, [middle_mouse])


static func _ensure(action: StringName, events: Array) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action, STICK_DEADZONE)
	for event: InputEvent in events:
		InputMap.action_add_event(action, event)


static func _axis(axis: JoyAxis, direction: float) -> InputEventJoypadMotion:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = direction
	return event


static func _button(button: JoyButton) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	return event


static func _key(keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	return event
