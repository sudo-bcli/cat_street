extends "res://tests/GameTest.gd"


func _initialize():
	run.call_deferred()


func run():
	seed(431258)
	var g = new_game()
	check_clips(g)
	for frame in range(4) + range(56, 72):
		assert(g.field.frames[frame].region == g.field.CUT[frame])
	for zone in 5:
		var photo = g.scenery.backgrounds[zone]
		assert(photo.get_width() >= 195 and photo.get_height() >= 143)
		if zone > 0:
			assert(Rect2(Vector2.ZERO, photo.atlas.get_size()).encloses(photo.region))
	assert(g.scenery.backgrounds[5].region == Rect2(0, 1, 941, 553))
	g.mode = 1
	g.best = 9999999
	g.switch_layer(1)
	assert(g.level == 0)
	g.buffer = 0.12
	for i in 25: g._physics_process(1.0 / 60)
	assert(g.pos.y < 395)
	g.arrive()
	for i in 50:
		g.fire()
		g._physics_process(1.0 / 60)
	assert(g.kills == 1)
	assert(g.camera_x > 0)
	g.arrive()
	g.pos = g.mobs[0].p - Vector2(0, 61)
	g.speed.y = 200
	g._physics_process(0.01)
	assert(g.kills == 1 and g.speed.y < 0)
	g.shield = 0
	g.hazard(g.pos - Vector2(0, 25), Vector2.ZERO, "milk")
	g._physics_process(0.01)
	assert(g.hp == 4)
	var heights = {}
	for n in 6:
		var ledge = g.platform(n, 0)
		heights[ledge.position.y] = true
		g.camera_x = ledge.position.x - 285
		g.pos = Vector2(ledge.get_center().x, ledge.position.y - 1)
		g.speed.y = 210
		g._physics_process(0.01)
		assert(g.pos.y == ledge.position.y)
	assert(heights.size() == 6)
	g.camera_x = 0
	g.arrive()
	g.pos = Vector2(410, 384)
	g.defeat(g.mobs[0])
	assert(g.energy() == 2 and g.gates.visible_exits().is_empty())
	for j in 5:
		g.spawn_cat(835)
		g.defeat(g.mobs[0])
	assert(g.charge_age == 0 and g.kills == 6 and g.gates.visible_exits().is_empty())
	for zone in 5:
		g.level = zone
		for dir in [-1, 1]:
			for trial in 15:
				g.camera_x = randf_range(-30000, 30000)
				g.pos.x = g.camera_x + (285 if dir == 1 else 675)
				g.speed.x = dir * 145
				g.gates.place_exits()
				assert(g.gates.visible_exits().is_empty())
				var first = g.gates.exit_at(0)
				for j in range(-12, 13):
					var gate = g.gates.exit_at(j)
					var other = g.gates.exit_at(j + 1)
					var gap = absf(gate[0].x - other[0].x)
					assert(gap > 990 and (j == -1 or gap < 1770))
					if zone not in [2, 4]: assert(gate[1] != other[1])
					g.camera_x = gate[0].x - 275
					assert(g.gates.visible_exits().has(gate))
				assert(first == g.gates.exit_at(0))
	g.level = 0
	g.camera_x = 0
	print("PASS 150 maps, stable backtracking and separated portals")
	g.charge_age = 0.18
	g.spawn_cat(930)
	g.defeat(g.mobs[0])
	assert(g.charge_age == 0.18)
	for track in g.audio.TRACKS:
		assert(track.loop_mode == AudioStreamWAV.LOOP_FORWARD if track is AudioStreamWAV else track.loop)
		print(track.resource_path, " ", track.get_length())
	assert(g.audio.charged.stream.get_length() > 1)
	print("PASS one charge per layer, five looping songs")
	g.arrive()
	g.gates.gate_origin = 1
	g.gates.gate_sign = 1
	g.gates.back_origin = -6
	g.pos = Vector2(524, 492)
	g.mobs.clear()
	g.kills = g.quota()
	g.charge_age = 1
	assert(g.gates.contact() == 0)
	for j in 87:
		if j in [0, 26]: g.buffer = 0.12
		g._physics_process(1.0 / 60)
		if g.slide > 0: break
	assert(g.level == 1 and g.slide > 0)
	print("PASS ground blocked, double jump to high platform and launch")
	g.slide = 0
	g.level = 0
	g.stage = 0
	g.audio.start_music(0, false)
	g.camera_x = 0
	g.arrive()
	for direction in [1, 1, -1, -1, -1, -1, 1, 1]:
		g.kills = g.quota()
		var before = g.level
		g.charge_age = 1.0
		assert(g.gates.contact() == 0)
		g.gates.place_exits()
		for gate in [g.gates.exit_at(0), g.gates.exit_at(1)]:
			if gate[1] == direction:
				g.camera_x = gate[0].x - 235
				g.pos = gate[0] + Vector2(0, 27 if g.flying() else 43)
				break
		g.speed = Vector2.ZERO
		assert(g.gates.contact() == direction)
		g._physics_process(1.0 / 60)
		assert(g.level == [4, 3, 0, 1, 2][[4, 3, 0, 1, 2].find(before) + direction])
		assert(g.audio.outgoing.stream == g.audio.TRACKS[before] and g.audio.music.stream == g.audio.TRACKS[g.level])
		assert(g.slide > 0 and g.shots.is_empty() and g.hazards.is_empty() and g.kills == 0)
		var at = g.pos
		var old_best = g.best
		g.best = g.score
		var half = roundi(g.duration * 30)
		assert(g.duration == (3.8 if 4 in [before, g.level] else 2.15))
		for j in half:
			g._physics_process(1.0 / 60)
			if before == 3 and g.level == 4 and j in [15, 36, 72, 95, 102]:
				await snap(g, "core%d" % j)
			if before == 4 and j == 36: await snap(g, "back36")
		g.scenery.update()
		assert(g.scenery.scenes[before].visible and g.scenery.scenes[g.level].visible)
		if 1 in [before, g.level]:
			var upper = g.scenery.scenes[maxi(before, g.level)]
			assert(upper.material == g.scenery.cloud_edge and upper.scale.y > 1 and upper.position.y < 0)
		elif 4 not in [before, g.level]:
			assert(absf(g.scenery.scenes[0].position.y - g.scenery.scenes[3].position.y) == g.scenery.ROCK_TRAVEL)
		assert(g.pos == at)
		var in_gain = g.audio.music.volume_db - g.audio.TRACK_TRIM_DB[g.level]
		var out_gain = g.audio.outgoing.volume_db - g.audio.TRACK_TRIM_DB[before]
		assert(absf(in_gain - out_gain) < 1.0)
		g.audio.muted = true
		g.audio.mix_music()
		assert(g.audio.music.volume_db < -80 and g.audio.outgoing.volume_db < -80)
		g.audio.muted = false
		g.audio.mix_music()
		await snap(g, "flight%d-%d" % [g.previous_zone, g.level])
		for j in range(half + 3):
			g._physics_process(1.0 / 60)
			if before == 3 and g.level == 4 and j in [19, 45, 78, 98]:
				await snap(g, "core%d" % (j + half))
		g.best = old_best
		assert(g.slide == 0 and not g.audio.mixing and g.audio.outgoing.volume_db < -70)
	assert(g.level == 0)
	print("PASS fire, stomp, damage, six platforms, eight layer transitions")
	g.best = 0
	g.score = 0
	g.stage = 0
	g.travel = 0
	for zone in 5:
		g.camera_x = 0
		g.level = zone
		g.arrive()
		g.shield = 0
		var roster = g.CAST[zone]
		var unique = false
		for k in roster:
			var appearances = 0
			for group in g.CAST:
				if k in group: appearances += 1
			if appearances == 1: unique = true
		assert(unique)
		for j in range(1, roster.size()): g.spawn_cat(900)
		var seen = []
		for m in g.mobs:
			assert(m.k not in seen)
			seen.append(m.k)
			var n = g.hazards.size()
			m.aim = g.pos - Vector2(0, 25)
			m.clock = 1.455
			g.update_cat(m, 0.01)
			assert(g.clips.voice(m.k, "strike").get_length() > 0)
			assert(m.k in roster and (m.k != g.ALIEN or zone == 2))
			if m.k in [g.SPIN, g.WINGS, g.NYAN]:
				var start = m.p
				g.update_cat(m, 0.1)
				assert(start.distance_to(m.p) > 48)
			else:
				assert(g.hazards.size() > n)
				for i in range(n, g.hazards.size()):
					assert(g.hazards[i].source == m.k and g.hazards[i].kind == m.k)
		assert(g.mobs[0].k == roster.front())
		if g.flying():
			for j in 6:
				g.spawn_cat(900)
				assert(g.mobs[-1].k in roster)
				if roster.size() > 1: assert(g.mobs[-1].k != g.mobs[-2].k)
		assert(g.field.hero_frame(zone) in (range(4) if zone == 0 else range(52 + zone * 4, 56 + zone * 4)))
		g.mobs.clear()
		g.hazards.clear()
		for j in 2:
			g.serial = 0
			g.spawn_cat(595 + j * 245)
			var m = g.mobs.back()
			m.k = [[g.KEYS, g.SMUDGE], [g.NYAN, 27], [g.MAXWELL, g.ALIEN], [g.COUGH, g.SPIN], [g.HISS, g.JAM]][zone][j]
			assert(m.k in roster)
			m.aim = g.pos - Vector2(0, 25)
			m.clock = 1.455
			g.update_cat(m, 0.01)
		for b in g.hazards:
			b.p += b.v * 0.4 + Vector2(0, b.g * 0.08)
			b.v.y += b.g * 0.4
		g.fire()
		g.shots[0][0].x += 110
		await snap(g, "play%d" % zone)
		g.kills = g.quota()
		g.charge_age = 0.19
		if zone == 3 or zone == 4:
			g.gates.gate_origin = 1 if zone == 3 else 0
			g.gates.gate_sign = 1
		await snap(g, "gates%d" % zone)
		if zone == 3:
			var spinner = g.mobs[1]
			var x = spinner.p.x
			g.update_cat(spinner, 0.1)
			assert(absf(spinner.p.x - x) > 50)
	assert(absf(g.audio.wind.stream.get_length() - g.FLIGHT) < 0.001)
	print("PASS current roster attacks, unique cats, costumes and short audio")
	g.audio.stop_combat()
	g.level = 0
	g.arrive()
	g.best = 9999999
	var total = 0
	var moving = 0
	g.travel = 0
	var unlock = -1
	var passed = -1
	for i in 3600:
		var prior = g.kills
		if g.slide <= 0: moving += 1
		if i % 102 == 0 and unlock < 0: g.buffer = 0.13
		if g.mobs.size(): g.fire(g.center(g.mobs[0]))
		g._physics_process(1.0 / 60)
		total += maxi(0, g.kills - prior)
		if g.charge_age >= 0 and unlock < 0:
			unlock = i
			print("Full at ", i / 60.0, "s after ", g.kills, " kills")
		if unlock >= 0 and g.pos.x > g.gates.exit_at(0)[0].x and passed < 0:
			passed = i
			print("First gate passed at ", i / 60.0, "s")
		if passed >= 0 and g.pos.x > g.gates.exit_at(1)[0].x:
			print("Next gate after ", (i - passed) / 60.0, "s")
			break
	print("distance ", g.travel, " HP ", g.hp, " KOs ", total, " journeys ", g.stage)
	assert(g.travel > moving * 2.1 and total >= 6 and g.hp > 0 and passed > unlock and g.stage == 0 and g.energy() >= g.quota() and g.pos.x > g.gates.exit_at(1)[0].x)
	print("PASS combat + missed gate retains power")
	check_attack_paths(g)
	g.audio.stop_combat()
	g.audio.music.stop()
	g.audio.outgoing.stop()
	g.audio.charged.stop()
	g.audio.wind.stop()
	g.audio.effects.stop()
	await create_timer(0.25).timeout
	g.queue_free()
	await process_frame
	quit()


