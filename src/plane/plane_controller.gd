class_name PlaneController
extends Node3D
## Flies this node with a FlightModel driven by the pilot's FlightControls.
## The node's starting position and heading are where the plane begins.

@export var tuning: FlightTuning = preload("res://data/flight/p47_flight_tuning.tres")
@export var controls: FlightControls
## Ground height under the plane. The M1 test map is flat; generated terrain
## will replace this with a height query.
@export var ground_height := 0.0

var model: FlightModel


func _ready() -> void:
	model = FlightModel.new(tuning)
	model.position = global_position
	model.yaw = global_rotation.y
	_apply_model()


func _process(delta: float) -> void:
	var input := controls.read_flight(delta) if controls else FlightInput.new()
	model.step(input, delta, ground_height)
	_apply_model()


func _apply_model() -> void:
	global_transform = Transform3D(model.get_basis(), model.position)


## Starts the plane afresh at `start`, level and at cruise speed, facing `yaw`.
func restart_at(start: Vector3, yaw := 0.0) -> void:
	model = FlightModel.new(tuning)
	model.position = start
	model.yaw = yaw
	_apply_model()
