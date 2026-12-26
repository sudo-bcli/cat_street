extends SceneTree

# godot --headless --script res://TestStamps.gd
# Every scene gets its own test_profile before _ready. No player files are read.
const Profile := preload("res://Asset/Post/Profile.gd")
const GAME := preload("res://Delivery.tscn")
const DT := 1.0 / 60.0
var g
var folders := []


func _initialize():
	run.call_deferred()


func new_scene():
	g = GAME.instantiate()
	g.set_meta("test_profile", true)
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	folders.append(g.profile.folder)


func run():
	new_scene()
	var ok = check_first_lives()
	if ok:
		# Destroy the scene and its in-memory counters, then restart with the same
		# disposable profile. Check the next defeat crosses the persistent threshold.
		var previous = g.profile.folder
		g.free()
		new_scene()
		g.profile.free()
		g.profile = Profile.new()
		g.profile.folder = previous
		g.add_child(g.profile)
		g.profile.startup()
		ok = check_returning_player() and check_asia() and check_orbit() and check_collection()
	g.free()
	for path in folders:
		if path.begins_with(OS.get_temp_dir().path_join("cat-street-qa-%d-" % OS.get_process_id())):
			for file in [Profile.MAIN, Profile.PREVIOUS, Profile.BEFORE_IMPORT]:
				if FileAccess.file_exists(path + file):
					DirAccess.remove_absolute(path + file)
			DirAccess.remove_absolute(path)
	quit(0 if ok else 1)


func die(id):
	g.hp = 1
	g.shield = 0
	g.hurt(id)
	g.hurt(id)


func check_first_lives() -> bool:
	assert(g.profile.data.stamps.is_empty())
	g.begin_order(1)
	g.shield = 0
	g.hurt(g.HUH)
	assert(g.profile.data.stamps.is_empty() and g.profile.data.killers.is_empty())
	die(-2)
	assert(g.killer == -2 and g.profile.data.killers.is_empty())
	g.begin_order(1)
	die(g.MILK)
	assert(g.profile.data.stamps.is_empty() and g.profile.data.killers["9"] == 1)
	for i in range(1, 5):
		g.begin_order(1)
		die(g.HUH)
		assert(g.mode == 3 and g.killer == 0 and g.profile.data.killers["0"] == i)
		assert(g.fresh_stamps == (["huh"] if i == 1 else []))
		assert(g.profile.data.stamps == ["huh"] and g.profile.data.ko.is_empty())
	print("PASS Huh requires a lethal hit, mixed causes cannot earn Refused")
	return true


func check_returning_player() -> bool:
	assert(g.profile.data.stamps == ["huh"] and g.profile.data.killers["0"] == 4)
	for i in [5, 6]:
		g.begin_order(1)
		die(g.HUH)
		assert(g.profile.data.killers["0"] == i and g.profile.data.stamps.count("refused") == 1)
		assert(g.fresh_stamps == (["refused"] if i == 5 else []))
	print("PASS Refused unlocks on the fifth matching death across sessions")
	return true


func cross_gate(direction: int) -> bool:
	# Satisfy charge directly, keeping actual exit placement and contact checks.
	var destination = g.destination(direction)
	g.kills = g.quota()
	g.charge_age = 1.0
	g.place_exits()
	var gate = g.exit_at(0)
	if gate[1] != direction:
		gate = g.exit_at(1)
	g.pos = gate[0] + Vector2(0, 27 if g.flying() else 43)
	g.camera_x = gate[0].x - 235
	g.speed = Vector2.ZERO
	g.switch_layer(direction)
	if g.level != destination or g.slide <= 0:
		return false
	g._physics_process(g.duration + DT)
	return g.slide == 0


func finish() -> bool:
	var previous = g.profile.data.deliveries
	g.mission.step(g, 2.7)
	if not g.mission.available:
		return false
	g.pos = g.mission.mailbox + Vector2(0, 26)
	g.camera_x = g.pos.x - 285
	g._physics_process(DT)
	g._physics_process(DT)
	return g.mode == 4 and g.profile.data.deliveries == previous + 1


func ko(id: int, stomp := false) -> void:
	g.spawn_cat(700)
	var mob = g.mobs.back()
	mob.k = id
	g.defeat(mob, stomp)
	g.defeat(mob, stomp)


