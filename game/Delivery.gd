extends "res://game/ui/Postcard.gd"
## Coordinates the lifetime of a delivery shift, from choosing a card to the
## result screen. The page on top of a run is independent of its simulation mode.

enum Mode { TITLE, PLAYING, PAUSED, FAILED, DELIVERED }

const ROUTE = preload("res://game/orders/Route.gd")
const Depth = preload("res://game/world/Depth.gd")
const CAST = preload("res://game/cats/Roster.gd").CAST
# Physical neighbors differ from the IDs used to index art and encounters.
const ORDER = ROUTE.WORLD_ORDER
const FLIGHT = 2.15
const SPAWN_INTERVAL_SCALE = [1.0, 0.90, 0.82, 0.90, 0.82]

const HUH = 0
const NYAN = 1
const MAXWELL = 3
const MILK = 9
const ALIEN = 10
const SPIN = 11
const TRIO = 12
const KEYS = 13
const COUGH = 15
const JAM = 16
const HISS = 17
const WINGS = 18
const SMUDGE = 19
const DAKAIMEN = 22

const ITEMS = preload("res://assets/sprites/Items.png")
const EXTRA = preload("res://assets/sprites/Encore.png")
const INK = Color("201937")
const PAPER = Color("fff2cd")
const GOLD = Color("ffca43")
const RED = Color("ed485c")
const ICONS = [
	Rect2(8, 108, 406, 266), Rect2(474, 40, 298, 380), Rect2(837, 95, 410, 284),
	Rect2(0, 418, 419, 448), Rect2(423, 450, 403, 378), Rect2(832, 505, 420, 264),
	Rect2(0, 955, 416, 178), Rect2(425, 955, 399, 210), Rect2(827, 955, 427, 179)]

var field := preload("res://game/rendering/Playfield.gd").new(self)
var audio := preload("res://game/audio/GameAudio.gd").new()
var scenery := preload("res://game/world/Scenery.gd").new(self)
var gates := preload("res://game/world/Portals.gd").new(self)
var attacks := preload("res://game/combat/Attacks.gd").new()
var terrain := preload("res://game/world/Terrain.gd").new()
var waves := preload("res://game/combat/Waves.gd").new()
var mission := ROUTE.new()
var icons = []
var arrows = []

# A successful delivery can continue the same shift with a new itinerary.
var mode := Mode.TITLE
var deals := []
var level := 0
var stage := 0
var hp := 5
var score := 0
var best := 0
var travel := 0.0
var shift_best := 0
var runs_best := 0
var killer := -1
var fresh_stamps := []
var toast := ""
var toast_time := 0.0

# World coordinates use the courier’s feet. Only drawing and mouse input invert Asia.
var pos := Vector2(45, 492)
var speed := Vector2.ZERO
var face := 1
var look := 1
var camera_x := 0.0
var floor_time := 0.1
var buffer := 0.0
var air_jump := true
var shield := 0.0
var hold_fire := false

# During a crossing, level already names the destination. slide counts down to zero.
var previous_zone = 0
var departure = Vector2.ZERO
var duration = FLIGHT
var slide := 0.0
var last_dir := 1

# Charge resets on arrival. A live combo carries across the crossing.
var kills := 0
var bonus := 0
var charge_age := -1.0
var run_combo := 0
var chain := 0
var streak := 0.0
var fever := 0.0
var asia_streak := 0

# Encounter state and short-lived combat effects.
var t := 0.0
var cooldown := 0.0
var spawn_clock := 0.0
var serial := 0
var bag = []
var previous_kind = -1
var source_id := -1
var mobs := []
var shots := []
var hazards := []
var retirements := []
var pops := []


func region(sheet, rect):
	var tex = AtlasTexture.new()
	tex.atlas = sheet
	tex.region = rect
	tex.filter_clip = true
	return tex


func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	field.setup()
	for x in [10, 322]: arrows.append(region(EXTRA, Rect2(x, 976, 300, 249)))
	for rect in ICONS: icons.append(region(ITEMS, rect))
	setup_desk()
	best = profile.data.best
	add_child(audio)
	audio.setup(self)
	scenery.setup()
	arrive()
	scenery.update()


