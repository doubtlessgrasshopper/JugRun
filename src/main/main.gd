extends Node3D
## Skeleton scene: the P-47 flies straight and level over the ground, with a
## chase camera. Real flight replaces this in the flight ticket.

@export var cruise_speed := 120.0  ## m/s, the spec's starting cruise value
@export var altitude := 150.0
## The ground is finite, so the plane loops back after this distance.
@export var loop_distance := 4000.0
@export var camera_offset := Vector3(0, 4.5, 18.0)

@onready var _plane: Node3D = $P47
@onready var _camera: Camera3D = $ChaseCamera


func _ready() -> void:
	_plane.position = Vector3(0, altitude, loop_distance * 0.5)
	_update_camera()


func _process(delta: float) -> void:
	_plane.position.z -= cruise_speed * delta
	if _plane.position.z < -loop_distance * 0.5:
		_plane.position.z += loop_distance
	_update_camera()


func _update_camera() -> void:
	_camera.position = _plane.position + camera_offset
	_camera.look_at(_plane.position + Vector3(0, 1.5, -20.0))
