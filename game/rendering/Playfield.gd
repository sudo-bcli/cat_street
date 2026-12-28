extends RefCounted
## Draws the courier, active encounters and transient effects on the game canvas.
## Coordinates stay upright until the final draw, even in the inverted world.

const MAP = preload("res://assets/sprites/Cast.png")
const UNIFORMS = preload("res://assets/sprites/Uniforms.png")
# Keep the courier frame IDs used in play, postcards and crossings.
const CUT = {
	0: Rect2(10, 40, 300, 252), 1: Rect2(330, 40, 290, 252),
	2: Rect2(640, 40, 282, 252), 3: Rect2(940, 40, 310, 252),
	56: Rect2(1, 55, 315, 249), 57: Rect2(325, 55, 295, 249),
	58: Rect2(626, 55, 302, 249), 59: Rect2(929, 55, 324, 249),
	60: Rect2(1, 337, 315, 278), 61: Rect2(325, 337, 295, 278),
	62: Rect2(626, 337, 302, 278), 63: Rect2(929, 337, 324, 278),
	64: Rect2(1, 639, 315, 268), 65: Rect2(325, 639, 295, 268),
	66: Rect2(626, 639, 302, 268), 67: Rect2(929, 639, 324, 268),
	68: Rect2(1, 933, 315, 299), 69: Rect2(325, 933, 295, 299),
	70: Rect2(626, 933, 302, 299), 71: Rect2(929, 933, 324, 299),
}
# Presentation only. Feet, hurtbox, projectile origins and gate contacts stay in world space.
const COSTUME_HEIGHT = [56.0, 62.0, 62.0, 58.0, 65.0]
const HERO_SCALE = 4.0 / 3.0
const Depth = preload("res://game/world/Depth.gd")

var g
var frames := {}
var beam


func _init(game):
	g = game


func setup():
	for i in CUT:
		frames[i] = g.region(MAP if i < 4 else UNIFORMS, CUT[i])
	beam = Depth.beam_texture()


func draw_courier(i, p, h, flip = false, invert = false, tint = Color.WHITE):
	g.sprite(frames[i], p - Vector2(0, h / 2), Vector2(h * CUT[i].size.aspect(), h), 0, flip, invert, tint)


func hero_height(zone: int) -> float:
	return roundf(COSTUME_HEIGHT[zone] * HERO_SCALE)


func hero_center() -> Vector2:
	var p = g.view(g.pos) - Vector2(0, hero_height(g.level) * 0.5)
	if g.level == 4: p.y = 555 - p.y
	return p


func hero_frame(zone):
	if zone == 0: return 3 if g.speed.y != 0 else int(g.t * 12) % 3
	var base = 56 + (zone - 1) * 4
	if zone == 1: return base + int(g.t * 10) % 4
	if zone == 2: return base + [3, 1, 2, 1][int(g.t * 5) % 4]
	return base + (3 if g.speed.y != 0 else int(g.t * 12) % 3)


func draw_hero():
	var h = hero_height(g.level)
	var factor = h / COSTUME_HEIGHT[g.level]
	if g.level == 3:
		var lamp = g.view(g.pos) + Vector2(g.face * 17, -44) * factor
		var angle = 0.105 if g.face > 0 else PI - 0.105
		g.sprite(beam, lamp + Vector2.RIGHT.rotated(angle) * 112, Vector2(224, 128), angle)
		g.draw_circle(lamp, 3, g.GOLD)
	var foot = g.view(g.pos)
	if g.fever > 0:
		# Afterimages use the current costume, leaving enemy silhouettes clear.
		var direction = Vector2(g.face, clampf(g.speed.y / 580.0, -0.6, 0.6))
		for j in [3, 2, 1]:
			draw_courier(hero_frame(g.level), foot - direction * (11 * j * factor), h, g.face < 0, g.level == 4, Color(1, 0.72, 0.18, 0.12 * (4 - j)))
		var p = foot - Vector2(0, h * 0.56)
		if g.level == 4: p.y = 555 - p.y
		g.draw_circle(p, (34 + sin(g.t * 15) * 2) * factor, Color(1, 0.73, 0.07, 0.18))
		for j in 4:
			var a = g.t * 3.5 + j * PI / 2
			var star = p + Vector2.from_angle(a) * 38 * factor
			g.draw_line(star - Vector2(4, 0), star + Vector2(4, 0), g.GOLD, 2, true)
			g.draw_line(star - Vector2(0, 5), star + Vector2(0, 5), g.PAPER, 2, true)
	# A shield pulse should never hide the player completely in a crowd.
	var pulse = g.shield > 0 and int(g.t * 14) % 2 != 0 and not (g.mission.handoff >= 1.0 and g.mission.time < 1.25)
	draw_courier(hero_frame(g.level), foot, h, g.face < 0, g.level == 4, Color(1.25, 1.25, 1.25, 0.62) if pulse else Color.WHITE)