func goal_text():
	if slide > 0: return loc("穿越中", "In transit")
	if mission.target < 0: return ""
	if mission.collecting:
		return loc("向右飞，取信", "Fly right to collect") + "  →"
	if mission.ready(level):
		if not mission.available: return loc("躲开这一波！", "Dodge the wave!")
		return loc("投进邮箱", "Reach mailbox") + ("  >" if mission.mailbox.x > pos.x else "  <")
	var next = mission.goal()
	var index = ORDER.find(level)
	var required = ORDER.find(next)
	var d = signi(required - index)
	# After a detour, lead the player back to the next unchecked stop.
	var stop = ORDER[index + d]
	var progress = "%d/%d" % [mission.progress, mission.path.size() - 1]
	if energy() >= quota(): progress = loc("充能完毕", "CHARGED!")
	return "%s   %s %s" % [progress, "↑" if d > 0 else "↓", zone_name(stop)]


func open_orders():
	audio.cancel_celebration()
	deals = ROUTE.offers()
	go("orders")


func take_order(i):
	if i >= 0 and i < deals.size():
		var route = deals[i]
		begin_order(route[-1], mode == Mode.DELIVERED, route)


# Retry restores the same itinerary with a fresh shift. Continuing after
# a delivery keeps health, distance, score and accumulated difficulty.
func begin_order(target: int, continuing = false, itinerary = []):
	if not continuing:
		level = 0
		travel = 0
		hp = 5
		score = 0
		stage = 0
		runs_best = best
		shift_best = 0
	if not itinerary.is_empty(): level = itinerary[0]
	camera_x = 0
	slide = 0
	fresh_stamps.clear()
	mission.begin(level, target, continuing, itinerary)
	killer = -1
	toast_time = 0
	audio.last_call.clear()
	reset_chain()
	audio.stop_combat()
	mode = Mode.PLAYING
	go("")
	hold_fire = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	arrive()
	audio.pause_audio(false)
	audio.start_music(level, false)
	scenery.update()


func back_home():
	audio.stop_combat()
	audio.pause_audio(false)
	mode = Mode.TITLE
	level = 0
	slide = 0
	camera_x = 0
	mission.target = -1
	mission.collecting = false
	mission.path.clear()
	mission.enter()
	arrive()
	audio.start_music(0, false)
	go("")


func reset_chain():
	run_combo = 0
	chain = 0
	streak = 0
	fever = 0


func add_stamp(id):
	if id in profile.data.stamps: return
	profile.data.stamps.append(id)
	fresh_stamps.append(id)
	toast = desk.stamp_name(self, id)
	toast_time = 2.25
	profile.save_now()


func complete_order():
	if mode != Mode.PLAYING: return
	mode = Mode.DELIVERED
	terrain.reset()
	profile.data.deliveries += 1
	if not mission.damaged: add_stamp("perfect")
	if level == 2: add_stamp("mars")
	save_best()
	profile.save_now()
	audio.stop_combat()
	go("")
	audio.celebrate_delivery()


func pause_game():
	if mode not in [Mode.PLAYING, Mode.PAUSED]: return
	mode = Mode.PAUSED if mode == Mode.PLAYING else Mode.PLAYING
	audio.pause_audio(mode == Mode.PAUSED)
	go("keys" if mode == Mode.PAUSED else "")
	hold_fire = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if mode == Mode.PAUSED: profile.save_now()


func flying():
	return level in [1, 2]


# Clear only state local to the world. The itinerary and shift survive.
func arrive():
	terrain.reset()
	asia_streak = 0
	pos = Vector2(camera_x + 235, 310 if flying() else 492)
	speed = Vector2.ZERO
	face = 1
	look = 1
	shield = 1.25
	floor_time = 0.1
	buffer = 0
	air_jump = true
	# Preserve a live chain during the crossing.
	mission.enter()
	retirements.clear()
	kills = 0
	bonus = 0
	charge_age = -1
	serial = 0
	bag.clear()
	audio.next_call = -1
	cooldown = 0
	waves.reset()
	spawn_clock = 1.70 if stage == 0 else 1.20
	mobs.clear()
	pops.clear()
	shots.clear()
	hazards.clear()
	if mission.collecting:
		shield = 0
		mission.letter = pos + Vector2(625, -26)
	else:
		spawn_cat(720)


