extends RefCounted
## Generates platforms by world index and runs the local hazards for each zone.

# The playable ledge in each 2x SVG is x=12..212, y=8 in its logical 224x102 box.
const ART := {
	0: [preload("res://assets/terrain/Awning.svg"), preload("res://assets/terrain/DinerVan.svg"),
		preload("res://assets/terrain/Burger.svg"), preload("res://assets/terrain/FireEscape.svg"),
		preload("res://assets/terrain/Scaffold.svg")],
	3: [preload("res://assets/terrain/Crystal.svg"), preload("res://assets/terrain/Cart.svg"),
		preload("res://assets/terrain/Boardwalk.svg"), preload("res://assets/terrain/Fossil.svg"),
		preload("res://assets/terrain/Glowcap.svg")],
	4: [preload("res://assets/terrain/Eaves.svg"), preload("res://assets/terrain/Palace.svg"),
		preload("res://assets/terrain/MoonBridge.svg"), preload("res://assets/terrain/Cherry.svg"),
		preload("res://assets/terrain/Pavilion.svg")]
}
const FLOAT_STONE := preload("res://assets/terrain/FloatStone.svg")
const METEOR := preload("res://assets/terrain/Meteor.svg")
# Alternate low and high throughout. Odd gate spacings therefore still alternate routes.
const MAPS := [
	[384, 272, 358, 226, 397, 298],
	[397, 298, 384, 272, 358, 226], # Staircase
	[358, 272, 397, 298, 384, 226], # Valley
	[384, 226, 397, 272, 358, 298]  # Two decks
]
const CRACK_TIME := 0.85
const REFORM_TIME := 4.0
const SPRING_TIME := 0.115
const WARNING := 1.0
const FLIGHT := Vector2(-246, 242)
var _seed := randi()
var _clock := 0.0
var _prev_clock := 0.0
var _faults := {}
var _spring := {}
var _next := -1.0
var _broken := 0
var rocks := []
var _sparks := []


func reset() -> void:
	_clock = 0.0
	_prev_clock = 0.0
	_faults.clear()
	_spring.clear()
	rocks.clear()
	_sparks.clear()
	_broken = 0
	_next = -1.0


# Hash a whole block at once so revisiting it from either side gives the same layout.
# Different salts let the layout, surface and special ledge vary independently.
func _roll(index: int, zone: int, salt: int) -> int:
	return hash(Vector3i(floori(index / 6.0), zone, _seed + salt))


func _special(g, index: int, zone: int) -> bool:
	# Pick one out of every six, always reserving solid ground for active gates.
	var slot := _roll(index, zone, 17) % 6
	if zone == 0 and index >= 0 and index < 6:
		slot = 3 + slot % 3
	return posmod(index, 6) == slot and (zone != g.level or not g.gates.protected_index(index))


func _kind(g, index: int, zone: int) -> int:
	if _special(g, index, zone) or (zone == 0 and index == 0):
		return 0
	if zone == 0 and index >= 1 and index <= 2:
		# Show distinct silhouettes in the opening stretch of the street.
		return 1 + posmod((index - 1) * 3 + _roll(index, zone, 21), 4)
	# Generate a stable permutation of the five skins on each six-ledge block.
	var stride := 1 + _roll(index, zone, 21) % 4
	return posmod(index * stride + _roll(index, zone, 42), 5)


func _base(index: int, zone: int) -> Rect2:
	var layout := 0 if zone == 0 and index >= 0 and index < 6 else 1 + _roll(index, zone, 0) % 3
	var slot := posmod(index + zone, 6)
	return Rect2(315 + 345 * index, MAPS[layout][slot], 202 if slot % 2 == 0 else 172, 20)


func platform(g, index: int, zone: int) -> Rect2:
	var rect := _base(index, zone)
	if _special(g, index, zone):
		if zone == 4:
			rect.position.y += 22.0 * sin(_clock * 1.4 + posmod(index, 17))
		elif zone == 3 and _faults.get(index, 0.0) >= CRACK_TIME:
			rect.size.x = 0
	return rect


