extends SceneTree
## Hosts the real scene with a disposable profile and a manually stepped physics clock.
## All tests using this fixture can run without opening the player's save.

var _folders: Array[String] = []


func new_game(folder := ""):
	if folder.is_empty():
		folder = OS.get_temp_dir().path_join("cat-street-qa-%d-%d/" % [OS.get_process_id(), Time.get_ticks_usec()])
		if DirAccess.make_dir_absolute(folder) != OK:
			push_error("Could not create test profile in " + folder)
			quit(1)
			return null
		_folders.append(folder)
	elif folder not in _folders:
		push_error("Only profiles created in this test can be reopened")
		quit(1)
		return null
	var game = preload("res://game/Delivery.tscn").instantiate()
	# Adding to the tree triggers _ready(), which immediately loads the profile.
	game.profile.folder = folder
	root.add_child(game)
	game.set_physics_process(false)
	return game


func _finalize() -> void:
	for folder in _folders:
		for file in DirAccess.get_files_at(folder):
			DirAccess.remove_absolute(folder + file)
		DirAccess.remove_absolute(folder)