func platform(index, zone):
	return terrain.platform(self, index, zone)


# Draw without replacement. The first visitor introduces the layer.
func draw_kind():
	if bag.is_empty():
		bag = CAST[level].duplicate()
		if serial == 0:
			previous_kind = bag.pop_front()
			bag.shuffle()
			return previous_kind
		bag.shuffle()
		if bag.back() == previous_kind: bag.push_front(bag.pop_back())
	previous_kind = bag.pop_back()
	return previous_kind


func flight_floor(kind):
	var overhead = 1.7 if kind in [WINGS, NYAN] else (1.36 if kind == MAXWELL else 1.1)
	return 104.0 + visual_height(kind) * overhead


func spawn_cat(screen_x):
	var kind = draw_kind()
	var at = Vector2(camera_x + screen_x, 492)
	var perch = null
	if flying():
		at.y = [330, 200, 420, 260, 370, 160][serial % 6]
		at.y = maxf(flight_floor(kind), at.y)
	elif (serial % 3 == 1 or kind == DAKAIMEN) and kind != SPIN:
		var idx = roundi((at.x - 415) / 345)
		var ledge = platform(idx, level)
		if ledge.size.x > 0 and absf(ledge.get_center().x - pos.x) > 220:
			perch = idx
			at = Vector2(ledge.get_center().x, ledge.position.y)
	var m = {"k": kind, "p": at, "home": at, "age": 0.0, "clock": 0.0,
		"aim": Vector2.ZERO, "dir": -1 if screen_x > pos.x - camera_x else 1,
		"life": 4 if kind == SPIN else (3 if kind in [ALIEN, TRIO] else 2), "flash": 0.0}
	if perch != null: m.ledge = perch
	mobs.append(m)
	serial += 1


# The HUD and the reward must agree on the exact physics frame of a defeat.
func has_platform_bonus() -> bool:
	if flying() or speed.y != 0:
		return false
	for ledge in platforms_for_zone(level):
		if is_equal_approx(pos.y, ledge.position.y) and ledge.position.x <= pos.x and pos.x <= ledge.end.x:
			return true
	return false


func energy() -> int:
	return kills + bonus


func destination(direction):
	var index = ORDER.find(level) + direction
	return ORDER[index] if index >= 0 and index < ORDER.size() else -1


func quota():
	return mini(12 + stage * 2, 18)


func switch_layer(direction):
	var next = destination(direction)
	if slide > 0 or energy() < quota() or gates.contact() != direction or next < 0 or next >= ORDER.size():
		return
	audio.stop_combat()
	previous_zone = level
	departure = field.hero_center()
	level = next
	stage += 1
	if mission.target >= 0:
		if mission.crossed(level):
			toast = loc("已取件 · 折返投递", "Collected · Return trip")
			toast_time = 2.2
		if mission.gates >= 10: add_stamp("lost")
	if level == 4: add_stamp("asia")
	if level == 2: add_stamp("orbit")
	score += 500
	hp = mini(hp + 1, 5)
	save_best()
	last_dir = direction
	duration = Depth.CROSSING if 4 in [previous_zone, level] else FLIGHT
	slide = duration
	audio.wind.pitch_scale = FLIGHT / duration
	arrive()
	audio.start_music(level, true)
	if audio.can_sound(): audio.wind.play()


