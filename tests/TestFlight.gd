extends "res://tests/GameTest.gd"

# Full delivery using the same inputs and collision detection as a player.
# No teleports, injected power, free kills or invulnerability.
const DT := 1.0 / 60.0
# Four representative orders by default. Add -- --all-routes to the command
# to drive all eighteen legal itineraries, including starts at both poles.
const CARDS := [
	[0, 1, 2], [1, 0, 3, 4], [0, 3, 4, 3, 0, 1], [0, 1, 2, 1, 0, 3],
	[4, 3, 0], [3, 0, 1], [0, 3, 4], [1, 0, 3], [2, 1, 0],
	[4, 3, 0, 1], [3, 0, 1, 2], [2, 1, 0, 3],
	[4, 3, 0, 1, 2, 1], [3, 4, 3, 0, 1, 2], [3, 0, 1, 2, 1, 0],
	[1, 0, 3, 4, 3, 0], [1, 2, 1, 0, 3, 4], [2, 1, 0, 3, 4, 3],
]


func _initialize():
	run.call_deferred()


func jump(g):
	var e = InputEventKey.new()
	e.keycode = KEY_SPACE
	e.pressed = true
	g._input(e)
	assert(g.mode == 1)


func run():
	seed(4729)
	var g = new_game()
	var passed = sample_runs(g) and menu_runs(g)
	g.queue_free()
	await process_frame
	quit(0 if passed else 1)


func sample_runs(g) -> bool:
	for n in 6:
		seed(3640 + n)
		g.begin_order(1)
		g.hits["pause"] = Rect2(905, 12, 40, 40)
		var second = -1
		var jumped = -100000.0
		for tick in 7200:
			if g.mode != 1: break
			if g.slide <= 0:
				if not g.mobs.is_empty():
					var mob = g.mobs.front()
					g.fire(g.center(mob))
				if g.level == 0:
					for gate in g.gates.visible_exits():
						var dx = gate[0].x - g.pos.x
						if gate[1] == 1 and gate[0].x != jumped and dx > 0 and dx < 131:
							jump(g)
							second = tick + 25
							jumped = gate[0].x
					if tick == second: jump(g)
				else:
					var target = g.mission.mailbox.y + 26 if g.mission.available else 185.0
					var err = target - g.pos.y - g.speed.y * 0.09
					Input.action_release("up")
					Input.action_release("down")
					if absf(err) > 6:
						Input.action_press("up" if err < 0 else "down")
			g._physics_process(DT)
		Input.action_release("up")
		Input.action_release("down")
		print("Run ", n, " mode ", g.mode, " level ", g.level, " time ", snapped(g.mission.time, 0.1), " hp ", g.hp, " score ", g.score, " combo ", g.shift_best)
		assert(g.mode == 4 and g.mission.delivered == 1)
	assert(g.profile.data.deliveries == 6)
	print("PASS street to sky, six complete deliveries with live movement and combat")
	return true


func menu_runs(g) -> bool:
	var count := CARDS.size() if "--all-routes" in OS.get_cmdline_user_args() else 4
	for i in count:
		var route: Array = CARDS[i]
		seed(10928 + route.size())
		if not fly_route(g, route):
			return false
	assert(g.profile.data.deliveries == 6 + count)
	print("PASS ", count, " multi-hop deliveries, including both pole pickups")
	return true


# Each card is selected via the real order menu. Drive the player with jumps,
# vertical input and aimed fire, letting gameplay grant every point of charge.
func fly_route(g, route: Array) -> bool:
	g.desk.activate(g, "home")
	var slot = [2, 3, 5].find(route.size() - 1)
	for attempt in 256:
		g.desk.activate(g, "orders")
		if g.deals[slot] == route:
			break
	assert(g.deals[slot] == route)
	g.desk.activate(g, "deal:" + str(slot))
	assert(g.level == route[0] and g.mission.path == route)
	var jump_at := -1
	var jumped := -INF
	var prior = g.profile.data.deliveries
	var at := 0
	for tick in 36000:
		if g.mode != 1:
			break
		Input.action_release("up")
		Input.action_release("down")
		if g.slide <= 0:
			var direction = g.ORDER.find(g.mission.goal()) - g.ORDER.find(g.level)
			for cat in g.mobs:
				var aim = g.center(cat)
				if 0 <= g.view(aim).x and g.view(aim).x <= 960:
					g.fire(aim)
					break
			if g.level == 2 and not g.terrain.rocks.is_empty():
				g.fire()
			if g.flying():
				var target = 185.0 if direction > 0 else 460.0
				if g.mission.available:
					target = g.mission.mailbox.y + 26
				var error = target - g.pos.y - g.speed.y * 0.09
				if absf(error) > 6:
					Input.action_press("up" if error < 0 else "down")
			else:
				for gate in g.gates.visible_exits():
					var dx = gate[0].x - g.pos.x
					var high = gate[0].y + 43 <= 326
					# Aim to descend onto the ledge inside the entrance.
					var takeoff := 157 if high else 109
					if gate[1] == direction and gate[0].x != jumped and dx > 0 and dx < takeoff:
						jump(g)
						jumped = gate[0].x
						if high:
							jump_at = tick + 25
				if tick == jump_at:
					jump(g)
		g._physics_process(DT)
		if g.stage != at:
			at = g.stage
			assert(at < route.size() and g.level == route[at] and g.mission.progress == at)
	Input.action_release("up")
	Input.action_release("down")
	print("Route ", route, " mode ", g.mode, " time ", snapped(g.mission.time, 0.1),
		" hp ", g.hp, " score ", g.score, " killer ", g.killer)
	assert(g.mode == 4 and g.mission.delivered == 1 and g.profile.data.deliveries == prior + 1)
	assert(g.stage == route.size() - 1 and g.mission.pickups == (1 if route.size() == 6 else 0))
	return true
