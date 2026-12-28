extends RefCounted
## Draws the title and in-game HUD, registering their controls on the shared postcard canvas.

# Exported at 2x from the approved postcard, hand lettering and HUD drawings.
# Each badge occupies a 100 x 100 tile. Live text stays in the game's font.
const TITLE = preload("res://assets/ui/Title.png")
const CARD = preload("res://assets/ui/Card.png")
const START = preload("res://assets/ui/Start.png")
const BADGES = preload("res://assets/ui/Badges.png")
const LINKS = preload("res://assets/ui/Links.png")
const GAUGE = preload("res://assets/ui/Gauge.png")
const CREAM = Color("fff8dc")
const GOLD = Color("ffdb7c")
const NAVY = Color("281e37")
const RED = Color("b4362d")
const SHORTCUTS = ["keys", "language", "album", "stamps", "save", "volume"]
const TILT = -0.01833


func _badge(g, index: int, p: Vector2, scale := 1.0, turn := 0.0):
	g.draw_set_transform(p, turn, Vector2.ONE * scale)
	g.draw_texture_rect_region(BADGES, Rect2(-25, -25, 50, 50), Rect2(index * 100, 0, 100, 100))
	g.draw_set_transform(Vector2.ZERO)


func draw_title(g):
	# Leave the moving town visible under the route and courier.
	var phase := float(g.ui_time) * TAU / 3.1
	var bounce := (1.0 - cos(phase)) * 0.5
	g.draw_rect(Rect2(0, 0, 960, 540), Color("fff3db23"))
	g.draw_texture_rect(TITLE, Rect2(0, 0, 960, 312), false)
	g.icon(0, Vector2(774 + 4 * bounce, 92 - 7 * bounce), 130, deg_to_rad(4 - 3 * bounce))
	_badge(g, 5, Vector2(44, 39))
	g.text_at(g.loc("最高", "Best"), Rect2(70, 11, 121, 24), 16, GOLD, HORIZONTAL_ALIGNMENT_LEFT, 4)
	g.text_at("%06d" % g.best, Rect2(69, 30, 156, 34), 26, CREAM, HORIZONTAL_ALIGNMENT_LEFT, 4)
	g.draw_texture_rect(CARD, Rect2(190, 273, 580, 214), false)
	var active: bool = g.hit("orders", Rect2(328, 320, 304, 72))
	g.draw_set_transform(Vector2(480, 352 if active else 356), TILT)
	g.draw_texture_rect(START, Rect2(-153, -32, 306, 70), false)
	g.text_at(g.loc("开始游戏", "Play"), Rect2(-95, -25, 138, 50), 27, CREAM)
	g.text_at("SPACE", Rect2(52, -13, 65, 26), 15, CREAM)
	g.draw_set_transform(Vector2.ZERO)
	if active:
		_badge(g, 4, Vector2(301, 356), 1.0 + 0.12 * sin(phase * 3))
	_draw_links(g)
	var tip = g.loc("在平台上击败猫咪可获得双倍充能，充满后进入传送门。", "Defeat cats on a platform for double power. Charge up and enter a portal.")
	g.text_at(tip, Rect2(28, 483, 904, 36), 17, CREAM, HORIZONTAL_ALIGNMENT_CENTER, 4)


func _draw_links(g):
	var labels = [g.loc("键位", "Controls"), g.loc("语言", "Language"), g.loc("猫咪图鉴", "Cats"), g.loc("邮册", "Stamps"), g.loc("存档", "Save"), g.loc("音量", "Volume")]
	# Reserve room for each translated label, then distribute the spare width.
	var widths: Array[int] = []
	var size := 16
	var total := 0
	for trial in range(16, 9, -1):
		widths.clear()
		size = trial
		total = 0
		for label in labels:
			var w := 36 + ceili(g.face_font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, trial).x)
			widths.append(w)
			total += w
		if total <= 522: break
	var spare := maxi(0, 522 - total)
	var x := 219
	for i in SHORTCUTS.size():
		var w := widths[i] + spare / 6 + (1 if i < spare % 6 else 0)
		var row_y := roundi(423 + TILT * (x + 0.5 * w - 480))
		var selected: bool = g.hit(SHORTCUTS[i], Rect2(x, row_y - 20, w, 40))
		g.draw_set_transform(Vector2(x, row_y), TILT)
		if i:
			g.draw_line(Vector2(0, -9), Vector2(0, 9), Color("ddbf94"), 1.5)
		if selected:
			g.draw_line(Vector2(9, 16), Vector2(w - 9, 16), RED, 3.0)
		if SHORTCUTS[i] == "volume":
			g.draw_colored_polygon(PackedVector2Array([Vector2(10, -3), Vector2(14, -3), Vector2(19, -8), Vector2(19, 8), Vector2(14, 3), Vector2(10, 3)]), g.BLUE)
			for r in [5, 8]: g.draw_arc(Vector2(19, 0), r, -0.85, 0.85, 12, g.BLUE, 1.7, true)
		else:
			g.draw_texture_rect_region(LINKS, Rect2(8, -10, 20, 20), Rect2(48 * i, 0, 48, 48))
		g.text_at(labels[i], Rect2(29, -17, w - 34, 34), size, RED if selected else NAVY)
		g.draw_set_transform(Vector2.ZERO)
		x += w