func _on_top(g, rect: Rect2) -> bool:
	return rect.size.x > 0 and is_zero_approx(g.speed.y) and is_equal_approx(g.pos.y, rect.position.y) \
			and g.pos.x >= rect.position.x and g.pos.x <= rect.end.x


func update(g, dt: float) -> void:
	var under := roundi((g.pos.x - 415.0) / 345.0)
	# Test contact at the old height before advancing the stone's motion.
	var carry: bool = g.level == 4 and _on_top(g, platform(g, under, 4))
	_prev_clock = _clock
	_clock += dt
	if g.level == 2:
		_update_meteors(g, dt)
		return
	if g.level == 0:
		for index in _spring.keys():
			_spring[index] += dt
			if _spring[index] >= SPRING_TIME:
				var rect := platform(g, index, 0)
				if _on_top(g, rect) and _special(g, index, 0) and not _drop():
					g.speed.y = -795
					g.floor_time = 0
					g.air_jump = true
					g.audio.fx(375, 880)
				_spring.erase(index)
		return
	if g.level != 3 and g.level != 4:
		return
	for index in _faults.keys():
		_faults[index] += dt
		if _faults[index] > REFORM_TIME or not _special(g, index, 3):
			_faults.erase(index)
	if carry:
		g.pos.y = platform(g, under, 4).position.y
	for m in g.mobs:
		if m.has("ledge"):
			var rect := platform(g, m.ledge, g.level)
			if rect.size.x > 0:
				m.p.y += rect.position.y - m.home.y
				m.home.y = rect.position.y
			else:
				m.erase("ledge")
				m.falling = 0.0
		if m.has("falling"):
			m.falling += dt * 1430
			m.p.y = minf(m.p.y + m.falling * dt, 492)
			m.home.y = m.p.y
			if m.p.y >= 492:
				m.erase("falling")


func _drop() -> bool:
	return Input.is_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)


func land(g, old: Vector2) -> void:
	if g.speed.y < 0:
		return
	if not _drop():
		var index := roundi((g.pos.x - 415.0) / 345.0)
		var rect := platform(g, index, g.level)
		var previous_y := rect.position.y
		if g.level == 4 and _special(g, index, 4):
			# A rising stone may cross the player even if their descent is slow.
			var prev := _base(index, 4).position.y + 22 * sin(_prev_clock * 1.4 + posmod(index, 17))
			previous_y = maxf(previous_y, prev)
		if rect.size.x > 0 and g.pos.x >= rect.position.x and g.pos.x <= rect.end.x \
				and old.y <= previous_y and g.pos.y >= rect.position.y:
			g.pos.y = rect.position.y
			if _special(g, index, g.level):
				if g.level == 0 and not _spring.has(index):
					_spring[index] = 0.0
				elif g.level == 3 and not _faults.has(index):
					_faults[index] = 0.0
		elif g.pos.y < 492:
			return
	elif g.pos.y < 492:
		return
	g.pos.y = minf(g.pos.y, 492)
	g.speed.y = 0
	g.floor_time = 0.12
	g.air_jump = true


