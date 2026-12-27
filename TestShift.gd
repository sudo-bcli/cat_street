extends SceneTree

# godot --headless --script res://TestShift.gd
# This integration test stages defeats and contacts, then runs real physics for
# gate entry, travel, arrival, the destination challenge and posting the letter.
const DT := 1.0 / 60.0
const ROUTES := [
	[0, 1, 2],             # Street to Orbit
	[2, 1, 0, 3],          # Orbit to Cavern
	[3, 0, 1, 2, 1, 0],    # Visit Street early, collect in Orbit, return
	[0, 3, 4, 3, 0, 1],    # Collect in Asia, finish in Sky
	[1, 0, 3, 4],          # Lose to Huh on Street, retry and deliver in Asia
]

func _initialize():
	run.call_deferred()


func run():
	seed(0x5A1F7)
	var g = load("res://Delivery.tscn").instantiate()
	g.set_meta("test_profile", true)
	root.add_child(g)
	g.set_physics_process(false)
	var success = play_shift(g)
	g.queue_free()
	await process_frame
	quit(0 if success else 1)


func select_card(g, route: Array) -> bool:
	var carry := [g.hp, g.score, g.stage, g.mission.delivered]
	var slot := [2, 3, 5].find(route.size() - 1)
	# Deal through the same menu action as a player. Don't invent a card.
	for attempt in 256:
		g.desk.activate(g, "orders")
		if g.deals[slot] == route:
			break
	assert(g.page == "orders" and g.deals[slot] == route, str(route))
	var key := InputEventKey.new()
	key.keycode = [KEY_1, KEY_2, KEY_3][slot]
	key.pressed = true
	g._input(key)
	assert(g.mode == 1 and g.page.is_empty() and g.mission.path == route)
	assert(g.level == route.front() and g.mission.target == route.back())
	assert(g.front.destination_text(g).ends_with(g.zone_name(route.back())))
	assert(g.mission.progress == 0 and g.mission.pickups == 0 and g.mission.gates == 0)
	assert(g.mission.time == 0 and not g.mission.damaged and g.mission.seals.is_empty())
	assert(g.energy() == 0 and g.run_combo == 0 and not g.mission.available)
	if carry[3] > 0:
		assert(carry == [g.hp, g.score, g.stage, g.mission.delivered])
	assert(g.mission.collecting == (route[0] == 2))
	if g.mission.collecting:
		assert(g.mobs.is_empty() and g.portals().is_empty())
		g.fire()
		assert(g.shots.is_empty())
		g.pause_game()
		var before = g.pos
		for i in 40: g._physics_process(DT)
		assert(g.pos == before and g.mission.collecting)
		g.pause_game()
		for i in 340:
			if not g.mission.collecting: break
			assert(g.mobs.is_empty() and g.terrain.rocks.is_empty())
			g._physics_process(DT)
		assert(not g.mission.collecting and g.pos.x>760)
		assert(g.mobs.size()==1 and g.energy()==0 and g.mission.time==0)
		print("PASS orbital mail handoff, pause, delayed combat and route clock")
	return true


func cross_goal(g, step: int) -> bool:
	var target = g.mission.path[step]
	assert(g.mission.goal() == target and not g.mission.ready(g.level))
	assert(g.goal_text().contains(g.zone_name(target)))
	assert(g.front.destination_text(g).ends_with(g.zone_name(g.mission.path.back())))
	var direction = g.ORDER.find(target) - g.ORDER.find(g.level)
	assert(g.destination(direction) == target)
	# Don't stop at a future delivery address on the outward leg.
	if g.level == g.mission.target:
		g.shield = 5
		for frame in 180:
			g._physics_process(DT)
		assert(g.mode == 1 and not g.mission.available and g.mission.challenge == 0)
	for count in g.quota():
		if g.energy() >= g.quota():
			break
		if g.mobs.is_empty():
			g.spawn_cat(720)
		g.defeat(g.mobs.front(), g.level == 4)
	assert(g.energy() >= g.quota() and g.charge_age >= 0)
	for frame in 24:
		g._physics_process(DT)
	var gate = g.exit_at(0)
	if gate[1] != direction:
		gate = g.exit_at(1)
	assert(gate[1] == direction)
	g.camera_x = gate[0].x - 235
	g.pos = gate[0] + Vector2(0, 27 if g.flying() else 43)
	g.speed = Vector2.ZERO
	assert(g.portal_contact() == direction)
	var old = [g.level, g.hp, g.stage, g.score, g.mission.time]
	g._physics_process(DT)
	assert(g.level == target and g.previous_zone == old[0] and g.slide > 0)
	assert(g.hp == mini(5, old[1] + 1) and g.stage == old[2] + 1 and g.score == old[3] + 500)
	assert(g.mission.gates == step and g.mission.progress == step)
	assert(g.energy() == 0 and g.charge_age < 0 and not g.mission.available)
	assert(g.mobs.size() == 1 and g.mobs.front().k in g.CAST[target])
	assert(g.pos.y == (310 if g.flying() else 492))
	for frame in ceili(g.duration / DT) + 2:
		if g.slide <= 0:
			break
		g._physics_process(DT)
	assert(g.slide == 0 and g.mission.time == old[4] and g.mission.challenge == 0)
	assert(g.mission.ready(target) == (step == g.mission.path.size() - 1))
	return true