func _input(e):
	if profile.is_choosing(): return
	if desk.mixer.handle(self, e): return
	if e is InputEventKey and e.pressed and not e.echo:
		# A late jump must not dismiss the result or start another run.
		if mode in [Mode.FAILED, Mode.DELIVERED] and page.is_empty() and e.keycode == KEY_SPACE: return
		if page == "orders" and e.keycode in [KEY_1, KEY_2, KEY_3]:
			take_order(e.keycode - KEY_1)
			return
		if e.keycode == KEY_M or e.physical_keycode == KEY_M:
			audio.muted = not audio.muted
			profile.data.music = not audio.muted
			desk.mixer.apply(self)
			profile.queue_save()
			audio.mix_music()
			return
		if (e.keycode == KEY_P or e.physical_keycode == KEY_P) and mode in [Mode.PLAYING, Mode.PAUSED]:
			pause_game()
			return
		if e.keycode == KEY_ESCAPE:
			if mode == Mode.PLAYING or (mode == Mode.PAUSED and page == "keys"): pause_game()
			else: desk.back(self)
			return
		if mode == Mode.PLAYING and slide <= 0 and (e.keycode in [KEY_SPACE, KEY_W, KEY_UP, KEY_ENTER] or e.physical_keycode == KEY_W):
			buffer = 0.13
		# Gameplay keys must not activate the pause button underneath the cursor.
		if mode == Mode.PLAYING: return
	var action = nav(e)
	if action != "":
		desk.activate(self, action)
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if not e.pressed: hold_fire = false
		elif mode == Mode.PLAYING and not hold_fire: fire(mouse_target())


func height_of(k):
	if k == NYAN: return 53
	if k == 24: return 90
	return 82 if k == ALIEN else (55 if k in [TRIO, SPIN, WINGS, MAXWELL] else 74)


# Maintain safe contact bounds while giving narrow silhouettes enough pixels.
func visual_height(k: int) -> float:
	match k:
		NYAN: return 64.0
		TRIO: return 90.0
		MAXWELL, WINGS: return 82.0
		SPIN: return 97.0
		14, 27, 37, 42, 43: return 126.0
		24, 33, 34, 47: return 117.0
		23, 38, 45, 46, 48: return 108.0
		31: return 90.0
	return 100.0


func center(m):
	return m.p - Vector2(0, height_of(m.k) * 0.46)


func fire(target = null):
	if mission.collecting or slide > 0 or cooldown > 0 or mode != Mode.PLAYING: return
	var start = pos - Vector2(0, 26)
	var dir = Vector2(face, 0)
	if target != null:
		dir = start.direction_to(target)
		if abs(dir.x) > 0.05: face = signi(roundi(dir.x * 100))
	else:
		var nearest = INF
		for m in mobs:
			var diff = center(m) - start
			if diff.x * face > 0 and abs(diff.y) < minf(85, maxf(40, abs(diff.x) * 0.15)) and diff.length() < nearest:
				nearest = diff.length()
				dir = diff.normalized()
		if level == 2:
			var intercept = terrain.aim(self, start, face)
			if intercept != Vector2.ZERO: dir = intercept
	shots.append([start, dir * 890, 1.25])
	if run_combo >= 8 or fever > 0:
		shots.append([start + dir.orthogonal() * 9, dir.rotated(-0.036) * 890, 1.25])
	cooldown = 0.095 if fever > 0 else (0.172 if run_combo >= 5 else 0.215)
	audio.fx(920, 460)


func hurt(kind = -1):
	if shield > 0 or hp <= 0 or mode != Mode.PLAYING: return
	hp -= 1
	shield = 1.35
	mission.damaged = true
	asia_streak = 0
	reset_chain()
	audio.fx(230, 55)
	if hp <= 0:
		mode = Mode.FAILED
		killer = kind
		if killer >= 0:
			var key = str(killer)
			profile.data.killers[key] = profile.data.killers.get(key, 0) + 1
			if killer == HUH: add_stamp("huh")
			if profile.data.killers[key] >= 5: add_stamp("refused")
		terrain.reset()
		audio.stop_combat()
		save_best()
		profile.save_now()
		go("")
		desk.show_killer(self)


func meteor_reward():
	var ready = energy() >= quota()
	bonus += 1
	check_charge(ready)


func check_charge(was_ready):
	if not was_ready and energy() >= quota() and not mission.ready(level):
		charge_age = 0
		gates.place_exits()
		if audio.can_sound(): audio.charged.play()
		audio.mix_music()


