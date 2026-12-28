extends SceneTree

const Profile := preload("res://game/save/Profile.gd")


func _initialize() -> void:
	# Give each run a new, private test folder, even when launched from the editor.
	var folder := OS.get_temp_dir().path_join("cat-street-profile-%d-%d/" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_absolute(folder) != OK:
		quit(1)
		return
	var old := ConfigFile.new()
	old.set_value("run", "best", 17600)
	var created := old.save(folder + "mail.cfg")
	assert(created == OK)
	var book := Profile.new()
	book.folder = folder
	book.startup()
	assert(book.data.best == 17600 and book.data.stamps.is_empty())
	book.data.ko["0"] = 1
	book.data.killers["27"] = 3
	book.data.stamps = ["huh"]
	book.data.distance = 150.25
	book.data.music = false
	book.data.volume = {"master": 84, "music": 47, "sound": 0}
	var saved := book.save_now()
	assert(saved)
	var original := book.data.duplicate(true)
	var clone := Profile.new()
	clone.folder = folder
	clone.startup()
	assert(clone.data == original)
	var v1 := original.duplicate(true)
	v1.version = 1
	v1.erase("volume")
	assert(clone.preview(JSON.stringify(v1)))
	assert(clone.pending.volume == Profile.DEFAULTS.volume and clone.pending.music == false)
	assert(clone.pending.best == 17600 and clone.pending.ko["0"] == 1)
	clone.cancel_import()
	var legacy := ConfigFile.new()
	var read_legacy := legacy.load(folder + "mail.cfg")
	assert(read_legacy == OK and legacy.get_value("run", "best") == 17600)
	var incoming: Dictionary = original.duplicate(true)
	incoming.best = 900
	incoming.deliveries = 7
	incoming.stamps = Profile.STAMPS.duplicate()
	incoming.language = "es"
	for id in Profile.IDS:
		incoming.ko[str(id)] = 3
	var export_text := clone._serialize(incoming, 1700000000)
	var checked := clone.preview(export_text)
	assert(checked and clone.pending.saved_at == 1700000000 and clone.pending.ko.size() == 43)
	clone.cancel_import()
	assert(clone.pending.is_empty() and not clone.apply_import() and clone.data == original)
	for bad in ["", "[]", "[[", '{"best": 1}', "x".repeat(Profile.LIMIT + 1)]:
		assert(not clone.preview(bad))
	for fields in [{"version": Profile.FORMAT + 1}, {"version": 1}, {"volume": {}},
			{"volume": {"master": 0, "music": 3.5, "sound": 80}},
			{"volume": {"master": 101, "music": 30, "sound": 80}},
			{"volume": {"master": 0, "music": 30, "sound": -1}}, {"ko": {"25": 4}}, {"killers": {"03": 2}}, {"ko": {"3": 0}},
			{"best": -1}, {"combo": 3.1}, {"deliveries": false}, {"stamps": ["huh", "huh"]},
			{"stamps": ["missing"]}, {"language": "xx"}, {"distance": -1}, {"music": 1},
			{"unexpected": true}, {"saved_at": 999999999999}]:
		assert(not clone.preview(JSON.stringify(incoming.merged(fields, true))))
		assert(clone.pending.is_empty() and clone.data == original)

	clone.preview(export_text)
	clone.folder = folder + "missing/"
	var failed := clone.apply_import()
	assert(not failed and not clone.persistent and clone.data == original)
	clone.folder = folder
	var imported := clone.apply_import()
	assert(imported and clone.data.best == 900 and clone.data.ko["0"] == 3)
	assert(clone.preview_backup() and clone.pending.best == original.best)
	clone.preview(export_text)
	imported = clone.apply_import()
	assert(imported and clone.data.ko["0"] == 3 and clone.data.deliveries == 7)
	clone.data.best = 1200
	saved = clone.save_now()
	assert(saved)
	var damaged := clone._write_verified(folder + Profile.MAIN, "{corrupt")
	assert(damaged)
	var recovery := Profile.new()
	recovery.folder = folder
	recovery.startup()
	assert(recovery.feedback == "restored" and recovery.data.best == 900)
	var newer := JSON.stringify(incoming.merged({"version": 500}, true))
	var written := clone._write_verified(folder + Profile.MAIN, newer)
	assert(written)
	var older := Profile.new()
	older.folder = folder
	older.startup()
	assert(not older.persistent and older.feedback == "newer_version")
	assert(not older.save_now() and clone._read(folder + Profile.MAIN) == newer)

	for profile in [book, clone, recovery, older]:
		profile.free()
	for file in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder + file)
	DirAccess.remove_absolute(folder)
	print("PROFILE OK: legacy, v1 migration, volume validation, reload, JSON preview, replacement, invalid imports, save failure, recovery")
	quit()
