extends "res://tests/GameTest.gd"

const STEP = 1.0 / 60
var g


func _initialize():
	check.call_deferred()


func setup(z, dir, stage):
	var destination = [1, 2, 1, 0, 3][z]
	g.begin_order(destination, false, [z, destination])
	g.stage = stage
	g.arrive()
	g.shield = 90
	g.mobs.clear()
	g.camera_x = 0
	g.pos.x = 235 if dir > 0 else 725
	g.speed.x = 145 * dir
	g.spawn_clock = 0.0


func check():
	g = new_game()
	seed(9271)
	for z in 5:
		for dir in [1, -1]:
			for stage in [0, 1, 4]:
				setup(z, dir, stage)
				g.waves.tick(g, STEP)
				var n = 1 if stage == 0 else (2 if stage == 1 else 3)
				assert(g.mobs.size() == n)
				if stage == 0:
					assert(g.waves.count_for(stage) == 2)
					continue
				var ledges = 0
				var heights = []
				for m in g.mobs:
					if m.has("ledge"): ledges += 1
					if m.home.y not in heights: heights.append(m.home.y)
					assert((m.home.x - g.pos.x) * dir >= 325)
				assert(ledges == (0 if g.flying() else 1))
				assert(heights.size() == (n if g.flying() else 2))
				var warnings = []
				var attacks = []
				for i in 190:
					g.t += STEP
					for m in g.mobs.duplicate():
						var prev = m.clock
						g.update_cat(m, STEP)
						if prev < 0.85 and m.clock >= 0.85: warnings.append(i)
						if prev < 1.46 and m.clock >= 1.46: attacks.append(i)
						if m.has("ledge"):
							var rect = g.platform(m.ledge, z)
							if not m.has("entry_x"):
								assert(rect.position.x <= m.p.x and rect.end.x >= m.p.x)
				assert(attacks.size() == n)
				for j in range(1, n):
					assert(warnings[j] - warnings[j - 1] >= 22)
					assert(attacks[j] - attacks[j - 1] >= 22)
					assert(attacks[j] - attacks[j - 1] <= 30)
	print("PASS 30 openings on both sides in five zones, lanes, platform edges and first attack spacing")
	setup(2, 1, 4)
	g.terrain.rocks.append({})
	g.waves.tick(g, STEP)
	assert(g.mobs.size() == 2)
	g.terrain.rocks.clear()
	g.begin_order(0, false, [2, 1, 0])
	g.spawn_clock = 0
	g.waves.tick(g, STEP)
	assert(g.mobs.is_empty())
	setup(0, 1, 4)
	g.mission.progress = 1
	g.mission.target = 0
	g.waves.tick(g, STEP)
	assert(g.mobs.is_empty())
	setup(0, 1, 4)
	g.kills = g.quota()
	g.charge_age = 1
	g.waves.tick(g, STEP)
	assert(g.mobs.is_empty())
	print("PASS meteor pressure, pickup, mailbox and charge protection")
	setup(1, 1, 4)
	g.spawn_cat(750)
	var gone = g.mobs[0]
	gone.clock = 1.45
	gone.p.x = -100
	g.update_cat(gone, STEP)
	assert(g.hazards.is_empty() and g.mobs.is_empty())
	for z in 5:
		setup(z, 1, 4)
		var peak = 0
		var last_warning = -100
		for i in 1200:
			g._physics_process(STEP)
			peak = maxi(peak, g.mobs.size())
			for m in g.mobs:
				if m.clock >= 0.85 and m.clock < 0.85 + STEP:
					assert(i - last_warning >= 21)
					last_warning = i
			assert(g.mobs.size() <= 5)
		assert(peak >= 3)
	print("PASS offscreen pursuit and five 20-second no-fire pressure tests with staggered repeat attacks")
	g.queue_free()
	await process_frame
	quit()
