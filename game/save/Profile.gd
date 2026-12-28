extends Node
## Stores progress and settings between shifts. Imports replace the saved totals.

const FORMAT := 2
const LIMIT := 65536
const MAX_COUNT := 999999999999
const IDS := [
	0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20,
	21, 22, 23, 24, 27, 29, 30, 31, 33, 34, 36, 37, 38, 39, 40, 42, 43, 44, 45, 46, 47, 48
]
const STAMPS := ["huh", "asia", "orbit", "stomp", "mars", "lost", "cats", "perfect", "shower", "refused"]
const LANGUAGES := ["auto", "zh", "en", "ja", "ko", "ru", "es"]
const DEFAULTS := {
	"version": FORMAT, "saved_at": 0, "best": 0, "combo": 0, "deliveries": 0,
	"distance": 0.0, "ko": {}, "killers": {}, "stamps": [], "language": "auto",
	"music": true, "sound": true, "loop": true,
	"volume": {"master": 100, "music": 100, "sound": 100}
}
const MAIN := "postcard.json"
const PREVIOUS := "postcard-previous.json"
const BEFORE_IMPORT := "postcard-before-import.json"

var data: Dictionary = DEFAULTS.duplicate(true)
var pending: Dictionary = {}
var persistent := true
var feedback := ""
var folder := "user://"

var _ready_to_save := false
var _newer_on_disk := false
var _dirty := false
var _picker: FileDialog
# Godot must retain JS callbacks until the asynchronous operation returns.
var _web_input: JavaScriptObject
var _web_change: JavaScriptObject
var _web_read: JavaScriptObject
var _web_error: JavaScriptObject


func startup() -> void:
	if _ready_to_save:
		return
	_ready_to_save = true
	persistent = OS.is_userfs_persistent()
	if FileAccess.file_exists(folder + MAIN):
		var record = _parse(_read(folder + MAIN))
		# A newer format may contain fields this build cannot preserve. Block writes
		# for this session so even an automatic save leaves the newer file intact.
		if _newer(record):
			_newer_on_disk = true
			persistent = false
			feedback = "newer_version"
			return
		data = _validated(record)
		if not data.is_empty():
			return

	# Recover from an interrupted rename or a malformed save, newest good copy first.
	for file in [PREVIOUS, BEFORE_IMPORT]:
		data = _validated(_parse(_read(folder + file)))
		if not data.is_empty():
			feedback = "restored"
			save_now()
			return

	data = DEFAULTS.duplicate(true)
	var legacy := ConfigFile.new()
	if legacy.load(folder + "mail.cfg") == OK:
		var old_best = legacy.get_value("run", "best", 0)
		if _whole(old_best):
			data.best = int(old_best)
	# Probe actual writability on first play. Never modify the legacy score file.
	save_now()


func queue_save() -> void:
	if not _dirty:
		_dirty = true
		if is_inside_tree():
			get_tree().create_timer(0.4, true, false, true).timeout.connect(_flush)
		else:
			_flush()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_EXIT_TREE]:
		_flush()


func _flush() -> void:
	if _dirty:
		save_now()


func save_now() -> bool:
	_dirty = false
	if not _ready_to_save or _newer_on_disk:
		return false
	var now := int(Time.get_unix_time_from_system())
	var json := _serialize(data, now)
	if json.is_empty() or not _commit(json):
		persistent = false
		feedback = "save_failed"
		return false
	data.saved_at = now
	persistent = OS.is_userfs_persistent()
	if feedback == "save_failed":
		feedback = ""
	return true


func _serialize(record: Dictionary, now: int) -> String:
	var copy := _validated(record)
	if copy.is_empty():
		return ""
	copy.saved_at = now
	return JSON.stringify(copy, "\t")


