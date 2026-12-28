extends RefCounted
## A single charge creates a repeating sequence of exits in both directions.
## The generator uses platform indices so a long detour needs no extra memory.

# Six odd gaps span 24 ledges. Each gap flips the route, and a full
# cycle repeats at the original height parity in either direction.
const CYCLE := 24
const STEP := 345.0
var g

# Anchor exits once per charge, so turning back never rerolls a missed portal.
var gate_origin := 0
var gate_sign := 1
var first_up := true
var back_origin := 0
var exit_spacing := [3, 5, 5, 3, 5, 3]


func _init(game):
	g = game


func protected_index(index: int) -> bool:
	if g.charge_age < 0: return false
	# Terrain checks this before creating a moving or crumbling ledge.
	# Querying g.platform() here would recurse back into Terrain.
	var delta = (index - gate_origin) * gate_sign
	var n = delta if delta >= 0 else (back_origin - index) * gate_sign
	if n < 0: return false
	var slot = posmod(n, CYCLE)
	var cursor = 0
	for gap in exit_spacing:
		if slot == cursor: return true
		cursor += gap
	return false


func _route_for(r: Rect2) -> int:
	if g.level == 4: return 1
	return 1 if r.position.y <= 326 else -1


func place_exits() -> void:
	gate_sign = -1 if g.speed.x < 0 else 1
	first_up = randf() < 0.5
	exit_spacing.shuffle()
	var edge = maxf(g.camera_x + 1080, g.pos.x + 1040) if gate_sign > 0 else minf(g.camera_x - 120, g.pos.x - 1040)
	var index = (edge - 355.0) / STEP
	gate_origin = ceili(index) if gate_sign > 0 else floori(index)
	if not g.flying() and g.level != 4 and (_route_for(g.platform(gate_origin, g.level)) == 1) != first_up:
		gate_origin += gate_sign

	# Leave a clear area on both sides of the player at unlock.
	back_origin = gate_origin - 7 * gate_sign
	while (g.pos.x - (back_origin * STEP + 355)) * gate_sign < 1040:
		back_origin -= gate_sign * 2


# Non-negative indices follow the initial travel direction. Index -1 starts
# the sequence behind the courier. Return [world position, vertical direction].
func exit_at(n: int) -> Array:
	var k = n if n >= 0 else -1 - n
	var sign_x = gate_sign if n >= 0 else -gate_sign
	var index = (gate_origin if n >= 0 else back_origin) + sign_x * floori(float(k) / exit_spacing.size()) * CYCLE
	for j in posmod(k, exit_spacing.size()): index += sign_x * exit_spacing[j]
	if g.flying():
		var up = g.level != 2 and (first_up if posmod(n, 2) == 0 else not first_up)
		return [Vector2(index * STEP + 355, 161 if up else 438), 1 if up else -1]
	var ledge = g.platform(index, g.level)
	return [Vector2(ledge.get_center().x - 50, ledge.position.y - 43), _route_for(ledge)]


func visible_exits() -> Array:
	var result = []
	if g.mission.collecting or g.energy() < g.quota() or g.slide > 0 or g.mission.ready(g.level): return result
	var cycle = floori(((g.camera_x + 480 - 355) / STEP - gate_origin) * gate_sign / CYCLE)
	var start = cycle * exit_spacing.size()
	for n in range(start - 3, start + 10):
		var gate = exit_at(n)
		if absf(gate[0].x - g.camera_x - 480) < 550: result.append(gate)
	return result


func contact() -> int:
	if g.charge_age < 0.35: return 0
	for gate in visible_exits():
		var delta = g.pos - Vector2(0, 27) - gate[0]
		if absf(delta.x) > 33 or absf(delta.y) > 46: continue
		# A jump through the underside of a platform should never choose a route.
		if not g.flying() and (g.speed.y < 0 or g.pos.y > gate[0].y + 44): continue
		return gate[1]
	return 0


func draw():
	for gate in visible_exits():
		var p = g.view(gate[0])
		if p.x < -45 or p.x > 1005: continue
		if g.level == 4: p.y = 555 - p.y
		var direction = gate[1]
		var color = g.GOLD if direction > 0 else Color("4ef2ff")
		var target = g.zone_name(g.destination(direction))
		if g.mission.target >= 0 and signi(g.ORDER.find(g.mission.goal()) - g.ORDER.find(g.level)) == direction:
			target = "★ " + target
		var pulse = sin(g.t * 5 + p.x * 0.01)
		g.draw_set_transform(p, 0, Vector2(0.73, 1))
		for n in 5:
			g.draw_circle(Vector2.ZERO, 50 - n * 2 + pulse, Color(color, 0.08))
		g.draw_circle(Vector2.ZERO, 41, Color("201645dc"))
		g.draw_arc(Vector2.ZERO, 40, 0, TAU, 60, color, 4, true)
		g.draw_arc(Vector2.ZERO, 36, 0, TAU, 60, Color.WHITE, 1.5, true)
		for n in 3:
			var a = g.t * direction * 3 + TAU * n / 3
			g.draw_arc(Vector2.ZERO, 30 + pulse * 2, a, a + 1.36, 22, color, 2.8, true)
			g.draw_circle(Vector2.RIGHT.rotated(-a) * 46, 3, Color.WHITE)
		g.draw_set_transform(Vector2.ZERO)
		g.sprite(g.arrows[0 if direction > 0 else 1], p + Vector2(0, -direction * pulse * 3), Vector2(42, 35))
		var tag = Vector2(clampf(p.x, 51, 909), p.y + (59 if g.level == 4 else -60))
		var width = g.face_font.get_string_size(target, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		g.box(Rect2(tag - Vector2(width / 2 + 9, 11), Vector2(width + 18, 22)), g.INK)
		g.text_at(target, Rect2(tag - Vector2(width / 2 + 7, 11), Vector2(width + 14, 22)), 16, color)


func draw_charge():
	var p = g.field.hero_center()
	var glow = g.field.hero_height(g.level) / 60.0
	var pulse = sin(8 * g.t)
	for i in 6: g.draw_circle(p, (48 - i * 3 + pulse * 3) * glow, Color(1, 0.8, 0.16, 0.084))
	for i in 10:
		var a = g.t * 2.7 + TAU * i / 10
		var q = p + Vector2(cos(a) * 42, sin(a) * 33) * glow
		var r = 2.8 + 1.8 * sin(9 * g.t + i)
		g.draw_colored_polygon(PackedVector2Array([q - Vector2(r, 0), q - Vector2(0, 1.8 * r), q + Vector2(r, 0), q + Vector2(0, 1.8 * r)]), g.PAPER if i % 2 else g.GOLD)
	if g.charge_age < 0.62:
		g.draw_arc(p, 32 * glow + g.charge_age * 132, 0, TAU, 64, Color(g.GOLD, 1 - g.charge_age / 0.62), 4, true)
		var tag = Vector2(clampf(p.x, 64, 896), p.y + 69 if p.y < 150 else p.y - 70)
		g.box(Rect2(tag - Vector2(49, 12), Vector2(98, 24)), g.INK)
		g.text_at(g.loc("充能完毕", "CHARGED!"), Rect2(tag - Vector2(48, 12), Vector2(96, 24)), 16, g.GOLD)
