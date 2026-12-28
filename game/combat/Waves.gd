extends RefCounted
## Schedules groups after the opening solo and staggers their attack warnings.

# Stage selects a row across the entire shift. Each zone restarts at column zero.
# Each entry is the requested number of cats in one wave.
const PATTERNS = [
	[1, 2, 1, 2, 2, 1],
	[2, 1, 2, 2, 1, 2],
	[2, 2, 3, 1, 2, 2],
	[2, 3, 2, 2, 3, 2],
	[3, 2, 3, 2, 2],
]
const CAP := 5
const STAGGER := 0.46
const ENTER := 0.30
var index := 0
var last_warning := -10.0


func reset():
	index = 0
	last_warning = -10.0


func count_for(stage: int) -> int:
	var row: Array = PATTERNS[mini(stage, PATTERNS.size() - 1)]
	return row[index % row.size()]


func tick(g, dt: float):
	g.spawn_clock -= dt
	# No active combat while carrying out the handoff or approaching the final mailbox.
	if g.mission.ready(g.level) or g.mission.collecting or g.slide > 0: return
	var charged: bool = g.energy() >= g.quota()
	if charged:
		if g.charge_age < 1.6: return
		for gate in g.gates.visible_exits():
			if absf(gate[0].x - g.pos.x) < 380: return
	elif g.mobs.is_empty():
		# Follow a quick clear promptly, without stealing the opening breather.
		g.spawn_clock = minf(g.spawn_clock, 0.70 if g.stage == 0 else 0.48)
	if g.spawn_clock > 0: return
	var dir = 1 if g.speed.x >= 0 else -1
	var room: int = CAP - g.mobs.size()
	var wanted: int = 1 if charged else count_for(g.stage)
	if g.level == 2 and not g.terrain.rocks.is_empty():
		wanted = mini(wanted, 1 if g.terrain.rocks.size() > 1 else 2)
	if room < mini(wanted, 2) or (charged and not g.mobs.is_empty()): return
	var n = mini(wanted, room)
	var edge = 960.0 if dir == 1 else 0.0
	if (g.camera_x + edge - g.pos.x) * dir < 490: return
	# Wait for the front of the preceding group to clear the entrance.
	for m in g.mobs:
		var distance = (edge - g.view(m.p).x) * dir
		if distance < 292 and distance > -130: return
	if n == 1:
		g.spawn_cat(edge + dir * 33)
	else:
		formation(g, n, edge, dir)
	index += 1
	var gap = [0.0, 1.78, 2.28, 2.58][n] - minf(g.stage * 0.07, 0.35)
	g.spawn_clock = 2.25 if charged else gap * g.SPAWN_INTERVAL_SCALE[g.level]


func formation(g, n: int, edge: float, dir: int):
	var left: int = g.mobs.size()
	for i in n:
		g.spawn_cat(edge + dir * 33)
	var group: Array = g.mobs.slice(left)
	for m in group:
		m.erase("ledge")
	# Switch the leading lane, keeping each member's original type and attack.
	var reverse = index % 2 == 1
	var targets: Array = []
	if g.flying():
		var high: float = 227.0
		var low: float = 449.0
		if n == 3:
			targets.append(Vector2(edge - dir * 170, 334))
		targets.append(Vector2(edge - dir * (36 if n == 3 else 94), low if reverse else high))
		targets.append(Vector2(edge - dir * 12, high if reverse else low))
	else:
		var ledge_slot: int = 0 if reverse else 1
		if group[ledge_slot].k == g.SPIN: ledge_slot = 1 - ledge_slot
		var idx: int = roundi((g.camera_x + edge - dir * 125 - 415) / 345.0)
		var platform: Rect2 = g.platform(idx, g.level)
		# Stand on a real ledge, including a moving one in Asia. Never use a broken ledge.
		var center: Vector2 = platform.get_center()
		var d: float = (center.x - g.pos.x) * dir
		if platform.size.x <= 0 or d < 340 or d > 925:
			idx += dir if d < 340 else -dir
			platform = g.platform(idx, g.level)
			center = platform.get_center()
			d = (center.x - g.pos.x) * dir
		if platform.size.x <= 0 or d < 325 or d > 935:
			ledge_slot = -1
		var ground_slot = 0
		for i in n:
			if i == ledge_slot:
				group[i].ledge = idx
				var px = clampf(g.camera_x + edge - dir * 82, center.x - 20, center.x + 20)
				targets.append(Vector2(px - g.camera_x, platform.position.y))
			else:
				var x = edge - dir * (195.0 if n == 3 else 90.0) + dir * ground_slot * 175
				targets.append(Vector2(x, 492))
				ground_slot += 1
	for i in n:
		var m = group[i]
		var goal: Vector2 = targets[i]
		goal.x += g.camera_x
		if g.flying(): goal.y = maxf(goal.y, g.flight_floor(m.k))
		m.home = goal
		m.entry_x = g.camera_x + edge + dir * (38 + 48 * i)
		m.p = Vector2(m.entry_x, goal.y)
		m.dir = -dir
		m.delay = STAGGER * i


# Tick the idle pose throughout entry without advancing attack, aim or telegraph timers.
func staging(g, m, dt: float) -> bool:
	# Retire pursuers as soon as the camera leaves them behind, even mid-warning.
	# Previously released shots retain their original trajectories.
	if absf(g.view(m.p).x - 480) > 530 and (m.p.x - g.pos.x) * g.speed.x < 0:
		g.mobs.erase(m)
		return true
	if m.has("entry_x"):
		var u = minf(1.0, m.age / ENTER)
		m.p.x = lerpf(m.entry_x, m.home.x, 1.0 - (1.0 - u) * (1.0 - u))
		if u >= 1: m.erase("entry_x")
		return true
	if m.get("delay", 0.0) > 0:
		m.delay -= dt
		return true
	return false


# Varying attack lengths drift out of step. Reserve a visible warning slot,
# but keep tracking the player while waiting for it.
func wait_for_warning(g, m, dt: float) -> bool:
	if m.clock >= 0.85 or m.clock + dt < 0.85: return false
	if g.t - last_warning < 0.36 or absf(g.view(m.p).x - 480) > 495: return true
	last_warning = g.t
	return false
