class_name ChaseCameraTuning
extends Resource
## Tuning values for the chase camera (spec §4.2). Edit the .tres in
## res://data/camera/ to rebalance; no code changes needed.

## Distance behind the plane, in metres.
@export var distance := 18.0
## Height above the plane's line of flight, in metres.
@export var height := 4.5
## The camera always looks this many degrees down, so targets ahead stay in view.
@export var base_pitch := -5.0
## How quickly the camera swings round after the plane (1/s). Lower lags more.
@export var follow_rate := 4.0
## Share of a dive's angle the camera tilts down to follow (0..1).
@export_range(0.0, 1.0) var dive_tilt := 0.6
## Free look at full deflection, in degrees.
@export var look_yaw_max := 120.0
@export var look_pitch_max := 50.0
## How quickly free look moves and snaps back (1/s).
@export var look_rate := 12.0