func defeat(m, stomp = false):
	if mode != Mode.PLAYING or not mobs.has(m): return
	mobs.erase(m)
	var id = m.k
	if level == 4:
		asia_streak = asia_streak + 1 if stomp else 0
		if asia_streak >= 3: add_stamp("stomp")
	var key = str(id)
	var first = not profile.data.ko.has(key)
	profile.data.ko[key] = profile.data.ko.get(key, 0) + 1
	if profile.data.ko.size() == LABELS.size(): add_stamp("cats")
	if clips.has_clip(id):
		retirements.append({"id": id, "p": m.p, "age": 0.0, "h": visual_height(m.k), "flip": flip_for(m)})
		audio.play_defeat(id)
	var was_ready = energy() >= quota()
	kills += 1
	if has_platform_bonus(): bonus += 1
	check_charge(was_ready)

	run_combo = run_combo + 1 if streak > 0 else 1
	chain = mini(run_combo, 5)
	streak = 4.0
	if run_combo == 12:
		fever = 5
		audio.fx(780, 1750)
	elif not clips.has_clip(id): audio.fx(540 + chain * 95, 1240)
	mission.best_chain = maxi(mission.best_chain, run_combo)
	shift_best = maxi(shift_best, run_combo)
	profile.data.combo = maxi(profile.data.combo, run_combo)
	score += 100 * chain
	pops.append([m.p, 0.55, m.k, "+%d" % (100 * chain)])
	save_best()
	if first: profile.save_now()
	else: profile.queue_save()


func hazard(at, v, style, r = 10.0, gravity = 0.0, life = 3.5):
	var b = {"p": at, "v": v, "style": style, "r": r, "g": gravity, "life": life, "source": source_id, "kind": source_id}
	hazards.append(b)
	return b


func attack(m):
	source_id = m.k
	attacks.attack(self, m)
	source_id = -1


func flip_for(m):
	return clips.faces_right(m.k) != (m.dir > 0)


# The warning clock may be held to stagger a wave. Animation time keeps
# running so an already audible attack cannot restart when another cat enters.
func update_cat(m, dt):
	var prev = m.clock
	m.age += dt
	m.flash -= dt
	if waves.staging(self, m, dt): return
	var waiting = waves.wait_for_warning(self, m, dt)
	if not waiting: m.clock += dt
	var cue = 1.30 if m.k == HUH else (1.16 if m.k == WINGS else 1.36)
	if prev < cue and m.clock >= cue and clips.has_clip(m.k):
		m.pose_age = m.clock - cue
		if absf(m.p.x - camera_x - 480) < 530: audio.play_attack(m.k)
	elif m.has("pose_age"):
		m.pose_age += dt
	if m.clock < 0.85:
		m.dir = 1 if pos.x > m.p.x else -1
		if not waiting: m.p.x += dt * (125 if m.k != MILK else 65) * m.dir
		if flying(): m.p.y = move_toward(m.p.y, m.home.y + 28 * sin(m.age * 3), dt * 98)
		elif m.home.y < 492: m.p.x = clampf(m.p.x, m.home.x - 60, m.home.x + 60)
		m.aim = pos - Vector2(0, 26)
		m.lock = m.aim
		m.aim.x += clampf(speed.x * 0.85, -185, 185)
	elif prev < attacks.START and m.clock >= attacks.START:
		attack(m)
	elif m.clock > attacks.START:
		source_id = m.k
		attacks.move(self, m, dt)
		source_id = -1
		if m.clock > 2.34 and m.get("pose_age", INF) >= clips.length(m.k, "attack"):
			m.clock = 0
			m.erase("pose_age")

	if abs(m.p.x - pos.x) > 1100: mobs.erase(m)


func mouse_target():
	var p = get_local_mouse_position()
	if level == 4: p.y = 555 - p.y
	return p + Vector2(camera_x, 0)