func _read(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > LIMIT:
		return ""
	return file.get_as_text()


func _write_verified(path: String, content: String) -> bool:
	if content.is_empty():
		return false
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	var stored := file.store_string(content)
	file.close()
	return stored and _read(path) == content


func _commit(content: String) -> bool:
	# A fully verified staging file and at least one known-good slot survive a failed save.
	var current := folder + MAIN
	var staging := current + ".tmp"
	if not _write_verified(staging, content):
		return false
	if not _validated(_parse(_read(current))).is_empty():
		if DirAccess.rename_absolute(current, folder + PREVIOUS) != OK:
			return false
	if DirAccess.rename_absolute(staging, current) != OK:
		return false
	if OS.has_feature("web"):
		JavaScriptBridge.force_fs_sync()
	return true


func _parse(text: String) -> Variant:
	if text.is_empty() or text.length() > LIMIT or text.to_utf8_buffer().size() > LIMIT:
		return null
	var parsed := JSON.new()
	if parsed.parse(text) != OK:
		return null
	return parsed.data


func _whole(value: Variant) -> bool:
	return (value is float or value is int) and value >= 0 and value <= MAX_COUNT and floor(value) == value


func _newer(record: Variant) -> bool:
	return record is Dictionary and _whole(record.get("version")) and record.version > FORMAT


# Disk reads, import previews and writes share this check. Return a fresh record
# with normalized numeric types, or an empty dictionary on any invalid field.
func _validated(record: Variant) -> Dictionary:
	if not record is Dictionary or not _whole(record.get("version")):
		return {}
	# A v1 save contains all prior fields but no mixer. Keep its mute flags.
	if record.version == 1 and not record.has("volume"):
		record = record.merged({"version": FORMAT, "volume": DEFAULTS.volume}, true)
	if record.size() != DEFAULTS.size() or not record.has_all(DEFAULTS.keys()):
		return {}
	var checked: Dictionary = DEFAULTS.duplicate(true)
	if record.version != FORMAT or not record.volume is Dictionary or record.volume.size() != DEFAULTS.volume.size():
		return {}
	for key in DEFAULTS.volume:
		if not _whole(record.volume.get(key)) or record.volume[key] > 100:
			return {}
		checked.volume[key] = int(record.volume[key])
	for key in ["saved_at", "best", "combo", "deliveries"]:
		if not _whole(record[key]):
			return {}
		checked[key] = int(record[key])
	if checked.saved_at > 253402300799:
		return {}
	if not (record.distance is int or record.distance is float) or not (record.distance >= 0 and record.distance <= MAX_COUNT):
		return {}
	checked.distance = float(record.distance)
	for key in ["music", "sound", "loop"]:
		if not record[key] is bool:
			return {}
		checked[key] = record[key]
	if not record.language is String or record.language not in LANGUAGES:
		return {}
	checked.language = record.language
	for key in ["ko", "killers"]:
		if not record[key] is Dictionary or record[key].size() > IDS.size():
			return {}
		for id in record[key]:
			var count = record[key][id]
			if not id is String or id.length() > 2 or str(int(id)) != id or int(id) not in IDS:
				return {}
			if not _whole(count) or count == 0:
				return {}
			checked[key][id] = int(count)
	if not record.stamps is Array or record.stamps.size() > STAMPS.size():
		return {}
	for stamp in record.stamps:
		if not stamp is String or stamp not in STAMPS or stamp in checked.stamps:
			return {}
		checked.stamps.append(stamp)
	return checked


func preview(text: String) -> bool:
	cancel_import()
	var parsed = _parse(text)
	pending = _validated(parsed)
	if pending.is_empty():
		feedback = "newer_version" if _newer(parsed) else "invalid_file"
		return false
	return true


func cancel_import() -> void:
	pending = {}
	feedback = ""


# Keep a separate snapshot because ordinary saves rotate PREVIOUS after import.
func apply_import() -> bool:
	var incoming := _validated(pending)
	if incoming.is_empty() or not _ready_to_save or _newer_on_disk:
		return false
	var now := int(Time.get_unix_time_from_system())
	var backup := folder + BEFORE_IMPORT
	if not _write_verified(backup + ".tmp", _serialize(data, now)) \
			or DirAccess.rename_absolute(backup + ".tmp", backup) != OK:
		persistent = false
		feedback = "save_failed"
		return false
	var original := data
	data = incoming
	if not save_now():
		data = original
		return false
	pending = {}
	feedback = "imported"
	return true


func preview_backup() -> bool:
	return preview(_read(folder + BEFORE_IMPORT))


func is_choosing() -> bool:
	return is_instance_valid(_picker) and _picker.visible


func export_file() -> void:
	feedback = ""
	var stamp := Time.get_datetime_string_from_system().replace(":", "-")
	var filename := "Cat-Street-" + stamp + ".json"
	if OS.has_feature("web"):
		var json := _serialize(data, int(Time.get_unix_time_from_system()))
		if json.is_empty():
			feedback = "export_failed"
			return
		JavaScriptBridge.download_buffer(json.to_utf8_buffer(), filename, "application/json")
		feedback = "exported"
	else:
		_choose(filename)


func import_file() -> void:
	cancel_import()
	if OS.has_feature("web"):
		_pick_web()
	else:
		_choose("")


func _choose(filename: String) -> void:
	if not is_instance_valid(_picker):
		_picker = FileDialog.new()
		_picker.access = FileDialog.ACCESS_FILESYSTEM
		_picker.add_filter("*.json", "Cat Street")
		_picker.file_selected.connect(_selected)
		_picker.exclusive = true
		add_child(_picker)
		_picker.current_dir = OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
	_picker.file_mode = FileDialog.FILE_MODE_OPEN_FILE if filename.is_empty() else FileDialog.FILE_MODE_SAVE_FILE
	_picker.current_file = filename
	_picker.popup_centered_ratio(0.85)


func _selected(path: String) -> void:
	if _picker.file_mode == FileDialog.FILE_MODE_OPEN_FILE:
		preview(_read(path))
		return
	if not path.to_lower().ends_with(".json"):
		path += ".json"
	var json := _serialize(data, int(Time.get_unix_time_from_system()))
	feedback = "exported" if _write_verified(path, json) else "export_failed"


func _pick_web() -> void:
	var document := JavaScriptBridge.get_interface("document")
	_web_change = JavaScriptBridge.create_callback(_web_selected)
	_web_read = JavaScriptBridge.create_callback(_web_loaded)
	_web_error = JavaScriptBridge.create_callback(_web_failed)
	_web_input = document.createElement("input")
	_web_input.type = "file"
	_web_input.accept = ".json,application/json"
	_web_input.onchange = _web_change
	_web_input.click()


func _web_selected(_args: Array) -> void:
	if _web_input.files.length < 1:
		return
	var file = _web_input.files.item(0)
	if file.size > LIMIT:
		feedback = "invalid_file"
		return
	file.text().then(_web_read, _web_error)


func _web_loaded(args: Array) -> void:
	preview(args[0])


func _web_failed(_args: Array) -> void:
	feedback = "invalid_file"
