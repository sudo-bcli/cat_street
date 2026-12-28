extends RefCounted
## Builds enemy attacks by stable cat ID and updates each hazard by its style.
## Warnings and collisions share the same world coordinates, even in inverted Asia.

const INK := Color("291834")
const CREAM := Color("fff8d7")
const GOLD := Color("ffcb41")
const SKY := Color("53e0fd")
const RED := Color("ff4651")
const PINK := Color("ff95c7")
const LIME := Color("acd84d")
const START := 1.46
const DASH := 0.88


func _shot(g, at: Vector2, velocity: Vector2, style: String, r = 10.0, gravity = 0.0, life = 3.5, delay = 0.0) -> Dictionary:
	var b: Dictionary = g.hazard(at, velocity, style, r, gravity, life)
	b.origin = at
	b.age = -delay
	return b


func _dir(m, origin: Vector2, use_lock := false) -> Vector2:
	var target: Vector2 = m.get("lock", m.aim) if use_lock else m.aim
	var v := origin.direction_to(target)
	return Vector2(m.dir, 0) if v.is_zero_approx() else v


func _slant(m, at: Vector2) -> Vector2:
	return Vector2(m.dir, 0.42 if m.aim.y > at.y else -0.42).normalized()


func _landing(m) -> float:
	# Hug the same lane as the cat, leaving room above to jump out of the squeeze.
	return m.p.y - 24.0


func _bang(m) -> Vector2:
	var lock: Vector2 = m.get("lock", m.aim)
	return Vector2(lock.x, maxf(72.0, lock.y - 165.0))


