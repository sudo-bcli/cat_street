extends RefCounted
## Draws the underground crossing and supplies the scroll offset for both surface panoramas.

const CROSSING = 3.8
const ROCK = preload("res://assets/backdrops/Core.png")
const SKYLINE = 0.0
const VIEW = 540.0
const STRATA = 2880.0
const DISTANCE = VIEW + STRATA
const BLEND = 94.0


# Cache the beam once. Its intensity falls off both across and along the cone.
static func beam_texture():
	var im = Image.create(224, 128, false, Image.FORMAT_RGBA8)
	for x in 224:
		var distance = x / 223.0
		var width = 4.0 + distance * 59.0
		var power = 0.63 * pow(1.0 - distance, 1.45)
		for y in 128:
			var falloff = 1.0 - smoothstep(0.10, 1.0, absf(y - 63.5) / width)
			im.set_pixel(x, y, Color(1.0, 0.90, 0.51, falloff * power))
	return ImageTexture.create_from_image(im)


static func draw_rock(g, top):
	# Feather the painted ends over the moving floor / inverted floor.
	var y0 = top - BLEND
	var y1 = top + STRATA + BLEND
	var clear = Color(1, 1, 1, 0)
	for span in [[y0, top, clear, Color.WHITE], [top, top + STRATA, Color.WHITE, Color.WHITE], [top + STRATA, y1, Color.WHITE, clear]]:
		var a = span[0]
		var b = span[1]
		if b < SKYLINE or a > SKYLINE + VIEW: continue
		var start = (a - y0) / (y1 - y0)
		var end = (b - y0) / (y1 - y0)
		g.draw_polygon(PackedVector2Array([Vector2(0, a), Vector2(960, a), Vector2(960, b), Vector2(0, b)]),
			PackedColorArray([span[2], span[2], span[3], span[3]]),
			PackedVector2Array([Vector2(0, start), Vector2(1, start), Vector2(1, end), Vector2(0, end)]), ROCK)


static func locator(g, depth):
	var p = Vector2(892, 127)
	g.draw_circle(p, 48, Color("14152de8"), true, -1, true)
	for ring in [[40, "69cee4"], [36, "573343"], [27, "ba4731"], [17, "fe872e"], [10, "ffe696"]]:
		g.draw_circle(p, ring[0], Color(ring[1]), true, -1, true)
	g.draw_dashed_line(p - Vector2(0, 40), p + Vector2(0, 40), Color.WHITE, 1.6, 4)
	var dot = p + Vector2(0, 80 * depth - 40)
	g.draw_circle(dot, 7, g.INK, true, -1, true)
	g.draw_circle(dot, 4.5, Color.WHITE, true, -1, true)


static func scroll_at(u):
	var depth = u - (0.8 * sin(2 * TAU * u) / 2 + 0.2 * sin(TAU * u)) / TAU
	return depth * (DISTANCE + 2 * BLEND) - 100.0 * pow(sin(PI * depth), 2)


static func surface_shift(scroll: float) -> float:
	# Keep the entire translucent rock edge over scenery, in both directions.
	return maxf(0.0, scroll - BLEND - 1.0)


static func travel(g, progress):
	# Progress runs from departure to arrival. The rock texture always runs from
	# Cavern (u = 0) to Asia (u = 1), so the return trip samples it in reverse.
	var down = g.previous_zone == 3
	var u = progress if down else 1.0 - progress
	# Zero speed at the endpoints, two fast stretches, a short slowdown at the core.
	var depth = u - (0.8 * sin(2 * TAU * u) / 2 + 0.2 * sin(TAU * u)) / TAU
	var scroll = scroll_at(u)
	var top = SKYLINE + VIEW + BLEND - scroll - 1
	if scroll < VIEW + BLEND:
		g.panorama(3, -surface_shift(scroll))
	var remaining = DISTANCE + 2 * BLEND - scroll
	if remaining < VIEW + BLEND:
		g.panorama(4, surface_shift(remaining))
	draw_rock(g, top)
	var heat = smoothstep(0.09, 0.42, depth) * (1 - smoothstep(0.56, 0.91, depth))
	for j in 64:
		var y = fposmod(j * 137.0 - scroll * (1.15 + 0.13 * (j % 4)), 555.0)
		var x = fposmod(173.0 * j + 34 * sin(j + depth * 11), 960)
		var tail = Vector2(3 * sin(j), -g.last_dir * float(4 + j % 19))
		g.draw_line(Vector2(x, y), Vector2(x, y) + tail, Color(1, 0.89, 0.48, heat * 0.65), 1.6, true)

	var dest = g.field.hero_center()
	var middle = Vector2(480, 277)
	var pos = g.departure.lerp(middle, smoothstep(0, 0.48, progress))
	pos = pos.lerp(dest, smoothstep(0.52, 1, progress))
	var scale = 1.0 - 0.08 * heat
	var angle = -g.last_dir * PI * 0.5 * sin(PI * progress)
	var far_side = u >= 0.5
	var frame = 71 if far_side else 67
	var h = lerpf(g.field.hero_height(g.previous_zone), g.field.hero_height(g.level), progress)
	var size = Vector2(g.field.CUT[frame].size.aspect(), 1) * h * scale
	var flare = 1.0 - smoothstep(0.0, 0.095, absf(progress - 0.5))
	for j in 5:
		g.draw_circle(pos, (55 - j * 5) * scale * h / 60.0, Color(0.16, 0.05, 0.13, 0.072 * heat))
	var roll = -1.0 if far_side else 1.0
	roll *= lerpf(1.0, 0.36, 1.0 - smoothstep(0.0, 0.035, absf(u - 0.5)))
	g.draw_set_transform(pos, angle, Vector2(1, roll))
	g.draw_texture_rect(g.field.frames[frame], Rect2(-size / 2, size), false)
	g.draw_set_transform(Vector2.ZERO)
	if flare > 0:
		g.draw_arc(pos, 28 + smoothstep(0.405, 0.595, progress) * 105, 0, TAU, 72, Color(1, 0.95, 0.68, flare), 4, true)
		g.draw_arc(pos, 46 + flare * 9, 0, TAU, 60, Color(1, 0.96, 0.66, flare * 0.6), 3, true)
	if progress > 0.08 and progress < 0.93: locator(g, depth)
