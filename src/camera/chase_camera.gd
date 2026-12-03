class_name ChaseCamera
extends Camera3D
## Chase camera for the plane (spec §4.2). The maths lives in ChaseRig; this node
## feeds it the plane's state and the pilot's free look each frame.

@export var plane: PlaneController
@export var controls: FlightControls
@export var tuning: ChaseCameraTuning = preload("res://data/camera/chase_camera_tuning.tres")

var rig: ChaseRig


func _ready() -> void:
	rig = ChaseRig.new(tuning)
	# Run after the plane has moved this frame, so the camera never trails a frame.
	process_priority = plane.process_priority + 1 if plane else 1
	if plane and plane.model:
		rig.reset(plane.model.yaw, plane.model.pitch)
		_update(0.0)


func _process(delta: float) -> void:
	_update(delta)


func _update(delta: float) -> void:
	if not plane or not plane.model:
		return
	var look := controls.read_look() if controls else Vector2.ZERO
	global_transform = rig.update(
		plane.model.position, plane.model.yaw, plane.model.pitch, look, delta)


## Jumps straight behind the plane, with no lag or free look.
func snap_to_plane() -> void:
	rig.reset(plane.model.yaw, plane.model.pitch)
	_update(0.0)