func draw_hud(g):
	# Keep the UI upright on the far edge of the playfield in inverted Asia.
	var y := 456 if g.level == 4 else 0
	for i in 5:
		var tile := 1
		var size := 1.0
		if i < g.hp:
			tile = 0
			if g.hp == 1:
				tile = 2
				size += 0.05 * sin(float(g.t) * 7.0)
		_badge(g, tile, Vector2(34 + 34 * i, y + 30), size, [-0.08, 0.05, -0.03, 0.06, -0.05][i])
	_badge(g, 3, Vector2(29, y + 59))
	var position := "%s   %dm" % [g.zone_name(g.level), int(g.travel / 30.0)]
	g.text_at(position, Rect2(44, y + 45, 202, 27), 17, CREAM, HORIZONTAL_ALIGNMENT_LEFT, 3)
	# At the ceiling, reserve a gap for the courier between the counter and the meter.
	# Keep the normal anchors everywhere else. Physics and flight limits stay fixed.
	var middle := Vector2(324, 636)
	var combo_x := 635.0
	var player: Vector2 = g.view(g.pos)
	if g.slide <= 0 and player.y - g.field.hero_height(g.level) < (100 if g.level == 4 else 75) and player.x > 258 and player.x < 792:
		var left := Vector2(202, player.x - 62)
		var right := Vector2(player.x + 62, 746)
		var larger := right if player.x < 474 else left
		var smaller := left if player.x < 474 else right
		if smaller.y - smaller.x >= 98:
			combo_x = (smaller.x + smaller.y) / 2 - 49
		elif player.x < 474:
			combo_x = 648
			larger.y -= 98
		else:
			combo_x = 202
			larger.x += 98
		middle = larger
	_draw_charge(g, y, middle)
	_draw_combo(g, y, combo_x)
	g.text_at("%06d" % g.score, Rect2(730, y + 5, 163, 44), 34, CREAM, HORIZONTAL_ALIGNMENT_RIGHT, 4)
	var record := "%s  %06d" % [g.loc("最高", "Best"), g.best]
	g.text_at(record, Rect2(727, y + 46, 166, 25), 16, GOLD, HORIZONTAL_ALIGNMENT_RIGHT, 3)
	g.btn("pause", "Ⅱ", Rect2(906, y + 17, 40, 40))


func destination_text(g) -> String:
	if g.mission.target < 0 or g.mission.target >= g.WORLDS.size(): return ""
	# Keep the address on the envelope even on detours and return trips.
	return g.loc("投递目标：%s", "Destination: %s") % g.zone_name(g.mission.target)


