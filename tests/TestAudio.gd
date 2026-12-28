extends "res://tests/GameTest.gd"


# Exercise the volume controls without opening an audio device or reading the player's save.
func _initialize():
	run.call_deferred()


func key(g, code: Key, fine := false):
	var e := InputEventKey.new()
	e.pressed = true
	e.keycode = code
	e.shift_pressed = fine
	g._input(e)


func mouse(g, point: Vector2, pressed: bool):
	var e := InputEventMouseButton.new()
	e.position = g.get_global_transform_with_canvas() * point
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	g._input(e)


func run():
	var g = new_game()
	var mixer = g.desk.mixer
	var master := AudioServer.get_bus_index(mixer.BUSES[0])
	var music := AudioServer.get_bus_index(mixer.BUSES[1])
	var effects := AudioServer.get_bus_index(mixer.BUSES[2])
	assert(master == 0 and music > 0 and effects > 0 and music != effects)
	for player in [g.audio.music, g.audio.outgoing, g.audio.delivered_music]:
		assert(player.bus == mixer.BUSES[1])
	for player in [g.audio.effects, g.audio.wind, g.audio.charged, g.audio.shout, g.audio.death_sound, g.audio.preview]:
		assert(player.bus == mixer.BUSES[2])
	g.desk.activate(g, "volume")
	assert(g.page == "volume" and g.focus == "gain:0")
	key(g, KEY_LEFT)
	key(g, KEY_LEFT, true)
	assert(g.profile.data.volume.master == 94)
	assert(is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(master)), 0.94))
	key(g, KEY_HOME)
	assert(AudioServer.is_bus_mute(master))
	key(g, KEY_END)
	assert(not AudioServer.is_bus_mute(master))
	print("PASS volume buses, keyboard, fine step, silence and restore")

	var track: Vector2 = mixer.track(1).get_center()
	mouse(g, track, true)
	assert(g.profile.data.volume.music == 50 and mixer.drag == 1)
	var drag := InputEventMouseMotion.new()
	drag.position = g.get_global_transform_with_canvas() * (track - Vector2(220, 100))
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	g._input(drag)
	assert(AudioServer.is_bus_mute(music) and not AudioServer.is_bus_mute(effects))
	mouse(g, track, false)
	assert(mixer.drag == -1 and g.profile.data.volume.music == 50)
	key(g, KEY_M)
	assert(g.audio.muted and not g.profile.data.music and AudioServer.is_bus_mute(music))
	key(g, KEY_M)
	assert(not g.audio.muted and g.profile.data.volume.music == 50 and not AudioServer.is_bus_mute(music))
	g.audio.start_music(2, true)
	g.audio.mix_music()
	assert(is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(music)), 0.5))
	assert(g.audio.music.bus == mixer.BUSES[1] and g.audio.outgoing.bus == mixer.BUSES[1])
	print("PASS slider drag outside track, M toggle and music crossfade")

	g.begin_order(1)
	g.pause_game()
	g.desk.activate(g, "volume")
	g.desk.activate(g, "sound")
	assert(not g.profile.data.sound and AudioServer.is_bus_mute(effects))
	mouse(g, mixer.track(2).get_center(), true)
	mouse(g, mixer.track(2).get_center(), false)
	assert(g.profile.data.sound and g.profile.data.volume.sound == 50 and not AudioServer.is_bus_mute(effects))
	key(g, KEY_HOME)
	assert(AudioServer.is_bus_mute(effects) and not AudioServer.is_bus_mute(music))
	key(g, KEY_ESCAPE)
	assert(g.page == "keys" and g.mode == 2)
	g.pause_game()
	assert(g.mode == 1 and g.profile.save_now())
	var reloaded = preload("res://game/save/Profile.gd").new()
	reloaded.folder = g.profile.folder
	reloaded.startup()
	assert(reloaded.data.volume == {"master": 100, "music": 50, "sound": 0})
	print("PASS effects, pause menu, volume persistence and separate music level")

	g.back_home()
	var old = reloaded.data.duplicate(true)
	old.erase("volume")
	old.version = 1
	old.music = false
	assert(g.profile.preview(JSON.stringify(old)))
	g.desk.activate(g, "replace")
	assert(g.profile.data.volume == g.profile.DEFAULTS.volume)
	assert(g.audio.muted and AudioServer.is_bus_mute(music) and not AudioServer.is_bus_mute(effects))
	g.desk.activate(g, "volume")
	key(g, KEY_HOME)
	assert(AudioServer.is_bus_mute(master))
	g.desk.activate(g, "music")
	assert(not AudioServer.is_bus_mute(music) and AudioServer.is_bus_mute(master))
	key(g, KEY_END)
	assert(not AudioServer.is_bus_mute(master))
	print("PASS v1 import, mute state, independent master and music")
	reloaded.free()
	check_celebration(g, mixer)
	g.queue_free()
	await process_frame
	quit()


func check_celebration(g, mixer):
	g.back_home()
	var levels = [-13.0, -12.2, -21.5, -13.6, -12.7]
	var reference := linear_to_db(0.48) - 17.0
	for zone in 5:
		g.audio.start_music(zone, false)
		assert(absf(levels[zone] + g.audio.music.volume_db - reference) < 1.3)
	assert(g.audio.TRACK_TRIM_DB[1] <= -5.0 and g.audio.TRACK_TRIM_DB[2] > 0)
	print("PASS five calibrated loops, including the Sky and Orbit transition")
	assert(g.audio.delivered_music.stream.loop_mode == AudioStreamWAV.LOOP_DISABLED)
	assert(g.audio.delivered_music.stream.get_length() > 1.5 and g.audio.delivered_music.stream.get_length() < 2.2)
	g.begin_order(1)
	g.desk.activate(g, "sound")
	assert(not g.profile.data.sound and not g.audio.muted)
	var base = g.audio.music.volume_db
	g.complete_order()
	assert(g.mode == 4 and g.audio.celebration_age == 0)
	g.audio.update_celebration(0.23)
	assert(absf(g.audio.music.volume_db - base + 12.0) < 0.01)
	var stamp_count = g.profile.data.deliveries
	g.complete_order()
	assert(g.profile.data.deliveries == stamp_count and g.audio.celebration_age > 0)
	g.audio.update_celebration(2.0)
	assert(g.audio.celebration_age < 0 and is_equal_approx(g.audio.music.volume_db, base))
	g.desk.activate(g, "album")
	g.desk.back(g)
	assert(g.audio.celebration_age < 0)
	g.begin_order(1)
	g.complete_order()
	g.audio.update_celebration(0.28)
	g.open_orders()
	assert(g.audio.celebration_age < 0 and is_equal_approx(g.audio.music.volume_db, base))
	g.begin_order(1, true)
	g.complete_order()
	key(g, KEY_M)
	assert(g.audio.celebration_age < 0 and g.audio.muted)
	key(g, KEY_M)
	assert(g.audio.celebration_age < 0 and not g.audio.muted)
	for i in [0, 1]:
		g.begin_order(1)
		mixer.adjust(g, i, 0)
		g.complete_order()
		assert(g.audio.celebration_age < 0)
		mixer.adjust(g, i, 100)
	g.begin_order(1)
	g.complete_order()
	g.back_home()
	assert(g.audio.celebration_age < 0 and is_equal_approx(g.audio.music.volume_db, base))
	print("PASS delivery cadence once, duck and restore, music mute, instant next order and menu")