# Capture the launch point and aim once so the courier can dodge after the warning.
func attack(g, m):
	var first: int = g.hazards.size()
	var at: Vector2 = g.center(m)
	var aim := _dir(m, at)
	var face := Vector2(m.dir, 0)
	match m.k:
		0: # Huh?
			_shot(g, at, aim * 236, "?", 15)
		1, 11: # Nyan and OIIA only damage on contact. The rainbow is part of the clip.
			m.dive = face * (535 if m.k == 1 else 605)
		2: # Pop Cat
			_shot(g, at + face * 43, face * 66, "bite", 23, 0, 0.21).owner = m
		3:
			for j in 7:
				_shot(g, at, Vector2.RIGHT.rotated(j * TAU / 7.0 + m.age) * 184, "orbit", 11)
		4:
			for j in [-1, 0, 1]:
				var leaf := _shot(g, at, aim.rotated(j * 0.26) * 220, "leaf", 11)
				leaf.phase = j * 2.1
		5: # Two small syllables, a rest, then the accent.
			for j in 3:
				_shot(g, at, aim * 280, "note", 18 if j == 2 else 10, 0, 3.2, [0.0, 0.18, 0.62][j])
		6:
			var lid := _shot(g, at, face * 150 + Vector2.DOWN * 60, "lid", 12, 920)
			lid.deck = m.p.y
			lid.bounces = 0
		7:
			var cookie := _shot(g, at, aim * 265, "cookie", 14)
			cookie.split = clampf(at.distance_to(m.aim) / 530.0, 0.22, 1.04)
		8:
			_shot(g, at - Vector2(0, 17), Vector2.UP * 136, "nose", 12).split = 0.47
		9:
			var span := clampf(absf(m.aim.x - at.x) / 410.0, 0.8, 1.55)
			for offset in [-105, 0, 105]:
				var to: Vector2 = m.aim + Vector2(offset, 0)
				_shot(g, at, (to - at) / span - Vector2(0, 310 * span), "milk", 12, 620)
		10:
			for side in [-1, 1]:
				var antenna := at + Vector2(side * 13, -32)
				_shot(g, antenna, aim.rotated(side * m.dir * 0.115) * 315, "wave", 15)
		12:
			for j in [-1, 0, 1]:
				_shot(g, at + Vector2(34 * j, 0), aim.rotated(j * 0.25) * 275, "beat", 12)
		13:
			for j in 3:
				_shot(g, at, aim * (342 - 64 * j), "note", 12, 0, 3.5, j * 0.16)
		14:
			for j in [-1, 1]:
				_shot(g, at + Vector2(10 * j, -9), Vector2(180 * m.dir + 82 * j, -212), "tear", 10, 392)
		15:
			for j in [-1, 0, 1]:
				_shot(g, at, aim.rotated(j * 0.31) * 345, "puff", 15, 0, 0.86)
		16:
			for j in 2:
				_shot(g, at, aim * (320 - j * 108), "pulse", 14, 0, 3.4, j * 0.21)
		17:
			for j in 3:
				_shot(g, at, aim.rotated((j - 1) * 0.12) * 465, "hiss", 12, 0, 0.55, 0.08 * j)
		18:
			m.dive = _dir(m, at, true) * 705
		19:
			_shot(g, at, Vector2(m.dir * 382, -198), "tomato", 12, 390)
			_shot(g, at, Vector2(m.dir * 305, -286), "lettuce", 13, 430)
		20:
			for j in [-1, 1]:
				_shot(g, Vector2(m.aim.x + j * 146, _landing(m)), Vector2(-j * 320, 0), "paw", 18, 0, 0.46)
		21:
			_shot(g, at + face * 32, face * 345, "swipe", 19, 0, 0.23).owner = m
		22:
			var carrot := _shot(g, m.p - Vector2(0, 10), face * 269, "carrot", 10)
			carrot.deck = m.p.y
		23:
			for j in [-1, 1]:
				for k in 2:
					_shot(g, at, aim.rotated(j * 0.33) * 315, "seed", 7, 0, 3.2, k * 0.14)
		24:
			for j in [-1, 1]:
				var side: Vector2 = aim.orthogonal() * j
				_shot(g, at + side * 30, aim * 265 - side * 63, "cross", 12)
		27:
			m.landing = m.p.y
			for j in [-1, 1]:
				_shot(g, m.p - Vector2(0, 12), Vector2(316 * j, 0), "shock", 13, 0, 1.7, 0.54)
		29:
			_shot(g, at, aim * 151, "bubble", 8, 0, 4.0)
		30:
			_shot(g, at, aim * 312, "howl", 8, 0, 1.86)
		31:
			for j in [-1, 0, 1]:
				_shot(g, at + Vector2(15 * j, -12), Vector2(35 * j, -528), "claw", 9, 0, 0.32)
		33:
			for j in [-1, 1]:
				_shot(g, at, Vector2(j * 337, 0), "both", 17, 0, 0.79)
		34:
			_shot(g, at, aim * 940, "beam", 5, 0, 0.12)
		36:
			_shot(g, at, aim * 185, "tongue", 10, 0, 0.48).owner = m
		37:
			var tip := at + Vector2(m.dir * 38, -34)
			_shot(g, tip, _dir(m, tip) * 345, "star", 12, 0, 3.1, 0.24)
		38:
			# A closed elliptical throw. Its return passes below the outgoing arc.
			_shot(g, at, aim * clampf(at.distance_to(m.aim), 230, 490), "bowl", 14, 0, 1.65)
		39:
			var tire := _shot(g, m.p - Vector2(0, 15), face * 115, "tire", 15)
			tire.deck = m.p.y
		40:
			_shot(g, at, _slant(m, at) * 495, "glint", 8, 0, 1.94)
		42:
			for j in 2:
				_shot(g, at + Vector2((j - 0.5) * 70, 0), Vector2(34 * m.dir, 97), "snow", 13, 470, 2.1, j * 0.3)
		43:
			for j in [-1, 1]:
				_shot(g, at, aim * 236, "coconut", 12).phase = j
		44:
			_shot(g, _bang(m), Vector2.DOWN * 275, "bang", 13, 660, 1.5, 0.34)
		45:
			_shot(g, at, aim * 55, "heart", 13)
		46:
			var fur := _shot(g, at, Vector2(m.dir * 230, -142), "hairball", 13, 560)
			fur.deck = m.p.y
			fur.bounces = 0
		47:
			# Begin and finish on the same radial line. Its tangent points along aim.
			_shot(g, at, aim * 357, "tag", 11).owner = m
		48:
			for j in 3:
				_shot(g, at, Vector2(m.dir * (420 - j * 116), -281), "note", 12, 565, 2.0, j * 0.17)

	# Follow-up notes, seeds and the landing shock require a live performer.
	# Already visible stars and falling markers continue after a defeat.
	for i in range(first, g.hazards.size()):
		var emitted: Dictionary = g.hazards[i]
		if emitted.age < 0.0 and emitted.style not in ["star", "bang"]:
			emitted.owner = m