func draw_platforms(g, zone: int, y: float) -> void:
	var chunk := floori(g.camera_x / 345.0)
	for index in range(chunk - 2, chunk + 3):
		var rect := platform(g, index, zone)
		var x: float = rect.position.x - g.camera_x
		if x > 980 or x < -230:
			continue
		var top := rect.position.y + (y if zone != 4 else -y)
		var special := _special(g, index, zone)
		var skin: Texture2D = ART[zone][_kind(g, index, zone)]
		if rect.size.x <= 0:
			_draw_shards(g, Vector2(x, top), _faults[index] - CRACK_TIME)
			continue
		var width := rect.size.x
		var scale_y := 1.0
		var cx := x + width * 0.5
		if zone == 4 and special:
			skin = FLOAT_STONE
			for n in 5:
				var u := fposmod(_clock * 0.75 + n * 0.23, 1.0)
				g.draw_circle(Vector2(cx - 64 + n * 32, 555 - top - 22 - u * 32), 2.2 - u, Color(0.46, 1, 0.9, 1.0 - u))
		if zone == 0 and special:
			scale_y -= 0.25 * sin(PI * _spring.get(index, 0.0) / SPRING_TIME)
		g.sprite(skin, Vector2(cx, top + 43 * scale_y), Vector2(width * 1.12, 102 * scale_y), 0, false, zone == 4)
		if not special:
			continue
		if zone == 0:
			for offset in [-0.3, 0.3]:
				var c := Vector2(cx + width * offset, top + 13 + 1.8 * sin(_clock * 7))
				for n in 2:
					var tip := c - Vector2(0, 7 * n)
					var arrow := PackedVector2Array([tip + Vector2(-7, 5), tip, tip + Vector2(7, 5)])
					g.draw_polyline(arrow, Color("472341"), 7, true)
					g.draw_polyline(arrow, Color("ffea69"), 3, true)
		elif zone == 3:
			var age: float = _faults.get(index, 0.0)
			for n in [0, 1, 2]:
				var point := Vector2(x + width * (0.25 * (n + 1)), top)
				var crack := PackedVector2Array([point, point + Vector2(6, 7), point + Vector2(-2, 12), point + Vector2(5, 19 + age * 11)])
				g.draw_polyline(crack, Color("241c40"), 5, true)
				g.draw_polyline(crack, Color("ffd38b") if age <= 0 else Color("ff6235").lerp(Color.WHITE, 0.5 + 0.45 * sin(age * 38)), 2, true)


func _draw_shards(g, top: Vector2, age: float) -> void:
	if age > 0.55:
		return
	for i in 12:
		var p := top + Vector2(i * 15 + sin(i * 4.5) * age * 48, age * (115 + 100 * sin(i)) + 540 * age * age)
		var radius := (12 - age * 17) * (0.8 + 0.2 * sin(i))
		g.draw_colored_polygon(PackedVector2Array([p + Vector2(-radius, 0), p + Vector2(0, -radius), p + Vector2(radius, radius)]),
				Color(0.35, 0.83, 1, 1 - age * 1.8) if i % 2 else Color(0.23, 0.33, 0.52, 1 - age * 1.8))


# Meteor trajectories stay in the screen space of the warning, independent of
# changes to the camera easing and player direction after the telegraph.
func _wave(g, count: int) -> void:
	_broken = 0
	var target: Vector2 = g.view(g.pos) - Vector2(0, 26)
	var entry := clampf(target.x - (target.y + 20) * FLIGHT.x / FLIGHT.y, 260, 915)
	if count == 3:
		entry = clampf(entry, 395, 761)
	for i in count:
		var offset := 0.0 if count == 1 else float([-156, 156, 0][i])
		rocks.append({"p": Vector2(entry + offset, -20), "age": -i * 0.86, "hp": 3, "flash": 0.0})
	_next = randf_range(7.0, 12.0)


func _update_meteors(g, dt: float) -> void:
	if _next < 0:
		_next = 0.25 if g.mission.ready(2) else randf_range(7.0, 12.0)
	_next -= dt
	if _next <= 0:
		_wave(g, 3 if _clock > 4.0 and randf() < 0.27 else 1)
	for spark in _sparks.duplicate():
		spark.age += dt
		if spark.age > 0.42:
			_sparks.erase(spark)
	for rock in rocks.duplicate():
		rock.age += dt
		if rock.age < WARNING:
			continue
		rock.p += FLIGHT * minf(dt, rock.age - WARNING)
		rock.flash = maxf(0, rock.flash - dt)
		if rock.p.y > 612 or rock.p.x < -95:
			rocks.erase(rock)
			continue
		for shot in g.shots.duplicate():
			if rock.p.distance_squared_to(g.view(shot[0])) <= 34.0 * 34.0:
				g.shots.erase(shot)
				rock.hp -= 1
				rock.flash = 0.10
				if rock.hp <= 0:
					_broken += 1
					g.meteor_reward()
					if _broken == 3:
						g.add_stamp("shower")
					g.audio.fx(320, 1200)
					break
		if rock.hp <= 0 or rock.p.distance_squared_to(g.view(g.pos) - Vector2(0, 26)) <= 41.0 * 41.0:
			_sparks.append({"p": rock.p, "age": 0.0})
			rocks.erase(rock)
			if rock.hp > 0:
				g.hurt(-2)
				if g.mode != g.Mode.PLAYING:
					return


