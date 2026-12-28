extends SceneTree

# Exercise the real route and terrain logic without a window or player save.
const DT := 1.0 / 60.0
const Terrain := preload("res://game/world/Terrain.gd")


class Mock:
	# The stub handles the few gate and sound calls made by Terrain.
	const Mode = preload("res://game/Delivery.gd").Mode
	var audio:
		get: return self
	var gates:
		get: return self
	var level := 0
	var mission := preload("res://game/orders/Route.gd").new()
	var shots := []
	var mobs := []
	var camera_x := 0.0
	var pos := Vector2(260, 320)
	var speed := Vector2.ZERO
	var air_jump := false
	var floor_time := 0.0
	var mode := 1
	var energy := 0
	var got_shower := false
	var hp := 5
	var gate = null

	func protected_index(i): return i == gate
	func view(q): return q - Vector2(camera_x, 0)
	func hurt(k):
		assert(k == -2)
		hp -= 1
	func meteor_reward(): energy += 1
	func add_stamp(s): got_shower = s == "shower"
	func fx(_x, _y): pass
	func draw_circle(_a, _b, _c): pass
	func draw_line(_a, _b, _c, _d, _e): pass
	func draw_arc(_a, _b, _c, _d, _e, _f, _g, _h): pass
	func draw_colored_polygon(_a, _b): pass
	func draw_polyline(_a, _b, _c, _d): pass
	func sprite(_a, _b, _c, _d = 0, _e = false, _f = false): pass


var terrain := Terrain.new()
var g := Mock.new()


func _initialize():
	# Each check is a separate function. An assertion abort returns null, so fail closed.
	if not check_ground() or not check_orbit() or not check_keyboard():
		quit(1)
		return
	quit()


func check_ground():
	for zone in [0, 3, 4]:
		g.level = zone
		var specials := []
		var normal := {}
		for i in range(-600, 600):
			g.camera_x = 345 * i
			var r := terrain.platform(g, i, zone)
			if zone != 4:
				assert((r.position.y <= 326) == (posmod(i + zone, 2) == 1))
			if terrain._special(g, i, zone):
				specials.append(i)
				g.gate = i
				assert(not terrain._special(g, i, zone))
				g.gate = null
			else:
				normal[terrain._kind(g, i, zone)] = true
			terrain.draw_platforms(g, zone, 0)
		assert(specials.size() == 200 and normal.size() == 5)
		var index = specials[132]
		var rect := terrain.platform(g, index, zone)
		g.camera_x = rect.position.x - 260
		g.pos = rect.get_center() - Vector2(0, 9)
		var feet := g.pos - Vector2(0, 1)
		g.mobs = [{"p": feet, "home": feet, "ledge": index}]
		g.speed = Vector2(0, 60)
		terrain.land(g, g.pos - Vector2(0, 2))
		assert(g.pos.y == rect.position.y and g.air_jump)
		for i in 90:
			terrain.update(g, DT)
			terrain.draw_platforms(g, zone, 0)
		match zone:
			0: assert(g.speed.y < -700)
			3:
				assert(terrain.platform(g, index, zone).size.x == 0)
				assert(g.mobs[0].p.y == 492)
				for i in 200:
					terrain.update(g, DT)
				assert(terrain.platform(g, index, zone).size.x > 0)
			4:
				assert(g.pos.y != rect.position.y)
				assert(is_equal_approx(g.mobs[0].home.y, g.pos.y))
				assert(is_equal_approx(terrain.platform(g, index, zone).position.y, g.pos.y))
		print("PASS skins, specials, collision and gate protection ", zone)
		terrain.reset()
	return true


func check_orbit():
	g.level = 2
	g.camera_x = 0
	g.pos = Vector2(270, 320)
	# A premature visit to the final zone may not trigger the destination challenge.
	g.mission.begin(3, 2, false, [3, 4, 3, 0, 1, 2])
	g.mission.crossed(2)
	assert(g.mission.target == 2 and not g.mission.ready(2))
	terrain.update(g, DT)
	assert(terrain._next + DT >= 7 and terrain._next + DT <= 12)
	for i in 300:
		terrain.update(g, DT)
	assert(terrain.rocks.is_empty())
	terrain.reset()

	for zone in [4, 3, 0, 1, 2]:
		g.mission.crossed(zone)
	assert(g.mission.ready(2))
	for i in 14:
		terrain.update(g, DT)
	assert(terrain.rocks.is_empty())
	for i in 55:
		terrain.update(g, DT)
		terrain.draw_meteors(g)
	assert(terrain.rocks.size() == 1 and terrain.rocks[0].p.y < 0)
	for i in 200:
		terrain.update(g, DT)
		terrain.draw_meteors(g)
	assert(g.hp == 4 and terrain.rocks.is_empty())
	print("PASS detour timing, destination warning, meteor flight and damage")

	terrain.reset()
	terrain._wave(g, 3)
	var fired := 0
	for i in 260:
		for rock in terrain.rocks:
			if rock.age > 1:
				g.shots.append([rock.p, Vector2.ZERO, 1.0])
				fired += 1
		terrain.update(g, DT)
		terrain.draw_meteors(g)
	assert(fired == 9 and terrain.rocks.is_empty() and g.energy == 3 and g.got_shower)
	print("PASS staggered shower, three hits each, stamp and rewards")
	terrain.reset()
	return true


func check_keyboard():
	g.speed = Vector2(145, 0)
	for i in 230:
		terrain.update(g, DT)
		var muzzle := g.pos - Vector2(0, 26)
		var intercept := terrain.aim(g, muzzle, 1)
		if i % 13 == 0 and intercept != Vector2.ZERO:
			g.shots.append([muzzle, intercept * 890, 1.25])
		for shot in g.shots:
			shot[0] += shot[1] * DT
		g.pos.x += g.speed.x * DT
		g.camera_x += g.speed.x * DT
	assert(g.hp == 4 and g.energy == 4)
	print("PASS dynamic keyboard intercept")
	return true