func check_clips(g):
	var export_samples = "--samples" in OS.get_cmdline_user_args()
	assert(g.visual_height(37) >= 120 and g.visual_height(11) >= 90 and g.visual_height(0) >= 96)
	assert(g.height_of(37) == 74 and g.height_of(11) == 55)
	assert(g.CAST.size() == 5 and g.LABELS.size() == 43 and g.clips.CLIPS.size() == 43)
	var active := {}
	for zone in 5:
		assert(g.CAST[zone].size() == [10, 11, 13, 11, 13][zone])
		assert((g.ALIEN in g.CAST[zone]) == (zone == 2))
		assert((46 in g.CAST[zone]) == (zone in [1, 2, 3]))
		assert((g.NYAN in g.CAST[zone]) == (zone in [1, 2]))
		for id in g.CAST[zone]:
			active[id] = true
	assert(active.size() == 43)
	for id in active:
		assert(id in g.LABELS and g.clips.has_clip(id))
		assert(ResourceLoader.exists(g.clips.PATH + "%02d.png" % id))
		assert(g.clips.length(id, "idle") > 0 and g.clips.voice(id, "idle") == null)
		assert(g.clips.length(id, "strike") == g.clips.length(id, "attack"))
		for action in ["attack", "dead"]:
			var sound = g.clips.voice(id, action)
			var path = g.clips.PATH + "%02d-%s.wav" % [id, action]
			assert(sound is AudioStreamWAV and sound.resource_path == path)
			assert(sound.loop_mode == AudioStreamWAV.LOOP_DISABLED)
			assert(sound.get_length() > 0 and sound.get_length() < 3.0)
			# GIF timings are rounded to centiseconds. Allow for codec padding.
			assert(absf(sound.get_length() - g.clips.length(id, action)) < 0.055)
			if export_samples and action == "attack":
				# Export the original PCM, not the imported compressed stream.
				assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(path),
					ProjectSettings.globalize_path("user://attack%d.wav" % id)) == OK)
	# The gallery includes Huh's question mark. Combat renders that as a live shot.
	assert(g.HUH == 0 and g.clips.CLIPS[g.HUH].has("strike"))
	for id in [g.HUH, g.SPIN, g.TRIO]:
		assert(absf(g.clips.voice(id, "attack").get_length() - 1.10) < 0.055)
	print("PASS 43 cats, 58 appearances, 129 animations and 86 synchronized clips")