# World time freezes during crossings. _process still draws the journey and UI.
func _physics_process(dt: float) -> void:
	if mode != Mode.PLAYING: return
	if slide > 0:
		slide = maxf(0, slide - dt)
		audio.mix_music()
		return
	if charge_age >= 0:
		charge_age += dt
		if charge_age < 1.3: audio.mix_music()
	t += dt
	if not mission.collecting: terrain.update(self, dt)
	if mode != Mode.PLAYING: return
	_tick_timers(dt)
	var old = pos
	_move_courier(old, dt)
	# A gate starts a new world immediately. Never tick the new enemies
	# or count the teleport as distance travelled on the departing frame.
	if _advance_order(old, dt):
		return
	_update_combat(old, dt)


func _tick_timers(dt: float) -> void:
	shield -= dt
	buffer -= dt
	floor_time -= dt
	cooldown -= dt
	streak -= dt
	fever = maxf(0, fever - dt)
	if streak <= 0 and run_combo > 0: reset_chain()
	toast_time -= dt
	for d in retirements.duplicate():
		d.age += dt
		if d.age >= clips.length(d.id, "dead"): retirements.erase(d)


# The courier drifts right at rest. Keyboard movement can overcome that drift.
# A buffered jump survives a near landing, and floor_time allows a late jump.
func _move_courier(old: Vector2, dt: float) -> void:
	var axis = Input.get_axis("left", "right")
	if axis == 0: axis = int(Input.is_physical_key_pressed(KEY_D)) - int(Input.is_physical_key_pressed(KEY_A))
	if Input.is_key_pressed(KEY_LEFT): axis = -1
	if Input.is_key_pressed(KEY_RIGHT): axis = 1
	if axis != 0:
		face = 1 if axis > 0 else -1
		look = face
	speed.x = move_toward(speed.x, 145 + axis * 365, dt * 2900)
	if flying():
		var vertical = Input.get_axis("up", "down")
		if vertical == 0: vertical = int(Input.is_physical_key_pressed(KEY_S)) - int(Input.is_physical_key_pressed(KEY_W))
		if Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_UP): vertical = -1
		if Input.is_key_pressed(KEY_DOWN): vertical = 1
		speed.y = move_toward(speed.y, vertical * 360, dt * 2400)
	else:
		if buffer > 0 and (floor_time > 0 or air_jump):
			if floor_time <= 0: air_jump = false
			speed.y = -650
			buffer = 0
			floor_time = 0
			audio.fx(420, 880)
		speed.y += 1430 * dt
	pos += speed * dt
	pos.y = maxf(pos.y, 110)
	if not flying(): terrain.land(self, old)
	elif pos.y >= 492:
		pos.y = 492
		speed.y = 0


# Return true while a pickup, crossing or completed delivery owns the frame.
func _advance_order(old: Vector2, dt: float) -> bool:
	if energy() >= quota():
		var direction = gates.contact()
		if direction != 0:
			switch_layer(direction)
			return true
	travel += absf(pos.x - old.x)
	profile.data.distance += absf(pos.x - old.x) / 30.0
	if mission.collecting:
		camera_x = lerpf(camera_x, pos.x - 285, 1 - exp(-dt * 4))
		if mission.collect(self, dt):
			shield = 1.25
			spawn_cat(800)
			toast = loc("已取信，出发！", "Mail collected!") + "   ↓ " + zone_name(mission.goal())
			toast_time = 1.55
			audio.fx(710, 1430)
		return true
	if mission.step(self, dt):
		complete_order()
		return true
	camera_x = lerpf(camera_x, pos.x - (285 if look > 0 else 675), 1 - exp(-dt * 4))
	return false


func _update_combat(old: Vector2, dt: float) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not hold_fire and point_action(get_local_mouse_position()) == "":
		fire(mouse_target())
	elif (Input.is_key_pressed(KEY_J) or Input.is_key_pressed(KEY_Z)
			or Input.is_physical_key_pressed(KEY_J) or Input.is_physical_key_pressed(KEY_Z)):
		fire()
	waves.tick(self, dt)
	for p in pops: p[1] -= dt
	while pops and pops[0][1] <= 0: pops.pop_front()
	for m in mobs.duplicate(): update_cat(m, dt)
	_update_envelopes(dt)
	_check_body_contacts(old)
	# A child projectile inherits the original attacker's ID even after its
	# parent has left the screen. The result card needs that ID for replays.
	for b in hazards.duplicate():
		if mode != Mode.PLAYING: break
		source_id = b.source
		attacks.tick(self, b, dt)
		source_id = -1


