class_name FlightTuning
extends Resource
## Tuning values for arcade flight (spec §4.1). Edit the .tres in
## res://data/flight/ to rebalance; no code changes needed.

@export_group("Speed (m/s)")
@export var cruise_speed := 120.0
@export var boost_speed := 160.0
@export var airbrake_speed := 80.0
@export var max_dive_speed := 200.0

@export_group("Speed response (m/s²)")
## How fast the engine brings the plane up to its target speed.
@export var throttle_acceleration := 25.0
## How fast excess speed bleeds off when not diving.
@export var overspeed_drag := 10.0
## How fast the airbrake sheds speed.
@export var airbrake_drag := 40.0
## Speed gained per second in a vertical dive; scaled by the sine of the dive angle.
## In a climb the same amount is lost, which is what bleeds a dive's speed away.
@export var dive_acceleration := 35.0

@export_group("Boost meter")
## Seconds of boost from a full meter.
@export var boost_duration := 4.0
## Seconds to refill an empty meter.
@export var boost_refill_time := 6.0
## Seconds after letting go of boost before the meter starts refilling.
@export var boost_refill_delay := 1.0

@export_group("Handling (degrees, degrees/s)")
@export var pitch_rate := 60.0
@export var turn_rate := 55.0
@export var max_climb_angle := 70.0
@export var max_dive_angle := 80.0
## Visual bank at full steer; the turn itself comes from turn_rate.
@export var max_bank := 60.0
## How quickly the bank follows the stick (1/s).
@export var bank_response := 4.0

@export_group("Altitude (m)")
## Minimum height above the ground; the plane cannot go lower.
@export var min_altitude := 15.0
## Hard ceiling, measured from y = 0.
@export var ceiling := 1500.0
## Depth of the band under the ceiling where the plane is pushed back down.
@export var ceiling_push_band := 50.0
## Nose-down attitude the ceiling eases the plane toward.
@export var ceiling_push_angle := 10.0
@export var ceiling_push_rate := 30.0
## How quickly the nose is lifted when the plane is held at minimum height.
@export var floor_pullup_rate := 90.0

@export_group("Map edge")
## Half the width of the square play area, centred on the origin (4 km map).
@export var map_half_extent := 2000.0
## Seconds past the edge before the plane turns back on its own.
@export var edge_turn_back_delay := 5.0
@export var turn_back_rate := 60.0
