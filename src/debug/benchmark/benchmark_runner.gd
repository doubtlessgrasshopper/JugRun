class_name BenchmarkRunner
extends Node
## Scripted benchmark flight for checking frame rate on real hardware (spec §7).
##
## Start it by launching the game with `-- --benchmark` (in Steam: put
## `-- --benchmark` in the launch options). Optional: `--benchmark-laps=N`
## (default 2, about 5 minutes, long enough for the Steam Deck to heat up) and
## `--benchmark-quit` to close the game when done. In debug builds F5, or both
## stick clicks together on a controller, also starts it.
##
## A BenchmarkPilot flies the plane along a fixed BenchmarkRoute while every
## frame's real duration is recorded. The results are written as JSON to
## user://benchmarks/, printed, and shown on screen; then the plane is handed
## back to the player.

signal finished(report: Dictionary, path: String)

const ARG_RUN := "--benchmark"
const ARG_LAPS := "--benchmark-laps="
const ARG_QUIT := "--benchmark-quit"
const HOTKEY_ACTION := &"debug_run_benchmark"

@export var plane: PlaneController
@export var camera: ChaseCamera

## Where reports go. On Linux and the Steam Deck, user:// is
## ~/.local/share/godot/app_userdata/JugRun/.
var results_dir := "user://benchmarks"

var _pilot: BenchmarkPilot
var _player_controls: FlightControls
var _quit_when_done := false
var _last_ticks := 0
var _overall: FrameStats
var _segments := {}
var _laps := 0
var _results_layer: CanvasLayer


func _ready() -> void:
	# Run before the plane each frame, so the pilot moves on before it is read.
	process_priority = -10
	var options := parse_args(OS.get_cmdline_user_args())
	_quit_when_done = options.quit
	if options.run:
		start.call_deferred(BenchmarkRoute.standard(options.laps), options.laps)
	if OS.is_debug_build():
		_ensure_hotkey()


func _input(event: InputEvent) -> void:
	if is_running():
		return
	if _results_layer and (event is InputEventKey or event is InputEventJoypadButton) \
			and event.is_pressed():
		_results_layer.visible = false
	if not OS.is_debug_build():
		return
	var chord: bool = event is InputEventJoypadButton and event.pressed \
		and Input.is_joy_button_pressed(event.device, JOY_BUTTON_LEFT_STICK) \
		and Input.is_joy_button_pressed(event.device, JOY_BUTTON_RIGHT_STICK)
	if chord or event.is_action_pressed(HOTKEY_ACTION):
		start(BenchmarkRoute.standard(2), 2)
		get_viewport().set_input_as_handled()


func is_running() -> bool:
	return _pilot != null


## Takes the controls and flies `route` from its start position.
func start(route: BenchmarkRoute, laps := 1) -> void:
	if is_running():
		return
	_laps = laps
	_overall = FrameStats.new()
	_segments = {}
	if _results_layer:
		_results_layer.visible = false

	_pilot = BenchmarkPilot.new()
	_pilot.name = "BenchmarkPilot"
	_pilot.route = route
	_pilot.plane = plane
	add_child(_pilot)
	_player_controls = plane.controls
	plane.controls = _pilot
	camera.controls = _pilot
	plane.restart_at(BenchmarkRoute.START_POSITION)
	camera.snap_to_plane()
	_last_ticks = Time.get_ticks_usec()
	print("Benchmark started: %d lap(s), %.0f s" % [laps, route.total_duration()])


func _process(delta: float) -> void:
	if not is_running():
		return
	var now := Time.get_ticks_usec()
	# Real wall-clock frame time: the engine's delta is smoothed, which would hide hitches.
	var frame_seconds := (now - _last_ticks) / 1_000_000.0
	_last_ticks = now
	var segment := _pilot.current_segment()
	if segment.measured:
		_overall.add_frame(frame_seconds)
		if not _segments.has(segment.name):
			_segments[segment.name] = FrameStats.new()
		_segments[segment.name].add_frame(frame_seconds)
	_pilot.advance(delta)
	if _pilot.is_finished():
		_finish()


func _finish() -> void:
	plane.controls = _player_controls
	camera.controls = _player_controls
	_pilot.queue_free()
	_pilot = null

	var report := build_report(_overall, _segments, _laps)
	var path := write_report(report)
	var summary := format_summary(report)
	print(summary)
	print("Benchmark report: ", path)
	_show_results(summary + "\n\nSaved to " + path + "\nPress any button to close")
	finished.emit(report, path)
	if _quit_when_done:
		get_tree().quit()


