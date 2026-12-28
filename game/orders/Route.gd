extends RefCounted
## Tracks one itinerary from pickup to mailbox and counts deliveries across a shift.

# Read bottom to top. The zone IDs also index art and music, so keep their values stable.
const WORLD_ORDER = [4, 3, 0, 1, 2]
const LENGTHS = [2, 3, 5]
var path := []
var progress := 0
var gates := 0
var pickups := 0
# Origin handoff is separate from a long route's turnaround pickup.
var collecting := false
var letter := Vector2.ZERO
var handoff := 0.0
var origin := 0
var target := -1
var delivered := 0
var time := 0.0
var damaged := false
var best_chain := 0
var missed := false
var available := false
var mailbox := Vector2.ZERO
var challenge := 0.0
var approach := 1
var slot := 0
var seals: Array = []


# Pick a random valid path, with at most one turn. The long order
# collects a parcel at one pole and delivers it on the way back.
static func offers() -> Array:
	var cards = []
	for count in LENGTHS:
		var paths = []
		for start in 5:
			for direction in [-1, 1]:
				var i = start
				var step = direction
				var card = [WORLD_ORDER[start]]
				for hop in count:
					if i + step not in range(5):
						if hop == 0 or count < 5: break
						step = -step
					i += step
					card.append(WORLD_ORDER[i])
				if card.size() != count + 1 or card[0] == card[-1]: continue
				if count == 5 and abs(start - i) > 3: continue
				paths.append(card)
		var unique = paths.filter(func(p):
			for other in cards:
				if other[0] == p[0] and other[-1] == p[-1]: return false
			return true)
		cards.append((paths if unique.is_empty() else unique).pick_random())
	return cards


func goal() -> int:
	return path[mini(progress + 1, path.size() - 1)] if not path.is_empty() else target


func ready(here: int) -> bool:
	return here == target and progress == path.size() - 1


# Every crossing counts toward the detour stamp. Only the next scheduled stop
# advances progress. Return true at the turnaround to trigger the pickup notice.
func crossed(zone):
	gates += 1
	if progress + 1 < path.size() and zone == goal():
		progress += 1
		if path.size() == 6 and zone in [2, 4] and progress < 5:
			pickups += 1
			return true
	return false


func begin(here: int, destination: int, continuing: bool, itinerary = []):
	path = itinerary.duplicate() if not itinerary.is_empty() else [here, destination]
	progress = 0
	pickups = 0
	gates = 0
	if not continuing:
		delivered = 0
	origin = here
	collecting = here == 2 and path.size() >= 3
	handoff = 0.0
	target = destination
	time = 0
	damaged = false
	best_chain = 0
	missed = false
	seals.clear()
	enter()


func collect(g, dt: float) -> bool:
	if g.pos.x < letter.x - 86 and handoff == 0.0: return false
	handoff = minf(1.0, handoff + dt / 0.38)
	if handoff < 1.0: return false
	collecting = false
	return true


func draw_letter(g):
	var pulse = sin(g.t * 4.5)
	var start = g.view(letter) + Vector2(0, pulse * 6)
	var hero = g.view(g.pos) - Vector2(0, 28)
	var u = smoothstep(0.0, 1.0, handoff)
	var p = start.lerp(hero, u) - Vector2(0, 48 * sin(PI * u))
	var ink = Color("281b37")
	var gold = Color("ffdb72")
	if handoff == 0:
		# A fixed course marker is still visible when the courier wanders left.
		var sign_at = Vector2(minf(start.x, 882), start.y)
		var width = 138
		var tag = Rect2(sign_at + Vector2(-width * 0.5, -100), Vector2(width, 36))
		g.rounded(tag, ink, 11, gold, 2)
		g.text_at(g.loc("取信点", "Pickup point"), tag.grow(-3), 19, gold)
		g.draw_colored_polygon(PackedVector2Array([tag.get_center() + Vector2(-7, 16), tag.get_center() + Vector2(7, 16), tag.get_center() + Vector2(0, 27)]), ink)
		var dx = sign_at.x - hero.x
		for i in 3:
			if dx < 196: break
			var q = hero.lerp(sign_at, 0.5) + Vector2(22 * (i - 1) + pulse * 4, 0)
			var arrow = PackedVector2Array([q - Vector2(8, 11), q + Vector2(3, 0), q - Vector2(8, -11)])
			g.draw_polyline(arrow, ink, 10, true)
			g.draw_polyline(arrow, gold if i == int(g.t * 5) % 3 else Color("fff7db"), 5, true)
		if start.x > 890:
			g.icon(0, sign_at, 82)
			return
	for j in 4:
		g.draw_circle(p, (60 - j * 8) * (1 - u), Color(1, 0.85, 0.42, 0.085))
	g.draw_arc(p, 46 + 2 * pulse + u * 30, 0, TAU, 64, Color(gold, 1 - u), 2.5, true)
	for j in 4:
		var a = g.t * 0.8 + j * PI / 2
		var q = p + Vector2.RIGHT.rotated(a) * (52 + u * 48)
		g.draw_line(q - Vector2(0, 6), q + Vector2(0, 6), Color(gold, 1 - u), 3, true)
		g.draw_line(q - Vector2(4, 0), q + Vector2(4, 0), Color(gold, 1 - u), 3, true)
	g.icon(0, p, 104 - 80 * u, -0.12 + 0.04 * pulse + u * 0.6)