func test_strike(g, id: int, zone: int):
	assert(id in g.CAST[zone])
	g.level = zone
	g.camera_x = 0
	g.arrive()
	var m = g.mobs.front()
	m.k = id
	m.clock = 1.46
	m.p = Vector2(700, 330 if g.flying() else 492)
	m.home = m.p
	m.dir = -1
	m.aim = g.center(m) - Vector2(540, 140 if id == g.WINGS else 0)
	m.lock = g.center(m) - Vector2(400, 0)
	g.pos = Vector2(100, 180)
	g.attack(m)
	return m


func tick_strike(g, steps: int):
	for step in steps:
		for b in g.hazards.duplicate():
			g.attacks.tick(g, b, 0.01)


func check_attack_paths(g):
	# Dash contact is the only damage. A moving player cannot steer a locked dive.
	for id in [g.NYAN, g.SPIN, g.WINGS]:
		var dash = test_strike(g, id, 2)
		var start = dash.p
		g.pos.y += 210
		g.update_cat(dash, 0.1)
		assert(dash.p.x < start.x - 48 and is_equal_approx(dash.p.y, start.y))
		assert(g.hazards.is_empty())
	var chonk = test_strike(g, 27, 1)
	var lane = chonk.p.y
	assert(g.hazards.size() == 2 and g.hazards[0].age < 0)
	g.update_cat(chonk, 0.27)
	tick_strike(g, 27)
	assert(chonk.p.y < lane - 60 and g.hazards[0].age < 0)
	g.update_cat(chonk, 0.30)
	tick_strike(g, 30)
	assert(is_equal_approx(chonk.p.y, lane) and g.hazards[0].age > 0)
	assert(g.hazards[0].v.x * g.hazards[1].v.x < 0)
	test_strike(g, 7, 0)
	tick_strike(g, 125)
	assert(g.hazards.size() == 2 and absf(g.hazards[0].p.y - g.hazards[1].p.y) > 55)
	for b in g.hazards: assert(b.style == "crumb" and b.source == 7 and b.kind == 7)
	var bowl_cat = test_strike(g, 38, 1)
	var bowl = g.hazards[0]
	tick_strike(g, 82)
	assert(bowl.p.x < bowl_cat.p.x - 420)
	tick_strike(g, 82)
	assert(bowl.p.distance_to(g.center(bowl_cat)) < 5)
	var gag = test_strike(g, 46, 2)
	var hairball = g.hazards[0]
	var heights := []
	var peak := 0.0
	for frame in 230:
		var count = hairball.bounces
		tick_strike(g, 1)
		peak = maxf(peak, gag.p.y - hairball.p.y)
		if count != hairball.bounces:
			heights.append(peak)
			peak = 0.0
			if heights.size() == 3: break
	assert(heights.size() == 3 and heights[0] > heights[1] and heights[1] > heights[2])
	# No hit on the tongue's shaft. Its tip can only deal damage once.
	var blep = test_strike(g, 36, 3)
	var hp = g.hp
	g.shield = 0
	tick_strike(g, 18)
	g.pos = g.center(blep) + Vector2(-40, 25)
	tick_strike(g, 5)
	assert(g.hp == hp)
	g.pos = g.center(blep) + Vector2(-185, 25)
	tick_strike(g, 3)
	assert(g.hp == hp - 1)
	g.shield = 0
	tick_strike(g, 3)
	assert(g.hp == hp - 1)
	print("PASS contact dashes, hover slam, cookie split, bowl return, hairball bounces and tongue tip")


func snap(g, id):
	if DisplayServer.get_name() == "headless": return
	g.queue_redraw()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://" + id + ".png")