func _draw_route(g, y: int, step: String, line: Rect2):
	var address := destination_text(g)
	if address.is_empty(): return
	if step.is_empty():
		g.text_at(address, line, 18, GOLD, HORIZONTAL_ALIGNMENT_CENTER, 4)
		return
	# Balance both parts under the meter without encroaching on the combo counter.
	var address_w: float = g.face_font.get_string_size(address, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	var step_w: float = g.face_font.get_string_size(step, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	var gap := 26.0
	var scale := minf(1.0, (line.size.x - gap) / (address_w + step_w))
	address_w = ceilf(address_w * scale)
	step_w = ceilf(step_w * scale)
	var x := roundf(line.get_center().x - (address_w + gap + step_w) * 0.5)
	var bar := Vector2(x + address_w + gap * 0.5, y + 59)
	g.text_at(address, Rect2(x, line.position.y, address_w, 28), 18, GOLD, HORIZONTAL_ALIGNMENT_CENTER, 4)
	g.draw_line(bar - Vector2(0, 8), bar + Vector2(0, 8), NAVY, 5, true)
	g.draw_line(bar - Vector2(0, 7), bar + Vector2(0, 7), CREAM, 2, true)
	g.text_at(step, Rect2(x + address_w + gap, line.position.y, step_w, 28), 17, CREAM, HORIZONTAL_ALIGNMENT_CENTER, 3)


func _draw_charge(g, y: int, slot: Vector2):
	var cx := roundf((slot.x + slot.y) * 0.5)
	var space := minf(312.0, slot.y - slot.x)
	var s := space / 312.0
	var target: int = g.quota()
	var power := clampi(g.energy(), 0, target)
	var goal: String = g.goal_text()
	var charging: bool = power < target and not g.mission.collecting and not g.mission.ready(g.level) and g.slide <= 0
	_draw_route(g, y, goal if charging else "", Rect2(cx - space / 2, y + 45, space, 28))
	if g.mission.collecting:
		g.rounded(Rect2(cx - space / 2 + 3, y + 5, space - 6, 39), NAVY, 15, GOLD, 2)
		g.text_at(goal, Rect2(cx - space / 2 + 13, y + 5, space - 26, 39), 22, GOLD)
		return
	if not charging:
		# Center the winged letter and the current action as one line above the address.
		var width := minf(space - 64, ceilf(g.face_font.get_string_size(goal, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x) + 2)
		var icon_x := roundf(cx - (width + 4) * 0.5)
		g.icon(0, Vector2(icon_x, y + 27), 63, 0.04)
		_badge(g, 4, Vector2(icon_x, y + 12), 0.5)
		g.text_at(goal, Rect2(icon_x + 35, y + 6, width, 39), 21, CREAM, HORIZONTAL_ALIGNMENT_LEFT, 4)
		return
	# The four gauge rows correspond to the four portal quotas (12, 14, 16, 18).
	var origin := Vector2(cx - 104 * s, y + 33 - 18 * s)
	var row := clampi((target - 12) >> 1, 0, 3)
	g.draw_set_transform(origin, 0, Vector2.ONE * s)
	g.draw_texture_rect_region(GAUGE, Rect2(Vector2.ZERO, Vector2(192, 36)), Rect2(0, row * 72, 384, 72))
	if power > 0:
		# Clip the lit half of the atlas along a sloping division, not mid-segment.
		var edge := 14.0 + 170.0 * power / target - 0.8
		var points := PackedVector2Array([Vector2(6, 8), Vector2(edge, 8), Vector2(edge - 3.42, 26), Vector2(6, 26)])
		var uv := PackedVector2Array()
		for p in points:
			uv.append((p + Vector2(192, row * 36)) / Vector2(384, 144))
		g.draw_colored_polygon(points, Color.WHITE, uv, GAUGE)
	g.draw_set_transform(Vector2.ZERO)
	g.icon(0, Vector2(cx - 115 * s, y + 32), 63 * s, 0.03)
	g.text_at("%d/%d" % [power, target], Rect2(cx + 91 * s, y + 13, 67 * s, 35), 21, CREAM, HORIZONTAL_ALIGNMENT_LEFT, 4)
	if g.has_platform_bonus():
		g.text_at(g.loc("双倍充能", "Double power"), Rect2(192, y + 16, 142, 27), 15, GOLD, HORIZONTAL_ALIGNMENT_CENTER, 3)


func _draw_combo(g, y: int, x: float):
	if g.fever > 0:
		g.text_at(g.loc("狂热", "Fever"), Rect2(x, y + 9, 98, 24), 17, GOLD, HORIZONTAL_ALIGNMENT_CENTER, 3)
		g.text_at("%.1fs" % g.fever, Rect2(x, y + 31, 98, 36), 23, CREAM, HORIZONTAL_ALIGNMENT_CENTER, 4)
	elif g.run_combo >= 3:
		g.text_at(g.loc("连击", "Combo"), Rect2(x, y + 9, 98, 24), 15, GOLD, HORIZONTAL_ALIGNMENT_CENTER, 3)
		g.text_at("×%d" % g.run_combo, Rect2(x, y + 31, 98, 36), 23, CREAM, HORIZONTAL_ALIGNMENT_CENTER, 4)