func check_asia() -> bool:
	g.begin_order(1, false, [0, 3, 4, 3, 0, 1])
	for i in 3:
		ko(g.HUH, true)
	assert("stomp" not in g.profile.data.stamps and g.profile.data.ko["0"] == 3)
	assert(cross_gate(-1) and "asia" not in g.profile.data.stamps)
	assert(cross_gate(-1) and "asia" in g.profile.data.stamps)
	for stomp in [true, true, false, true, true]:
		ko(21, stomp)
	assert("stomp" not in g.profile.data.stamps)
	g.shield = 0
	g.hurt(21)
	for i in 2:
		ko(21, true)
	assert("stomp" not in g.profile.data.stamps)
	ko(21, true)
	ko(21, true)
	assert(g.profile.data.stamps.count("stomp") == 1 and g.fresh_stamps.count("stomp") == 1)
	assert(cross_gate(1) and cross_gate(-1))
	assert(g.hp == 5 and g.mission.damaged and g.fresh_stamps.count("asia") == 1)
	assert(cross_gate(1) and cross_gate(1) and cross_gate(1))
	assert(finish() and "perfect" not in g.profile.data.stamps and "mars" not in g.profile.data.stamps)
	print("PASS Asia, three consecutive stomps, damage remains after gate healing")
	return true


func shoot_meteors(count: int, destroyed: int) -> bool:
	var energy = g.energy()
	var ko_counts = g.profile.data.ko.duplicate()
	var fired := 0
	g.terrain._wave(g, count)
	for i in 280:
		for rock in g.terrain.rocks:
			if rock.age >= 1.0:
				if fired < 3 * destroyed:
					g.shots.append([rock.p + Vector2(g.camera_x, 0), Vector2.ZERO, 1.25])
					fired += 1
				else:
					rock.p.x = -150
		g.terrain.update(g, DT)
	return g.terrain.rocks.is_empty() and g.energy() == energy + destroyed and g.profile.data.ko == ko_counts


func check_orbit() -> bool:
	g.begin_order(2, false, [0, 1, 2])
	for i in 9:
		assert(cross_gate(-1 if i % 2 == 0 else 1))
	assert(g.mission.gates == 9 and "lost" not in g.profile.data.stamps)
	assert("orbit" not in g.profile.data.stamps and "mars" not in g.profile.data.stamps)
	assert(cross_gate(1) and g.mission.gates == 10)
	assert("lost" in g.profile.data.stamps and "orbit" not in g.profile.data.stamps)
	assert(cross_gate(1) and cross_gate(1))
	assert(g.fresh_stamps.count("lost") == 1 and g.fresh_stamps.count("orbit") == 1)
	assert("mars" not in g.profile.data.stamps and "perfect" not in g.profile.data.stamps)
	assert(shoot_meteors(3, 2) and shoot_meteors(1, 1))
	assert("shower" not in g.profile.data.stamps)
	assert(shoot_meteors(3, 3) and shoot_meteors(3, 3))
	assert(g.fresh_stamps.count("shower") == 1)
	assert(finish() and "mars" in g.profile.data.stamps and "perfect" in g.profile.data.stamps)
	assert(g.profile.data.deliveries == 2)
	print("PASS ten gates in one order, Orbit visit vs delivery, intact run and complete shower")
	return true


func check_collection() -> bool:
	g.begin_order(1)
	for zone in 5:
		g.level = zone
		g.arrive()
		for id in g.CAST[zone]:
			if id != 48:
				ko(id)
	assert(g.profile.data.ko.size() == 42 and "cats" not in g.profile.data.stamps)
	g.level = 0
	g.arrive()
	ko(48)
	assert(g.profile.data.ko["48"] == 1 and "cats" in g.profile.data.stamps)
	ko(48)
	assert(g.profile.data.ko["48"] == 2 and g.fresh_stamps.count("cats") == 1)
	var saved := Profile.new()
	saved.folder = g.profile.folder
	saved.startup()
	assert(saved.data.ko.size() == 43 and saved.data.stamps.size() == 10)
	for stamp in Profile.STAMPS:
		assert(saved.data.stamps.count(stamp) == 1)
	saved.free()
	print("PASS 43 distinct cat IDs, duplicate KO rejection, all ten stamps persisted exactly once")
	return true
