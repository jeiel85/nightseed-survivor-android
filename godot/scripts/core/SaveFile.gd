class_name SaveFile
extends RefCounted

## Crash-safe JSON save files for user://.
##
## write_json() never truncates the live file in place: it writes `<path>.tmp`,
## moves the current file to `<path>.bak` (only if it still parses — a damaged
## file never replaces a good backup), then renames the tmp file over it.
## If the process dies at any point, either the previous file, its .bak copy,
## or the new file is intact. read_json_dict() falls back to the .bak copy when
## the main file is missing or does not parse (power loss, full disk), instead
## of silently starting from an empty save that the next write would persist.

const TMP_SUFFIX := ".tmp"
const BAK_SUFFIX := ".bak"

static func write_json(path: String, data: Dictionary) -> bool:
	var tmp := path + TMP_SUFFIX
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_warning("SaveFile: cannot open %s (error %d)" % [tmp, FileAccess.get_open_error()])
		return false
	f.store_string(JSON.stringify(data))
	var write_err := f.get_error()
	f.close()
	if write_err != OK:
		push_warning("SaveFile: write to %s failed (error %d)" % [tmp, write_err])
		DirAccess.remove_absolute(tmp)
		return false
	if FileAccess.file_exists(path):
		var bak := path + BAK_SUFFIX
		if not (_parse_file(path) is Dictionary):
			# The live file is damaged (read_json_dict() has been serving the
			# .bak copy). Do not promote it over the good backup: if the
			# process died before the rename below, neither file would parse.
			DirAccess.remove_absolute(path)
		else:
			if FileAccess.file_exists(bak):
				DirAccess.remove_absolute(bak)
			if DirAccess.rename_absolute(path, bak) != OK:
				# Could not keep a backup — still make room for the new file.
				DirAccess.remove_absolute(path)
	var rename_err := DirAccess.rename_absolute(tmp, path)
	if rename_err != OK:
		push_warning("SaveFile: rename %s -> %s failed (error %d)" % [tmp, path, rename_err])
		return false
	return true

## Returns the parsed dictionary, or {} when neither the file nor its backup
## holds a JSON object.
static func read_json_dict(path: String) -> Dictionary:
	for candidate in [path, path + BAK_SUFFIX]:
		var parsed = _parse_file(candidate)
		if parsed is Dictionary:
			if candidate != path:
				push_warning("SaveFile: %s unreadable, restored from backup" % path)
			return parsed
	return {}

static func exists(path: String) -> bool:
	return FileAccess.file_exists(path) or FileAccess.file_exists(path + BAK_SUFFIX)

static func remove(path: String) -> void:
	for candidate in [path, path + BAK_SUFFIX, path + TMP_SUFFIX]:
		if FileAccess.file_exists(candidate):
			DirAccess.remove_absolute(candidate)

static func _parse_file(path: String):
	if not FileAccess.file_exists(path):
		return null
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	var text := f.get_as_text()
	f.close()
	if text.strip_edges().is_empty():
		return null
	var json := JSON.new()
	if json.parse(text) != OK:
		return null
	return json.data
