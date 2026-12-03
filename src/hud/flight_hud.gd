class_name FlightHud
extends CanvasLayer
## Minimal flight HUD for M1: speed, altitude, boost meter, and the map-edge
## warning. The full HUD (spec §5) comes later.

## The plane to show. Leave empty to drive the HUD with refresh() instead.
@export var plane: PlaneController

var _readout: Label
var _boost_bar: ProgressBar
var _edge_warning: Label


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_readout = _label(Color(0.95, 0.95, 0.85), 20)
	_readout.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_readout.position = Vector2(24, -96)
	root.add_child(_readout)

	_boost_bar = ProgressBar.new()
	_boost_bar.max_value = 1.0
	_boost_bar.show_percentage = false
	_boost_bar.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_boost_bar.position = Vector2(24, -40)
	_boost_bar.size = Vector2(200, 14)
	root.add_child(_boost_bar)

	_edge_warning = _label(Color(1.0, 0.75, 0.2), 30)
	_edge_warning.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_edge_warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_edge_warning.position = Vector2(-300, 120)
	_edge_warning.size = Vector2(600, 80)
	_edge_warning.visible = false
	root.add_child(_edge_warning)


func _process(_delta: float) -> void:
	if plane and plane.model:
		refresh(plane.model)


## Shows the given flight state. Called every frame when `plane` is set.
func refresh(model: FlightModel) -> void:
	_readout.text = "SPD %d m/s   ALT %d m" % [roundi(model.speed), roundi(model.position.y)]
	_boost_bar.value = model.boost_meter
	_edge_warning.visible = model.is_outside_map()
	if model.is_turning_back():
		_edge_warning.text = "LEAVING THE BATTLE AREA\nTURNING BACK"
	else:
		_edge_warning.text = "LEAVING THE BATTLE AREA\nTurning back in %d" % ceili(model.edge_time_remaining())


## Read-backs of what the HUD is showing.
func edge_warning_visible() -> bool:
	return _edge_warning.visible


func edge_warning_text() -> String:
	return _edge_warning.text


func boost_fraction() -> float:
	return _boost_bar.value


func _label(colour: Color, font_size: int) -> Label:
	var label := Label.new()
	label.add_theme_color_override("font_color", colour)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	label.add_theme_font_size_override("font_size", font_size)
	return label