func finish_card(g, miss: bool) -> bool:
	var total = g.profile.data.deliveries
	var shift = g.mission.delivered
	if miss:
		g.shield = 0
		g.hurt(g.mobs.front().k)
		assert(g.hp == 4 and g.mission.damaged)
	g.shield = 5
	for frame in 150:
		g._physics_process(DT)
	assert(g.mode == 1 and not g.mission.available)
	for frame in 20:
		g._physics_process(DT)
	assert(g.mission.available and g.energy() < g.quota())
	if miss:
		var previous = g.mission.mailbox
		g.pos = previous + Vector2(180 * g.mission.approach, 26)
		g.camera_x = g.pos.x - 285
		g._physics_process(DT)
		assert(g.mission.missed and g.mission.mailbox != previous and g.mode == 1)
	g.pos = g.mission.mailbox + Vector2(0, 26)
	g.speed = Vector2.ZERO
	g.camera_x = g.pos.x - 285
	g._physics_process(DT)
	assert(g.mode == 4 and g.mission.delivered == shift + 1)
	assert("sent" in g.mission.seals)
	assert(("first" in g.mission.seals) == not miss)
	assert(("perfect" in g.mission.seals) == not miss)
	for frame in 30:
		g._physics_process(DT)
	assert(g.profile.data.deliveries == total + 1)
	return true


func confirm_result(g, action: String, confirm_key: Key) -> void:
	# Headless tests do not draw the result buttons.
	g.hit(action, Rect2(549,408,244,48))
	var result_mode = g.mode
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = KEY_SPACE
	for repeat in [false, true, false]:
		event.echo = repeat
		g._input(event)
		assert(g.mode == result_mode and g.page.is_empty())
	event.keycode = confirm_key
	g._input(event)


func play_shift(g) -> bool:
	assert(g.profile.data.deliveries == 0 and g.profile.data.stamps.is_empty())
	for n in 4:
		var route: Array = ROUTES[n]
		if not select_card(g, route):
			return false
		for step in range(1, route.size()):
			if not cross_goal(g, step):
				return false
		assert(g.mission.pickups == (1 if route.size() == 6 else 0))
		if not finish_card(g, n == 1):
			return false
		assert(g.mission.delivered == n + 1 and g.profile.data.deliveries == n + 1)
		print("PASS delivery ", route, ", seals ", g.mission.seals)
	for stamp in ["orbit", "mars", "perfect", "asia", "stomp"]:
		assert(g.profile.data.stamps.count(stamp) == 1)
	assert(not "lost" in g.profile.data.stamps)
	var saved_score = g.profile.data.best
	var route: Array = ROUTES.back()
	if not select_card(g, route) or not cross_goal(g, 1):
		return false
	assert(g.level == 0 and g.mobs.front().k == g.HUH)
	g.hp = 1
	g.shield = 0
	g.hurt(g.HUH)
	assert(g.mode == 3 and g.killer == g.HUH and g.profile.data.killers["0"] == 1)
	assert(g.mission.delivered == 4 and g.profile.data.deliveries == 4)
	assert("huh" in g.profile.data.stamps and g.profile.data.best >= saved_score)
	var retained = g.profile.data.stamps.duplicate()
	confirm_result(g, "retry", KEY_ENTER)
	assert(g.mode == 1 and g.level == route[0] and g.mission.path == route)
	assert(g.hp == 5 and g.score == 0 and g.stage == 0 and g.killer == -1)
	assert(g.mission.progress == 0 and g.mission.delivered == 0 and not g.mission.damaged)
	assert(g.profile.data.stamps == retained and g.profile.data.deliveries == 4)
	for step in range(1, route.size()):
		if not cross_goal(g, step):
			return false
	if not finish_card(g, false):
		return false
	assert(g.mission.delivered == 1 and g.profile.data.deliveries == 5)
	var saved = JSON.parse_string(FileAccess.get_file_as_string(g.profile.folder + g.profile.MAIN))
	assert(saved.deliveries == 5 and saved.stamps == retained and saved.killers["0"] == 1)
	confirm_result(g, "orders", KEY_KP_ENTER)
	assert(g.mode == 4 and g.page == "orders")
	print("PASS Space ignored on result cards, Enter retries, keypad Enter continues")
	print("PASS both pickups, carry, stamps, Huh defeat, same-card retry and saved deliveries")
	return true
