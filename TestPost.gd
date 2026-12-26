extends SceneTree

# Run with godot --headless --script res://TestPost.gd.
const DT := 1.0 / 60.0


func _initialize():
	run.call_deferred()


func pause_key(g):
	var event := InputEventKey.new()
	event.keycode = KEY_P
	event.pressed = true
	g._input(event)


func run():
	var g = load("res://Delivery.tscn").instantiate()
	g.set_meta("test_profile", true)
	root.add_child(g)
	g.set_physics_process(false)
	g.begin_order(1)
	assert(g.mode == 1 and g.level == 0 and g.mission.target == 1)
	assert(g.mission.delivered == 0 and not g.mission.available)
	assert(g.profile.data.ko.is_empty() and g.profile.data.killers.is_empty())
	g.switch_layer(1)
	assert(g.level == 0 and g.slide == 0)

	# Hostile fire must remember the review ID, not the old sprite index.
	g.mobs.clear()
	g.spawn_cat(700)
	var huh = g.mobs.back()
	huh.k = g.HUH
	huh.aim = g.pos - Vector2(0, 26)
	g.attack(huh)
	assert(not g.hazards.is_empty())
	for b in g.hazards:
		assert(b.source == 0)
	g.hazards.front().p = huh.aim
	g.shield = 0
	g._physics_process(DT)
	assert(g.hp == 4 and g.shield > 0 and g.mission.damaged)
	g.hurt(g.HUH)
	assert(g.hp == 4 and g.profile.data.ko.is_empty())
	assert(g.profile.data.killers.is_empty())
	g.hazards.clear()
	print("PASS hostile projectile source, damage immunity, attack alone does not unlock")

	# One reward per defeated actor, even when its final hit is reported twice.
	g.defeat(huh)
	assert(g.profile.data.ko.get("0", 0) == 1)
	var first_score = g.score
	g.defeat(huh)
	assert(g.kills == 1 and g.score == first_score and g.profile.data.ko["0"] == 1)
	for i in range(1, 12):
		g.spawn_cat(700)
		g.defeat(g.mobs.back())
		assert(g.kills == i + 1 and g.chain == mini(i + 1, 5))
		if i < 11:
			assert(g.fever <= 0)
	var credited := 0
	for count in g.profile.data.ko.values():
		credited += int(count)
	assert(credited == 12 and g.profile.data.combo == 12)
	assert(g.run_combo == 12 and g.chain == 5 and g.fever > 0)
	assert(g.energy() >= g.quota() and g.charge_age >= 0)
	print("PASS unique KO records and twelve-hit fever with five-times score cap")

	pause_key(g)
	assert(g.mode == 2)
	var paused = [g.pos, g.mission.time, g.streak, g.fever, g.charge_age]
	for i in 90:
		g._physics_process(DT)
	assert(paused == [g.pos, g.mission.time, g.streak, g.fever, g.charge_age])
	pause_key(g)
	assert(g.mode == 1)

	# Move onto a real upward gate, let the normal physics tick cross it.
	g.hp = 3
	g.charge_age = 1.0
	var gate = g.exit_at(0)
	if gate[1] != 1:
		gate = g.exit_at(1)
	assert(gate[1] == 1)
	g.camera_x = gate[0].x - 235
	g.pos = gate[0] + Vector2(0, 43)
	g.speed = Vector2.ZERO
	assert(g.portal_contact() == 1)
	g._physics_process(DT)
	assert(g.level == 1 and g.stage == 1 and g.slide > 0 and g.hp == 4)
	assert(g.energy() == 0 and not g.mission.available)
	var frozen = [g.mission.time, g.streak, g.fever]
	for i in 240:
		if g.slide <= 0:
			break
		g._physics_process(DT)
	assert(g.slide == 0 and frozen == [g.mission.time, g.streak, g.fever])
	print("PASS pause, charged portal, travel freeze and healing")

	g.shield = 10.0
	for i in 180:
		g._physics_process(DT)
	assert(g.mode == 1 and g.mission.available and g.energy() < g.quota())
	var first_box = g.mission.mailbox
	g.pos = first_box + Vector2(180, 26)
	g.camera_x = g.pos.x - 285
	g._physics_process(DT)
	assert(g.mission.missed and g.mission.mailbox != first_box and g.mode == 1)
	g.pos = g.mission.mailbox + Vector2(0, 26)
	g.camera_x = g.pos.x - 285
	g.speed = Vector2.ZERO
	g._physics_process(DT)
	assert(g.mode == 4 and g.mission.delivered == 1 and g.profile.data.deliveries == 1)
	assert("sent" in g.mission.seals and "first" not in g.mission.seals and "perfect" not in g.mission.seals)
	for i in 30:
		g._physics_process(DT)
	assert(g.profile.data.deliveries == 1)
	print("PASS destination challenge, replacement mailbox, exactly one delivery")

	var carry = [g.hp, g.score, g.stage]
	g.begin_order(0, true)
	assert(g.mode == 1 and g.level == 1 and g.mission.target == 0)
	assert(g.mission.time == 0 and not g.mission.available and not g.mission.damaged)
	assert(g.energy() == 0 and g.mission.delivered == 1 and carry == [g.hp, g.score, g.stage])
	g.hp = 1
	g.shield = 0
	g.hurt(g.HUH)
	assert(g.mode == 3 and g.killer == 0 and g.profile.data.killers.get("0", 0) == 1)
	assert("huh" in g.profile.data.stamps and g.profile.data.deliveries == 1)
	assert(g.mission.delivered == 1)
	print("PASS continuation, Huh attribution and stamp, previous delivery retained")
	g.queue_free()
	await process_frame
	quit()