# Shots store [world position, velocity, remaining lifetime in seconds].
func _update_envelopes(dt: float) -> void:
	for b in shots.duplicate():
		b[0] += b[1] * dt
		b[2] -= dt
		if b[2] <= 0:
			shots.erase(b)
			continue
		for m in mobs:
			if abs(b[0].x - m.p.x) < 32 and b[0].y <= m.p.y and b[0].y >= m.p.y - visual_height(m.k):
				shots.erase(b)
				m.life -= 1
				m.flash = 0.09
				if m.life <= 0: defeat(m)
				break


func _check_body_contacts(old: Vector2) -> void:
	for m in mobs:
		if abs(pos.x - m.p.x) > 39: continue
		var top = m.p.y - height_of(m.k) + 12
		var crown = m.p.y - visual_height(m.k) + 12
		if not flying() and speed.y > 0 and old.y <= top + 14 and pos.y >= crown:
			pos.y = minf(pos.y, maxf(old.y, crown))
			speed.y = -700
			air_jump = true
			defeat(m, true)
			break
		if pos.y > top + 12 and pos.y < m.p.y + 38: hurt(m.k)


func save_best():
	if score > best:
		best = score
		profile.data.best = best
		profile.queue_save()


func box(r, c):
	draw_rect(r.grow(3), INK)
	draw_rect(r, c)


func view(p):
	return p - Vector2(camera_x, 0)


func sprite(tex, p, size, angle = 0.0, flip = false, invert = false, tint = Color.WHITE):
	if invert: p.y = 555 - p.y
	draw_set_transform(p, -angle if invert else angle, Vector2(-1 if flip else 1, -1 if invert else 1))
	draw_texture_rect(tex, Rect2(-size / 2, size), false, tint)
	draw_set_transform(Vector2.ZERO)


func icon(i, p, width, angle = 0.0, invert = false):
	sprite(icons[i], p, Vector2(width, width / ICONS[i].size.aspect()), angle, false, invert)


func panorama(zone, y):
	if zone in [0, 3, 4] and mode != Mode.TITLE:
		terrain.draw_platforms(self, zone, y)


func platforms_for_zone(zone):
	var out = []
	var chunk = floori(camera_x / 345)
	for i in range(chunk - 2, chunk + 3): out.append(platform(i, zone))
	return out


# Draw back to front. A modal page replaces the hit targets registered by
# the HUD, and all referenced atlases stay alive until the draw list is complete.
func _draw():
	hits.clear()
	if mode == Mode.TITLE:
		if page == "": front.draw_title(self)
	elif slide > 0:
		scenery.draw_journey()
	else:
		panorama(level, 0)
		gates.draw()
		field.draw_combat()
		mission.draw(self)
		if charge_age >= 0: gates.draw_charge()
	if mode in [Mode.PLAYING, Mode.PAUSED]:
		front.draw_hud(self)
		if toast_time > 0:
			text_at(toast, Rect2(280, 88, 400, 38), 22, GOLD, HORIZONTAL_ALIGNMENT_CENTER, 5)
	if mode != Mode.TITLE and slide <= 0:
		field.draw_hero()
		if mission.collecting: mission.draw_letter(self)
	if page != "" or mode in [Mode.PAUSED, Mode.FAILED, Mode.DELIVERED]:
		hits.clear()
		desk.draw(self)
	if not profile.persistent and page != "save":
		text_at(loc("本次进度可能无法保留，请导出备份", "Progress may be temporary. Export a backup."), Rect2(40, 507, 880, 32), 16, GOLD, HORIZONTAL_ALIGNMENT_CENTER, 4)
	clips.finish_frame()


func _process(dt: float) -> void:
	audio.update_celebration(dt)
	ui_time += dt
	scenery.update()
	desk.step(self, dt)
	queue_redraw()