func draw_meme_shot(b):
	var p = g.view(b.p)
	if g.level == 4: p.y = 555 - p.y
	match b.style:
		"note":
			g.draw_set_transform(p, 0.24 * sin(g.t * 9))
			for w in [7, 3]:
				var c = g.INK if w == 7 else g.GOLD
				g.draw_polyline(PackedVector2Array([Vector2(-6, 7), Vector2(-6, -9), Vector2(8, -12), Vector2(8, 4)]), c, w, true)
				for a in [Vector2(-9, 8), Vector2(5, 5)]:
					g.draw_circle(a, 7 if w == 7 else 4, c)
			g.draw_set_transform(Vector2.ZERO)
		"tear":
			g.draw_circle(p, 12, g.INK)
			g.draw_circle(p, 10, Color("37bfff"))
			g.draw_circle(p + Vector2(-3, -3), 4, Color.WHITE)
		"orbit":
			g.draw_circle(p, 11, g.INK)
			g.draw_circle(p, 9, Color("ef9eff"))
			g.draw_set_transform(p, g.t * 4, Vector2(1, 0.36))
			g.draw_arc(Vector2.ZERO, 17, 0, TAU, 24, g.PAPER, 3, true)
			g.draw_set_transform(Vector2.ZERO)
		"pulse":
			for i in [0, 1]:
				var r = b.r - 6 * i
				g.draw_arc(p, r, 0, TAU, 32, g.INK, 6, true)
				g.draw_arc(p, r, 0, TAU, 32, Color("ff75af"), 3, true)
		"puff": g.icon(5, p, 42, g.t * 2)
		"hiss": g.icon(4, p, 38, g.t * 8)
		"salad":
			g.draw_set_transform(p, g.t * 8)
			for j in 5:
				var leaf = Vector2.RIGHT.rotated(j * TAU / 5) * 8
				g.draw_circle(leaf, 10, g.INK)
				g.draw_circle(leaf, 8, Color("99cb36"))
			g.draw_circle(Vector2.ZERO, 7, g.RED)
			g.draw_circle(Vector2(-2, -2), 2, g.PAPER)
			g.draw_set_transform(Vector2.ZERO)


func draw_enemy(m):
	var age = m.get("pose_age", INF)
	var acting = age < g.clips.length(m.k, "strike")
	if m.clock >= 0.85: g.attacks.warn(g, m)
	g.clips.draw(g, m.k, "strike" if acting else "idle", age if acting else m.age,
		g.view(m.p), g.visual_height(m.k), g.flip_for(m), g.level == 4, Color(2, 1, 1) if m.flash > 0 else Color.WHITE)


func draw_combat():
	for m in g.mobs: draw_enemy(m)
	for b in g.hazards: g.attacks.draw(g, b)
	if g.level == 2: g.terrain.draw_meteors(g)
	for b in g.shots:
		if g.run_combo >= 3:
			var p = g.view(b[0])
			var end = p - b[1] * 0.067
			if g.level == 4:
				p.y = 555 - p.y
				end.y = 555 - end.y
			g.draw_line(p, end, Color("ffbb38a0"), 6, true)
			g.draw_line(p, end, Color("ffefb1"), 2, true)
		g.icon(0, g.view(b[0]), 44, b[1].angle(), g.level == 4)
	for d in g.retirements:
		g.clips.draw(g, d.id, "dead", d.age, g.view(d.p), d.h, d.flip, g.level == 4)
	for p in g.pops:
		var at = g.view(p[0]) - Vector2(0, 52 + 80 * (0.55 - p[1]))
		if g.level == 4: at.y = 555 - at.y
		g.text_at(p[3], Rect2(at - Vector2(54, 15), Vector2(108, 30)), 21, g.GOLD, HORIZONTAL_ALIGNMENT_CENTER, 4)