func move(g, m, dt: float):
	var age := float(m.clock) - START
	if m.k == 27:
		var jump := clampf(m.landing - 135, 0, 75)
		m.p.y = m.landing - jump * sin(PI * clampf(age / 0.54, 0.0, 1.0))
	elif m.k in [1, 11, 18] and age < DASH + dt:
		m.p += m.dive * clampf(DASH + dt - age, 0.0, dt)
		if g.flying():
			m.p.y = clampf(m.p.y, 132, 482)
			# The idle bob resumes at the actual end of the dash.
			m.home.y = clampf(m.p.y - 28 * sin(m.age * 3), 160, 455)


func _split(g, b):
	for j in [-1, 1]:
		var piece: Dictionary
		if b.style == "cookie":
			piece = _shot(g, b.p, b.v + Vector2(0, j * 142), "crumb", 9, 0, 2.3)
			piece.side = j
		else:
			piece = _shot(g, b.p, Vector2(j * 206, -46), "foam", 9, 170, 2.2)
		piece.source = b.source
		piece.kind = b.kind
	g.hazards.erase(b)


func _roll(g, b, dt: float):
	if b.style == "tire":
		b.v.x = move_toward(b.v.x, signf(b.v.x) * 510, 305 * dt)
	if b.deck < 492 and not g.flying():
		var supported := false
		for ledge in g.platforms_for_zone(g.level):
			if absf(ledge.position.y - b.deck) < 5 and b.p.x >= ledge.position.x and b.p.x <= ledge.end.x:
				supported = true
				b.deck = ledge.position.y
				break
		if not supported:
			b.deck = 492
			b.g = maxf(b.g, 820.0)
	var floor_y: float = b.deck - b.r
	if b.g <= 0 or (b.p.y >= floor_y and b.v.y > 0):
		b.p.y = floor_y
		if b.style == "lid" and b.bounces == 0:
			b.v.y = -209
			b.v.x *= 1.75
			b.bounces += 1
		elif b.style == "hairball":
			b.v.y = -175.0 * pow(0.67, b.bounces)
			b.bounces += 1
			if b.bounces > 5:
				b.life = 0
		else:
			b.v.y = 0
			b.g = 0


