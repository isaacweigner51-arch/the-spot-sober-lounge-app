@tool
extends EditorPlugin
var exporter: EditorExportPlugin
func _enter_tree() -> void:
	exporter = SpotCalendarExport.new()
	add_export_plugin(exporter)
func _exit_tree() -> void:
	if exporter != null:
		remove_export_plugin(exporter)
	exporter = null
class SpotCalendarExport extends EditorExportPlugin:
	func _get_name() -> String:
		return "SpotCalendar"
	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid
	func _get_android_libraries(_platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
		var file := "res://addons/spot_calendar/bin/SpotCalendar-" + ("debug" if debug else "release") + ".aar"
		if not FileAccess.file_exists(file):
			push_error("Build SpotCalendar for Android before exporting: " + file)
		return PackedStringArray([file])