func aim(g, start: Vector2, face: int) -> Vector2:
	# Intercept the diagonal target with a straight envelope. Never home after firing.
	var best := Vector2.ZERO
	var nearest := 750.0
	for rock in rocks:
		if rock.age < WARNING:
			continue
		var delta: Vector2 = rock.p - g.view(start)
		if delta.x * face <= 0 or absf(delta.y) > 255 or delta.length() >= nearest:
			continue
		var relative := FLIGHT + Vector2(g.speed.x, 0)
		var time := delta.length() / 890.0
		for i in 4:
			time = (delta + relative * time).length() / 890.0
		var hit := delta + relative * time
		if hit.x * face > 0 and time < 1.2:
			nearest = delta.length()
			best = hit.normalized()
	return best


func draw_meteors(g) -> void:
	for rock in rocks:
		if rock.age < 0:
			continue
		var p: Vector2 = rock.p
		var dir := FLIGHT.normalized()
		var normal := dir.orthogonal()
		if rock.age < WARNING:
			var pulse := 0.5 + 0.5 * sin(rock.age * 23)
			for j in range(8, 36):
				var q := p + dir * (j * 19)
				g.draw_line(q, q + dir * 10, Color(1.0, 0.41, 0.19, 0.4 + pulse * 0.34), 2.5, true)
			var alert := p + dir * 173
			g.draw_circle(alert, 24.0 + 4 * pulse, Color("ff511f5f"))
			g.draw_circle(alert, 18, Color("412039"))
			g.draw_circle(alert, 15, Color("f34c20"))
			g.draw_line(alert - Vector2(0, 9), alert + Vector2(0, 2), Color("ffefae"), 5, true)
			g.draw_circle(alert + Vector2(0, 8), 2.5, Color("ffefae"))
			g.draw_arc(alert, 20, -PI * 0.5, TAU * (1.0 - rock.age) - PI * 0.5, 42, Color("ffdb64"), 3, true)
			continue
		for i in range(4, 0, -1):
			g.draw_circle(p, 26 + i * 5, Color(1, 0.26, 0.09, 0.10))
		for i in range(3, 0, -1):
			var tail := 39 + i * 26 + 8 * sin(rock.age * 28.0 + i)
			var side := normal * (15 + i * 3)
			g.draw_colored_polygon(PackedVector2Array([p + side, p - dir * tail, p - side]),
				[Color.TRANSPARENT, Color("ffed80"), Color("ff9335"), Color("ea3d28")][i])
		for i in 13:
			var u := fposmod(rock.age * 1.85 + i * 0.174, 1)
			var c := p - dir * (25 + u * 92) + normal * (sin(i * 1.6) * (16 + u * 25))
			g.draw_line(c, c - dir * 8, Color(1, 0.69, 0.17, 1 - u), 3, true)
		g.sprite(METEOR, p, Vector2(145, 66), rock.age * 2.35)
		if rock.flash > 0:
			g.draw_circle(p, 25, Color(1, 1, 0.78, rock.flash * 7))
		for i in 3:
			g.draw_circle(p + Vector2(i * 9 - 9, 34), 4, Color("49213a"))
			if i < rock.hp:
				g.draw_circle(p + Vector2(i * 9 - 9, 34), 2.6, Color("ffcc61"))
	for spark in _sparks:
		for n in 14:
			var dir := Vector2.RIGHT.rotated(n * TAU / 14)
			var c: Vector2 = spark.p + dir * (19 + spark.age * (110 + n % 4 * 35))
			g.draw_line(c, c + dir * 9, Color(1, 0.59 + 0.11 * (n % 3), 0.18, 1 - spark.age / 0.42), 4, true)