func tick(g, b, dt: float):
	var waiting: bool = b.get("age", 0.0) < 0
	b.age = b.get("age", 0.0) + dt
	# A delayed attack from a defeated enemy can't suddenly start from empty space.
	if b.has("owner") and not g.mobs.has(b.owner):
		if b.style in ["swipe", "bite", "tongue"] or waiting or (b.style == "tag" and b.age < 0.69):
			g.hazards.erase(b)
			return
	if b.age < 0:
		return
	# On the launch frame, only the part of the tick after the delay counts.
	dt = minf(dt, b.age)
	b.life -= dt
	var last: Vector2 = b.p
	b.p += b.v * dt + Vector2.DOWN * (b.g * 0.5 * dt * dt)
	b.v.y += b.g * dt
	match b.style:
		"?":
			b.r = minf(27, b.r + dt * 8)
		"leaf":
			b.p.y += 94 * cos(7 * b.age + b.phase) * dt
		"lid", "carrot", "tire", "hairball":
			_roll(g, b, dt)
		"cookie", "nose":
			if b.age >= b.split:
				_split(g, b)
				return
			if b.style == "nose":
				b.r = 8 + 25 * b.age
		"pulse":
			b.r = 16 + 4 * sin(14 * b.age)
		"bubble":
			b.r = minf(35, 8 + b.age * 12)
			b.p.y += 25 * cos(4.5 * b.age) * dt
		"howl":
			b.r = minf(38, 8 + b.age * 21)
		"tongue":
			var u := clampf(b.age / 0.48, 0, 1)
			b.p = b.origin + b.v * sin(PI * u)
		"heart":
			b.v = b.v.normalized() * minf(520, 55 + 250 * b.age * b.age)
		"coconut":
			b.p.y += 135 * b.phase * cos(b.age * 5) * dt
		"bowl":
			var theta: float = TAU * b.age / 1.65
			var side: Vector2 = b.v.normalized().orthogonal()
			if side.y > 0:
				side *= -1
			b.p = b.origin + b.v * (0.5 - 0.5 * cos(theta)) + side * (62 * sin(theta))
		"tag":
			var radial: Vector2 = b.v.normalized().rotated(-PI * 0.5) * 54
			if b.age < 0.69:
				b.p = b.origin + radial.rotated(TAU * b.age / 0.69)
			else:
				b.p = b.origin + radial + b.v * (b.age - 0.69)
			if b.age <= dt:
				last = b.p
	if b.life <= 0 or b.p.y > 555 or (b.p.y < -45 and b.v.y <= 0 and b.g <= 0 and b.style not in ["bowl", "tag"]):
		g.hazards.erase(b)
		return
	if b.get("spent", false):
		return
	var player: Vector2 = g.pos - Vector2(0, 25)
	# Sweep from the previous position so fast shots cannot skip the courier.
	# The beam and howl use their full visible segments on every active frame.
	var closest: Vector2 = b.p
	if b.style == "beam":
		closest = Geometry2D.get_closest_point_to_segment(player, b.origin, b.origin + b.v)
	elif b.style == "howl":
		var normal: Vector2 = b.v.normalized().orthogonal() * b.r
		closest = Geometry2D.get_closest_point_to_segment(player, b.p - normal, b.p + normal)
	elif not last.is_equal_approx(b.p):
		closest = Geometry2D.get_closest_point_to_segment(player, last, b.p)
	if closest.distance_to(player) < 18.0 + (5 if b.style == "howl" else b.r):
		g.hurt(b.source)
		if b.style in ["beam", "tongue", "swipe", "bite", "bowl"]:
			b.spent = true
		else:
			g.hazards.erase(b)


# Mirror the whole effect in Asia, including the direction of its warning.
func _screen(g, point: Vector2) -> Vector2:
	var p: Vector2 = g.view(point)
	if g.level == 4:
		p.y = 555 - p.y
	return p


func _line(g, a: Vector2, z: Vector2, color: Color, width = 3.0):
	g.draw_line(a, z, INK, width + 3, true)
	g.draw_line(a, z, color, width, true)


func _dot(g, p: Vector2, radius: float, fill: Color):
	g.draw_circle(p, radius + 1.6, INK, true, -1, true)
	g.draw_circle(p, radius, fill, true, -1, true)


func _arc(g, p: Vector2, radius: float, start: float, end: float, color: Color, width = 3.0):
	g.draw_arc(p, radius, start, end, 22, INK, width + 2.8, true)
	g.draw_arc(p, radius, start, end, 22, color, width, true)


func _shape(g, vertices: PackedVector2Array, color: Color, width = 2.0):
	g.draw_colored_polygon(vertices, color)
	vertices.append(vertices[0])
	g.draw_polyline(vertices, INK, width, true)


func _spark(g, p: Vector2, r: float, c: Color):
	var pts := PackedVector2Array()
	for i in 8:
		pts.append(p + Vector2.UP.rotated(i * PI * 0.25) * r * (1.0 if i % 2 == 0 else 0.39))
	_shape(g, pts, c, 1.5)


func _guide(g, a: Vector2, z: Vector2, color: Color):
	var start := _screen(g, a)
	var end := _screen(g, z)
	g.draw_dashed_line(start, end, Color("25132fa3"), 5, 10, true)
	g.draw_dashed_line(start, end, color, 2.3, 10, true)