## Writes `report` as JSON into results_dir and returns the file's real path.
func write_report(report: Dictionary) -> String:
	DirAccess.make_dir_recursive_absolute(results_dir)
	var stamp := Time.get_datetime_string_from_system().replace(":", "-")
	var path := results_dir.path_join("benchmark_%s.json" % stamp)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("Could not write benchmark report to %s" % path)
		return ""
	file.store_string(JSON.stringify(report, "  ", false))
	return ProjectSettings.globalize_path(path)


static func parse_args(args: PackedStringArray) -> Dictionary:
	var options := {run = false, laps = 2, quit = false}
	for arg in args:
		if arg == ARG_RUN:
			options.run = true
		elif arg == ARG_QUIT:
			options.quit = true
		elif arg.begins_with(ARG_LAPS):
			var laps := arg.trim_prefix(ARG_LAPS)
			options.laps = maxi(laps.to_int(), 1) if laps.is_valid_int() else 1
	return options


static func build_report(overall: FrameStats, segments: Dictionary, laps: int) -> Dictionary:
	var per_segment := {}
	for segment_name: StringName in segments:
		per_segment[String(segment_name)] = segments[segment_name].to_dict()
	return {
		"system": _system_info(),
		"laps": laps,
		"overall": overall.to_dict(),
		"segments": per_segment,
	}


static func format_summary(report: Dictionary) -> String:
	var lines := PackedStringArray()
	var system: Dictionary = report.system
	lines.append("BENCHMARK  %s  |  %s  |  %s" % [system.date, system.gpu, system.resolution])
	lines.append(_stats_line("Overall", report.overall))
	var worst_name := ""
	var worst_low := INF
	for segment_name: String in report.segments:
		var stats: Dictionary = report.segments[segment_name]
		lines.append(_stats_line(segment_name, stats))
		if stats.low_1pct_fps < worst_low:
			worst_low = stats.low_1pct_fps
			worst_name = segment_name
	if worst_name:
		lines.append("Worst segment: %s (1%% low %.1f fps)" % [worst_name, worst_low])
	return "\n".join(lines)


static func _stats_line(label: String, stats: Dictionary) -> String:
	return "%-18s avg %5.1f  1%% low %5.1f  min %5.1f fps  |  <60: %d  <40: %d frames" % [
		label, stats.avg_fps, stats.low_1pct_fps, stats.min_fps,
		stats.frames_below_60fps, stats.frames_below_40fps,
	]


static func _system_info() -> Dictionary:
	var size := DisplayServer.window_get_size()
	return {
		"date": Time.get_datetime_string_from_system(),
		"godot": Engine.get_version_info().string,
		"os": "%s %s" % [OS.get_name(), OS.get_distribution_name()],
		"cpu": OS.get_processor_name(),
		"gpu": RenderingServer.get_video_adapter_name(),
		"resolution": "%dx%d" % [size.x, size.y],
		"vsync": DisplayServer.window_get_vsync_mode(),
		"max_fps": Engine.max_fps,
		"debug_build": OS.is_debug_build(),
	}


func _show_results(text: String) -> void:
	if not _results_layer:
		_results_layer = CanvasLayer.new()
		_results_layer.layer = 90
		var panel := PanelContainer.new()
		panel.position = Vector2(40, 40)
		var label := Label.new()
		label.name = "Text"
		label.add_theme_font_size_override("font_size", 16)
		var mono := SystemFont.new()  # the results are laid out in columns
		mono.font_names = PackedStringArray(["DejaVu Sans Mono", "Consolas", "monospace"])
		label.add_theme_font_override("font", mono)
		panel.add_child(label)
		_results_layer.add_child(panel)
		add_child(_results_layer)
	_results_layer.find_child("Text", true, false).text = text
	_results_layer.visible = true


static func _ensure_hotkey() -> void:
	if InputMap.has_action(HOTKEY_ACTION):
		return
	InputMap.add_action(HOTKEY_ACTION)
	var key := InputEventKey.new()
	key.physical_keycode = KEY_F5
	InputMap.action_add_event(HOTKEY_ACTION, key)
