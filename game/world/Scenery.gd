extends RefCounted
## Positions the live parallax layers and draws the journey between two worlds.
## All offsets derive from the same countdown as the music and courier pose.

const ABOVE = preload("res://assets/backdrops/Above.png")
const BELOW = preload("res://assets/backdrops/Below.png")
const ROCK_TRAVEL := 940.0
var cloud_edge := ShaderMaterial.new()
const Depth = preload("res://game/world/Depth.gd")
var scenes := []
var backgrounds = []

var g


func _init(game):
	g = game


func setup():
	backgrounds.append(preload("res://assets/backdrops/StreetTown.png"))
	# Sky and Orbit are postcard thumbnails. Scale the source rows to the imported atlas.
	var scale_y := ABOVE.get_height() / 1672.0
	for rows in [Vector2i(557, 1112), Vector2i(1116, 1670)]:
		var top := ceili(rows.x * scale_y)
		var height := floori(rows.y * scale_y) - top
		backgrounds.append(g.region(ABOVE, Rect2(0, top, ABOVE.get_width(), height)))
	# Below also supplies the full-size rock bed for the underground crossing.
	backgrounds.append(g.region(BELOW, Rect2(0, 558, 941, 482)))
	backgrounds.append(g.region(BELOW, Rect2(0, 1115, 941, 461)))
	backgrounds.append(g.region(BELOW, Rect2(0, 1, 941, 553)))
	cloud_edge.shader = preload("res://game/world/cloud_edge.gdshader")
	for zone in g.ORDER.size():
		var scenery = preload("res://game/world/CatParallax.gd").new()
		scenery.z_index = -6 + zone
		scenery.visible = false
		g.add_child(scenery)
		scenes.append(scenery)


func update():
	# Keep only the current panorama and its neighbor during crossings.
	var u = smoothstep(0.0, 1.0, 1.0 - g.slide / g.duration)
	var altitude = u if g.last_dir == 1 else 1.0 - u
	if g.slide > 0 and 1 in [g.previous_zone, g.level]:
		cloud_edge.set_shader_parameter("edge", lerpf(-182, 722, altitude))
	for i in g.ORDER.size():
		var scenery = scenes[i]
		var show = i == g.level or (g.slide > 0 and i == g.previous_zone)
		if not show:
			if scenery.visible:
				scenery.visible = false
				scenery.release()
			continue
		scenery.visible = true
		scenery.set_view(i, g.camera_x)
		scenery.material = null
		scenery.scale.y = 1.0
		scenery.position.y = 0.0
		if g.slide <= 0: continue
		if 4 in [g.previous_zone, g.level]:
			# Match the exact offset of the floor under the feathered ends of the core.
			var v = 1.0 - g.slide / g.duration if g.level == 4 else g.slide / g.duration
			var distance = Depth.scroll_at(v)
			var shift = -distance if i == 3 else Depth.DISTANCE + 2 * Depth.BLEND - distance
			scenery.position.y = signf(shift) * Depth.surface_shift(absf(shift))
		elif 3 in [g.previous_zone, g.level]:
			scenery.position.y = roundf(ROCK_TRAVEL * g.last_dir * (u - (1 if i == g.level else 0)))
		else:
			# Sweep through both live panoramas, retaining each plane's horizontal offset.
			var upper = i == maxi(g.previous_zone, g.level)
			var drift = 185.0 * (1.0 - altitude if upper else altitude)
			scenery.scale.y = 1.0 + drift / 540.0
			if upper:
				scenery.material = cloud_edge
				scenery.position.y = -drift


func draw_strata(top: float):
	# The top panel of Below.png is the rock bed between town and cavern.
	var r: Rect2 = backgrounds[5].region
	var clear = Color(1, 1, 1, 0)
	var bottom = top + ROCK_TRAVEL - 540
	for span in [[top - 66, top, clear, Color.WHITE], [top, bottom, Color.WHITE, Color.WHITE], [bottom, bottom + 66, Color.WHITE, clear]]:
		var a: float = span[0]
		var b: float = span[1]
		if b <= 0 or a >= 540: continue
		var va = (r.position.y + 1 + (a - top + 66) / (bottom - top + 132) * (r.size.y - 2)) / BELOW.get_height()
		var vb = (r.position.y + 1 + (b - top + 66) / (bottom - top + 132) * (r.size.y - 2)) / BELOW.get_height()
		var x = (r.size.x - 1) / BELOW.get_width()
		g.draw_polygon(PackedVector2Array([Vector2(0, a), Vector2(960, a), Vector2(960, b), Vector2(0, b)]),
			PackedColorArray([span[2], span[2], span[3], span[3]]),
			PackedVector2Array([Vector2(0, va), Vector2(x, va), Vector2(x, vb), Vector2(0, vb)]), BELOW)


func draw_journey():
	if 4 in [g.previous_zone, g.level]:
		Depth.travel(g, 1.0 - g.slide / g.duration)
		return
	var u = smoothstep(0.0, 1.0, 1.0 - g.slide / g.duration)
	if 3 in [g.previous_zone, g.level]:
		var dy = roundf(g.last_dir * ROCK_TRAVEL * u)
		g.panorama(g.previous_zone, dy)
		g.panorama(g.level, dy - g.last_dir * ROCK_TRAVEL)
		draw_strata(dy + 540 if g.previous_zone == 0 else dy - (ROCK_TRAVEL - 540))
	else:
		var altitude = u if g.last_dir == 1 else 1.0 - u
		var space = 2 in [g.previous_zone, g.level]
		if not space: g.panorama(0, altitude * 900)
		# Pass a bank of clouds in front of the softly blended atmosphere.
		for j in 5:
			var cloud = Vector2(48 + j * 221, 270 + sin(j * 4.2) * 121 + (altitude - 0.5) * 1230)
			var w = (172 + 42 * (j % 3)) * (0.83 if space else 1.0)
			g.sprite(g.icons[5], cloud, Vector2(w, w * 0.59), 0, false, false, Color(1, 1, 1, 0.70))

	var p = g.departure.lerp(g.field.hero_center(), u)
	p.y = lerpf(p.y, 262 - g.last_dir * 60, sin(PI * u))
	var tilt = lerpf(PI if g.previous_zone == 4 else 0.0, PI if g.level == 4 else 0.0, u)
	var skin = g.previous_zone if u < 0.5 else g.level
	var idx = 3 if skin == 0 else 59 + 4 * (skin - 1)
	var h = lerpf(g.field.hero_height(g.previous_zone), g.field.hero_height(g.level), u)
	g.sprite(g.field.frames[idx], p, Vector2(g.field.CUT[idx].size.aspect(), 1) * h, -g.last_dir * sin(PI * u) * 0.98 + tilt)
	if absf(u - 0.5) < 0.07: g.icon(4, p, h * 1.52 * (1 - absf(u - 0.5) / 0.07))
	if u > 0.68: g.text_at(g.zone_name(g.level), Rect2(328, 83, 304, 46), 26, g.PAPER, HORIZONTAL_ALIGNMENT_CENTER, 4)