func warn(g, m):
	if m.clock < 0.85:
		return
	var at: Vector2 = g.center(m)
	var dest: Vector2 = m.get("lock", m.aim)
	var aim := _dir(m, at)
	var face := Vector2(m.dir, 0)
	var phase := clampf((m.clock - 0.85) / 0.61, 0.0, 1.0)
	var p := _screen(g, at)
	var pulse := 1.0 + 0.23 * sin(m.clock * 24)
	if m.clock >= START:
		if m.k in [1, 11, 18] and m.clock < START + DASH:
			var v: Vector2 = m.dive.normalized()
			var side := v.orthogonal()
			for j in [-1, 1]:
				var a: Vector2 = at - v * 23 + side * (j * 16)
				g.draw_line(_screen(g, a), _screen(g, a - v * (38 + pulse * 20)), Color("fff7a8a9"), 2.0, true)
		return
	match m.k:
		1, 11:
			_guide(g, at, at + face * (471 if m.k == 1 else 532), GOLD)
		18:
			_guide(g, at, at + _dir(m, at, true) * 620, GOLD)
			_arc(g, _screen(g, dest), 16 - phase * 5, 0, TAU, CREAM, 1.8)
		34:
			_guide(g, at, at + aim * 940, RED)
			for j in [-1, 1]:
				_spark(g, p + Vector2(j * 9, -9), 7 * pulse, RED)
		10:
			for j in [-1, 1]:
				_spark(g, _screen(g, at + Vector2(j * 13, -32)), 8 * pulse, LIME)
		20:
			var mid := Vector2(m.aim.x, _landing(m))
			for side in [-1, 1]:
				_guide(g, mid + Vector2(side * 146, 0), mid + Vector2(side * 20, 0), PINK)
		27:
			_guide(g, m.p - Vector2(112, 12), m.p + Vector2(112, -12), SKY)
		31:
			_guide(g, at, at - Vector2(0, 180), PINK)
		37:
			_spark(g, _screen(g, at + Vector2(m.dir * 38, -34)), 10 * pulse, GOLD)
		40:
			_guide(g, at, at + _slant(m, at) * 320, GOLD)
		44:
			_guide(g, _bang(m), Vector2(dest.x, 492), RED)
			_dot(g, _screen(g, _bang(m)), 7 * pulse, RED)
		_:
			# Small charge accent on the attack side, clear of the face.
			var toward := face if m.k in [2, 6, 21, 22, 39] else aim
			_spark(g, _screen(g, at + toward * 35), (5 + phase * 5) * pulse, GOLD)


func draw(g, b):
	var age: float = b.get("age", 0.0)
	var p := _screen(g, b.p)
	var inv: bool = g.level == 4
	var angle: float = b.v.angle()
	var r: float = b.r
	if age < 0:
		if b.style == "star":
			_spark(g, p, 12 + 3 * sin(g.t * 30), GOLD)
		elif b.style == "bang":
			var sign_y := 1 if inv else -1
			_dot(g, p, 9, RED)
			_line(g, p + Vector2(0, 17 * sign_y), p + Vector2(0, 45 * sign_y), RED, 10)
		return
	match b.style:
		"?":
			g.icon(1, g.view(b.p), r * 1.75, 0.16 * sin(g.t * 9), inv)
			return
		"beat":
			g.icon(4, g.view(b.p), 34, g.t * 4, inv)
			return
		"wave":
			g.icon(3, g.view(b.p), 47, angle, inv)
			return
		"milk":
			g.icon(2, g.view(b.p), 40, angle, inv)
			return
		"orbit", "puff", "pulse", "hiss":
			g.field.draw_meme_shot(b)
			return
		"beam":
			var a := _screen(g, b.origin)
			var end := _screen(g, b.origin + b.v)
			g.draw_line(a, end, Color("f42870a3"), 17, true)
			g.draw_line(a, end, RED, 10, true)
			g.draw_line(a, end, CREAM, 4, true)
			return
		"tongue":
			_line(g, _screen(g, b.origin), p, PINK, 9)
			_dot(g, p, 9, Color("fa5077"))
			return
		"tag":
			if age < 0.69:
				g.draw_line(_screen(g, b.origin), p, CREAM, 2, true)
		"lid", "cookie", "crumb", "carrot", "tire", "snow", "coconut", "hairball", "bowl":
			angle = age * signf(b.v.x) * (6.0 if b.style == "bowl" else 12.0)
		"note", "heart", "tomato", "leaf", "lettuce":
			angle = sin(g.t * 9) * 0.28
	var size := Vector2(1, -1 if inv else 1)
	g.draw_set_transform(p, -angle if inv else angle, size)
	_draw_local(g, b, age, r)
	g.draw_set_transform(Vector2.ZERO)


