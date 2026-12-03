# Guards ADR-0003: game code never calls a store SDK directly.
# Only store plug-ins under res://src/platform/stores/ may reference one.
extends GdUnitTestSuite

const SCAN_ROOT := "res://src"
const ALLOWED_DIR := "res://src/platform/stores/"
# Identifiers used by common Godot store integrations (GodotSteam, EOS, GOG Galaxy),
# either as direct member access (Steam.foo) or as a looked-up singleton name ("Steam").
const SDK_NAMES := "Steam|GodotSteam|EOS|IEOS|EOSG|GOGGalaxy|Galaxy"
const SDK_PATTERN := "\\b(" + SDK_NAMES + ")\\s*\\.|[\"'](" + SDK_NAMES + ")[\"']"


func test_no_game_code_references_a_store_sdk() -> void:
	var offenders: Array[String] = []
	for path in _gd_files(SCAN_ROOT):
		if path.begins_with(ALLOWED_DIR):
			continue
		if _references_store_sdk(FileAccess.get_file_as_string(path)):
			offenders.append(path)
	assert_array(offenders).is_empty()


func test_detects_direct_sdk_access() -> void:
	assert_bool(_references_store_sdk("func f():\n\tSteam.run_callbacks()")).is_true()


func test_detects_singleton_lookup() -> void:
	assert_bool(_references_store_sdk("var s = Engine.get_singleton(\"Steam\")")).is_true()


func test_ignores_comments_mentioning_stores() -> void:
	assert_bool(_references_store_sdk("# Ships on Steam. Also Epic and GOG.")).is_false()


func _references_store_sdk(source: String) -> bool:
	var regex := RegEx.create_from_string(SDK_PATTERN)
	for line in source.split("\n"):
		var code := line.get_slice("#", 0)  # drop trailing comments
		if regex.search(code) != null:
			return true
	return false


func test_scan_finds_game_scripts() -> void:
	# Protects the guard above from silently scanning nothing.
	assert_array(_gd_files(SCAN_ROOT)).is_not_empty()


func _gd_files(dir_path: String) -> Array[String]:
	var found: Array[String] = []
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return found
	for file in dir.get_files():
		if file.ends_with(".gd"):
			found.append(dir_path.path_join(file))
	for sub in dir.get_directories():
		found.append_array(_gd_files(dir_path.path_join(sub)))
	return found
