extends SceneTree

# godot --headless --script res://TestRoutes.gd
const Route = preload("res://Asset/Post/Route.gd")
const Delivery = preload("res://Asset/Delivery.gd")
const Roster = preload("res://Asset/Post/Roster.gd")
const Clips = preload("res://Asset/Post/Clips/ClipData.gd")
const ORDER = [4, 3, 0, 1, 2]
const HOPS = [2, 3, 5]
# Independent snapshot of v9 by stable review ID. Spawn order can differ.
const POOLS = [
	[0, 2, 6, 7, 9, 13, 19, 30, 39, 48],
	[1, 4, 18, 24, 27, 29, 33, 38, 42, 43, 46],
	[1, 3, 10, 11, 18, 24, 29, 33, 34, 37, 40, 46, 47],
	[6, 8, 9, 11, 14, 15, 16, 17, 31, 36, 46],
	[4, 5, 12, 16, 17, 20, 21, 22, 23, 37, 43, 44, 45],
]

class Courier:
	var level := 0
	var pos := Vector2(100, 492)
	var speed := Vector2(140, 0)

	func flying() -> bool:
		return level in [1, 2]


func _initialize():
	# The caller gets a nonzero exit even if an assertion aborts a subtest.
	var passed = check_cast() and check_deals() and check_detour()
	quit(0 if passed else 1)


func check_cast() -> bool:
	assert(Delivery.CAST.size() == POOLS.size())
	var ids := {}
	for zone in POOLS.size():
		var actual = Delivery.CAST[zone].duplicate()
		actual.sort()
		assert(actual == POOLS[zone], "Wrong pool for zone %d" % zone)
		for id in actual:
			ids[id] = true
			assert(Roster.LABELS.has(id) and Clips.DATA.has(id))
	assert(ids.size() == 43 and Roster.LABELS.size() == 43 and Clips.DATA.size() == 43)
	print("PASS 43 stable IDs, five v9 pools, roster and clips")
	return true


func check_deals() -> bool:
	assert(Delivery.ORDER == ORDER and Route.WORLD_ORDER == ORDER)
	seed(0xCA7537)
	var seen := [{}, {}, {}]
	for trial in 1000:
		var offers = Route.offers()
		assert(offers.size() == 3)
		var endpoints := {}
		for slot in HOPS.size():
			var path: Array = offers[slot]
			assert(path.size() == HOPS[slot] + 1)
			var pair := Vector2i(path.front(), path.back())
			assert(pair.x != pair.y and not endpoints.has(pair), str(offers))
			endpoints[pair] = true
			seen[slot][str(path)] = true
			if not check_card(path):
				return false
	# Exhaust all valid straight and one-turn itineraries with a repeatable seed.
	var counts := [seen[0].size(), seen[1].size(), seen[2].size()]
	assert(counts == [6, 4, 8], "Route diversity changed: %s" % [counts])
	print("PASS 1000 offer sets, 3000 deliveries, distinct itineraries ", counts)
	return true


func check_card(path: Array) -> bool:
	var route := Route.new()
	var g := Courier.new()
	g.level = path[0]
	route.begin(g.level, path[-1], false, path)
	var turns := 0
	var direction := 0
	for i in range(1, path.size()):
		assert(g.level in ORDER and path[i] in ORDER)
		var step := ORDER.find(path[i]) - ORDER.find(g.level)
		assert(absi(step) == 1, str(path))
		if direction != 0 and step != direction:
			assert(g.level in [2, 4])
			turns += 1
		direction = step
		# Long routes can pass through the destination on the outward leg.
		assert(route.goal() == path[i] and not route.ready(route.target))
		assert(not route.step(g, 8.0) and not route.available and route.challenge == 0.0)
		g.level = path[i]
		var pickup = route.crossed(g.level)
		route.enter()
		var turn = i < path.size() - 1 and path[i + 1] == path[i - 1]
		assert(pickup == turn and route.progress == i and route.gates == i)
	assert(turns == (1 if path.size() == 6 else 0) and route.pickups == turns)
	assert(route.ready(g.level) and not route.ready(route.origin))
	assert(not route.step(g, 2.5) and not route.available)
	assert(not route.step(g, 0.25) and route.available)
	g.pos = route.mailbox + Vector2(0, 26)
	assert(route.step(g, 0.01) and route.delivered == 1)
	return true


func check_detour() -> bool:
	var route := Route.new()
	var g := Courier.new()
	route.begin(0, 3, false, [0, 1, 2, 1, 0, 3])
	# Wrong portal straight to the destination, then return to the starting zone.
	for zone in [3, 0]:
		g.level = zone
		assert(not route.crossed(zone))
		route.enter()
		assert(not route.step(g, 8.0) and not route.available)
		assert(route.progress == 0 and route.goal() == 1 and not route.ready(3))
	for zone in [1, 2, 1, 0, 3]:
		route.crossed(zone)
		route.enter()
	assert(route.ready(3) and route.pickups == 1 and route.gates == 7)
	print("PASS detours cannot skip collection or unlock the mailbox early")
	return true