func _draw_local(g, b, age: float, r: float):
	var o := Vector2.ZERO
	match b.style:
		"note":
			_line(g, Vector2(-0.44, 0.45) * r, Vector2(-0.44, -0.66) * r, GOLD, 3)
			_line(g, Vector2(-0.44, -0.66) * r, Vector2(0.66, -0.98) * r, GOLD, 3)
			_line(g, Vector2(0.66, -0.98) * r, Vector2(0.66, 0.22) * r, GOLD, 3)
			for offset in [Vector2(-0.65, 0.53), Vector2(0.43, 0.33)]:
				_dot(g, offset * r, r * 0.4, GOLD)
		"tear":
			_shape(g, PackedVector2Array([Vector2(-17, 0), Vector2(1, -10), Vector2(1, 10)]), SKY)
			_dot(g, o, r, SKY)
			g.draw_circle(Vector2(4, -2), 3, CREAM)
		"leaf", "lettuce":
			if b.style == "lettuce":
				for i in 6:
					_dot(g, Vector2.RIGHT.rotated(TAU * i / 6) * 8, 6, LIME)
				g.draw_circle(o, 9, LIME)
			else:
				_shape(g, PackedVector2Array([Vector2(-16, 8), Vector2(-12, -4), Vector2(-4, -9), Vector2(16, -9), Vector2(11, 1), Vector2(3, 9)]), LIME)
			g.draw_line(Vector2(-9, 6), Vector2(10, -6), Color("49843b"), 2, true)
		"tomato":
			_dot(g, o, r, RED)
			_spark(g, Vector2(0, -9), 8, LIME)
			g.draw_circle(Vector2(-6, -2), 2.3, CREAM)
		"seed", "glint":
			var length := 19 if b.style == "glint" else 11
			_shape(g, PackedVector2Array([Vector2(-length, 0), Vector2(3, -6), Vector2(length, 0), Vector2(3, 6)]), GOLD if b.style == "glint" else LIME)
			g.draw_circle(Vector2(3, 0), 3, CREAM if b.style == "glint" else INK)
		"bite":
			var gap := 8.0 + 13.0 * absf(cos(age * PI / 0.21))
			for s in [-1, 1]:
				_arc(g, o, gap + 4, (PI * 0.5) * s - 1, (PI * 0.5) * s + 1, RED, 6)
				for x in [-11, 9]:
					_shape(g, PackedVector2Array([Vector2(x - 6, gap * s), Vector2(x + 6, gap * s), Vector2(x, (gap - 13) * s)]), CREAM)
		"cookie", "crumb":
			if b.style == "cookie":
				_dot(g, o, r, Color("eca65e"))
			else:
				_shape(g, PackedVector2Array([Vector2(-10, 4), Vector2(-7, -6), Vector2(0, -10), Vector2(7, -6), Vector2(10, 4), Vector2(4, 9), Vector2(1, 5), Vector2(-4, 8)]), Color("ecae64"))
			for spot in [Vector2(4, -4), Vector2(-5, 2), Vector2(2, 4)]:
				g.draw_circle(spot, 2.2, Color("613137"))
		"nose", "foam", "bubble":
			g.draw_circle(o, r, Color("9ce6ff59"), true, -1, true)
			_arc(g, o, r, 0, TAU, SKY, 2.7)
			_arc(g, o, r * 0.68, -2.6, -1.55, CREAM, 2.7)
			g.draw_circle(Vector2(0.38, 0.42) * r, r * 0.16, Color("fa9ef2"))
		"paw":
			for offset in [Vector2(4, -13), Vector2(12, -5), Vector2(12, 5), Vector2(4, 13)]:
				_dot(g, offset, 5, CREAM)
				g.draw_circle(offset, 2.7, PINK)
			_dot(g, Vector2(-5, 0), 11, CREAM)
			g.draw_circle(Vector2(-5, 0), 7, PINK)
		"swipe":
			for i in [-1, 0, 1]:
				_arc(g, Vector2(-23, 11 * i), 31, -0.6, 0.6, CREAM, 4)
		"claw":
			_shape(g, PackedVector2Array([Vector2(11, 1), Vector2(0, -4), Vector2(-26, -4), Vector2(-8, 0), Vector2(0, 4)]), PINK)
			g.draw_line(Vector2(6, 0), Vector2(-12, -2), CREAM, 2, true)
		"cross", "both", "shock", "howl":
			var color: Color = {"cross": SKY, "both": PINK, "shock": GOLD, "howl": CREAM}[b.style]
			for j in 2:
				_arc(g, Vector2(-r * 1.23 - j * 7, 0), r * 1.38, -0.84, 0.84, color, 3.4)
		"lid":
			_dot(g, o, r, Color("bbcfe8"))
			_arc(g, o, r - 3, -2.8, -1.0, CREAM, 2)
			_dot(g, o, 4, Color("ac6750"))
		"carrot":
			for j in [-1, 1]:
				_line(g, Vector2(-7, 0), Vector2(-14, 6 * j), LIME)
			_shape(g, PackedVector2Array([Vector2(-9, -6), Vector2(-5, -9), Vector2(17, 0), Vector2(-5, 9), Vector2(-9, 6)]), Color("ff8d30"))
			g.draw_line(Vector2(-3, -5), Vector2(-3, 1), CREAM, 2)
		"star":
			_spark(g, o, 17, GOLD)
			_spark(g, o, 7, CREAM)
		"bowl":
			_shape(g, PackedVector2Array([Vector2(-18, -8), Vector2(18, -8), Vector2(13, 9), Vector2(8, 12), Vector2(-9, 12), Vector2(-14, 9)]), Color("8fadc7"))
			_line(g, Vector2(-17, -8), Vector2(17, -8), CREAM, 4)
			g.draw_line(Vector2(-10, -3), Vector2(-6, 8), Color.WHITE, 4)
		"tire":
			_dot(g, o, r, Color("41425b"))
			_dot(g, o, 9, Color("c1d6e2"))
			for j in 5:
				_line(g, o, Vector2.RIGHT.rotated(j * TAU / 5) * 8, INK, 1.0)
			g.draw_circle(o, 3, GOLD)
		"snow":
			_dot(g, o, r, Color("c5edff"))
			g.draw_circle(Vector2(-2, -2), 9, Color.WHITE)
			_spark(g, Vector2(5, 5), 5, SKY)
		"coconut":
			_dot(g, o, r, Color("b07340"))
			for spot in [Vector2(5, -3), Vector2(0, -5), Vector2(1, 1)]:
				g.draw_circle(spot, 2.3, INK)
			g.draw_arc(o, 9, 1.6, 2.9, 12, GOLD, 2, true)
		"bang":
			_dot(g, o, r, RED)
			g.draw_circle(Vector2(-4, -3), 3, CREAM)
			g.draw_line(Vector2(-34, 0), Vector2(-18, 0), GOLD, 4, true)
		"heart":
			_shape(g, PackedVector2Array([Vector2(-14, -4), Vector2(-13, -10), Vector2(-7, -13), Vector2(0, -8), Vector2(7, -13), Vector2(13, -10), Vector2(14, -4), Vector2(11, 4), Vector2(0, 14), Vector2(-11, 4)]), Color("ff5080"))
			g.draw_circle(Vector2(-8, -7), 2.6, CREAM)
		"hairball":
			for j in 7:
				_dot(g, Vector2.RIGHT.rotated(j * TAU / 7) * 8, 6, Color("db926d"))
			g.draw_circle(o, 10, Color("db926d"))
			for j in 3:
				g.draw_arc(Vector2(-j, 0), 4 + j * 3, -2.4, 1.5, 15, Color("8a3a3a"), 2, true)
		"tag":
			_dot(g, o, r, GOLD)
			_dot(g, Vector2(0, -10), 3.2, CREAM)
			if absf(age - 0.69) < 0.1:
				_spark(g, o, 20, CREAM)
			else:
				_spark(g, o, 7, CREAM)