# A crossing resets the local mailbox encounter. Keep damage and time for the whole order.
func enter():
	available = false
	challenge = 0
	mailbox = Vector2.ZERO
	slot = 0


func step(g, dt: float) -> bool:
	if target < 0: return false
	time += dt
	if not ready(g.level): return false
	# Enough time for the first cat's telegraph and pass. No second energy quota.
	challenge += dt
	if not available and challenge >= 2.65:
		available = true
		place(g)
	if not available: return false
	var delta = g.pos - Vector2(0, 26) - mailbox
	if absf(delta.x) < 42 and absf(delta.y) < 50:
		delivered += 1
		seals.append("sent")
		if not damaged: seals.append("perfect")
		if not missed: seals.append("first")
		return true
	if absf(delta.x) > 810 or delta.x * approach > 145:
		missed = true
		slot += 1
		place(g)
	return false


func place(g):
	approach = -1 if g.speed.x < -10 else 1
	var y = [263, 370, 183][slot % 3] if g.flying() else 459
	mailbox = Vector2(g.pos.x + approach * 475, y)


func draw(g):
	if not available or not ready(g.level): return
	var p = g.view(mailbox)
	if g.level == 4: p.y = 555 - p.y
	if p.x < -40 or p.x > 1000: return
	var phase = sin(g.t * 5)
	var ink = Color("392037")
	var red = Color("da4235")
	var cream = Color("fff1c3")
	for j in 5:
		g.draw_circle(p, 61 - j * 7 + 3 * phase, Color(1, 0.81, 0.16, 0.095))
	g.draw_arc(p, 39 + phase * 3, 0, TAU, 48, Color("ffe58a"), 2, true)
	if not g.flying():
		g.draw_rect(Rect2(p + Vector2(-5, 2), Vector2(10, 32)), ink)
		g.draw_rect(Rect2(p + Vector2(-3, 2), Vector2(6, 32)), Color("99614e"))
	else:
		for d in [-1, 1]:
			for j in 3:
				var a = p + Vector2(d * 15, j * 6)
				var b = a + Vector2(d * (23 - j * 5), -6 + phase * 4)
				g.draw_line(a, b, ink, 9, true)
				g.draw_line(a, b, cream, 6, true)
	g.rounded(Rect2(p + Vector2(-22, -24), Vector2(44, 46)), red, 7, ink, 3)
	g.rounded(Rect2(p + Vector2(-25, -24), Vector2(50, 12)), Color("ff7650"), 5, ink, 3)
	g.rounded(Rect2(p + Vector2(-15, -8), Vector2(30, 5)), ink, 2)
	g.icon(0, p + Vector2(0, 10), 24)
	for j in 4:
		var q = p + Vector2.RIGHT.rotated(g.t + j * PI / 2) * 47
		g.draw_line(q - Vector2(0, 5), q + Vector2(0, 5), cream, 2)
		g.draw_line(q - Vector2(3, 0), q + Vector2(3, 0), cream, 2)
	var y = (49 if p.y < 120 else -71) + phase * 2
	g.rounded(Rect2(p + Vector2(-47, y), Vector2(94, 26)), ink, 8)
	g.text_at(g.loc("投递邮箱", "DELIVER"), Rect2(p + Vector2(-47, y), Vector2(94, 26)), 15, cream)
	if p.y < 120: return
	g.draw_colored_polygon(PackedVector2Array([p + Vector2(-7, y + 25), p + Vector2(7, y + 25), p + Vector2(0, y + 33)]), ink)
