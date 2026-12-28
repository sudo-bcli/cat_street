extends RefCounted
## Routes menu actions and draws the order, pause, collection and results screens.

const INK = Color("2c203e")
const BLUE = Color("285581")
const RED = Color("b43827")
const MUTED = Color("805539")
const RULE = Color("dfbd86")
const GREEN = Color("26745f")
const PAPER = Color("fffcf0")
const STAMPS = {
	"asia": ["地球是圆的", "Round Earth", "首次穿门抵达亚洲", "Take a gate to Asia."],
	"orbit": ["地球已经容不下我了", "Beyond Earth", "首次穿门抵达宇宙", "Take a gate to orbit."],
	"stomp": ["牛顿看了直摇头", "Sorry, Newton", "在亚洲连续踩败 3 只猫", "Stomp 3 cats in a row in Asia."],
	"mars": ["包邮到火星", "Free Shipping to Mars", "送一封信到宇宙", "Deliver a letter to orbit."],
	"lost": ["我的信呢？", "Where’s My Letter?", "同一单穿过 10 道门", "Cross 10 gates on one order."],
	"cats": ["猫猫在哪里？", "Cat Collector", "击败全部 43 种猫", "Defeat all 43 kinds of cats."],
	"shower": ["世界和平", "World Peace", "击碎同一场流星雨的 3 颗陨石", "Destroy all 3 meteors in one shower."],
	"refused": ["拒收", "Return to Sender", "累计 5 次被同一种猫击败", "Lose to the same cat 5 times."],
	"perfect": ["专业邮差", "Special Delivery", "无伤送达一封信", "Deliver a letter without taking damage."],
	"huh": ["Huh?", "Huh?", "最后一颗心被 Huh猫打掉", "Lose your final heart to Huh? Cat."]
}
const RESULTS = {
	"invalid_file": ["备份无效，进度不变", "Invalid backup. No progress changed."],
	"newer_version": ["存档版本较新，请升级游戏", "Newer save version. Update the game."],
	"save_failed": ["保存失败，请导出备份", "Save failed. Please export a backup."],
	"imported": ["导入完成，已备份原进度", "Imported. Previous progress backed up."],
	"exported": ["已导出备份", "Backup exported."],
	"export_failed": ["无法导出", "Export failed."],
	"restored": ["已从备份恢复", "Recovered from backup."]
}
var mixer := preload("res://game/audio/Mixer.gd").new()
var selected := -1
var elapsed := 0.0
var playing := false
var gallery_page := 0
var stamps_page := 0
var awaiting := false


func stamp_name(g, id):
	return g.loc(STAMPS[id][0], STAMPS[id][1]) if STAMPS.has(id) else id


func stop(g):
	mixer.drag = -1
	g.audio.preview.stop()
	elapsed = 0
	playing = false


func play(g, id):
	stop(g)
	selected = id
	if id < 0: return
	playing = true
	if g.audio.can_sound():
		if g.clips.has_clip(id): g.audio.preview.stream = g.clips.voice(id, "attack")
		else: g.audio.preview.stream = null
		if g.audio.preview.stream: g.audio.preview.play()


func show_killer(g):
	if g.killer >= 0: play(g, g.killer)


# Preview playback uses the UI clock and can finish while combat is paused.
func step(g, dt):
	var confirming = not g.profile.pending.is_empty()
	# The file picker can return between frames. Discard stale buttons before
	# the import confirmation replaces the save controls.
	if g.page == "save" and awaiting != confirming:
		awaiting = confirming
		g.hits.clear()
		g.focus = ""
		g.over = ""
	if not playing: return
	elapsed += dt
	var length = g.clips.length(selected, "attack") if g.clips.has_clip(selected) else 1.0
	if elapsed >= length:
		if g.mode == g.Mode.FAILED and g.page == "" and g.profile.data.loop:
			if elapsed > length + 1.1: play(g, g.killer)
		else:
			playing = false


# The same tabs open from several screens. The game mode determines where Back returns.
func back(g):
	if g.page == "save" and not g.profile.pending.is_empty():
		g.profile.cancel_import()
		return
	if g.page == "detail":
		g.go("album")
	elif g.page == "":
		if g.mode in [g.Mode.FAILED, g.Mode.DELIVERED]: g.back_home()
	elif g.mode == g.Mode.PAUSED:
		if g.page == "keys": g.pause_game()
		else: g.go("keys")
	else:
		g.go("")
		if g.mode == g.Mode.FAILED: show_killer(g)


func activate(g, a: String):
	match a:
		"orders": g.open_orders()
		"keys", "language", "volume", "album", "stamps", "save":
			if a == "album": gallery_page = 0
			if a == "stamps": stamps_page = 0
			if g.page == "save" and not g.profile.pending.is_empty(): g.profile.cancel_import()
			g.go(a)
			if a == "volume": g.focus = "gain:0"
		"back": back(g)
		"pause", "resume": g.pause_game()
		"home": g.back_home()
		"retry": g.begin_order(g.mission.target, false, g.mission.path)
		"reselect": g.open_orders()
		"older", "newer":
			stamps_page += 1 if a == "newer" else -1
			g.go("stamps")

		"replay": play(g, selected)
		"loop", "sound", "music":
			g.profile.data[a] = not g.profile.data[a]
			if a != "loop": mixer.apply(g)
			g.audio.muted = not g.profile.data.music
			g.audio.mix_music()
			if not g.profile.data.sound: g.audio.stop_combat()
			if a == "sound":
				stop(g)
				if g.mode == g.Mode.FAILED and g.page == "": show_killer(g)
			if a == "loop" and g.profile.data.loop and not playing: show_killer(g)
			g.profile.queue_save()
		"export": g.profile.export_file()
		"import":
			if g.mode == g.Mode.TITLE: g.profile.import_file()
		"restore":
			if g.mode == g.Mode.TITLE: g.profile.preview_backup()
		"replace":
			if g.mode == g.Mode.TITLE and g.profile.apply_import():
				g.choose_language()
				g.best = g.profile.data.best
				mixer.apply(g)
				g.audio.muted = not g.profile.data.music
				g.audio.mix_music()
		"prev", "next":
			gallery_page += 1 if a == "next" else -1
			g.go("album")
		_:
			if a.begins_with("deal:"):
				g.take_order(a.get_slice(":", 1).to_int())
			elif a.begins_with("cat:"):
				var id = a.get_slice(":", 1).to_int()
				if g.profile.data.ko.has(str(id)):
					g.go("detail")
					play(g, id)
			elif a.begins_with("lang:"):
				g.profile.data.language = a.get_slice(":", 1)
				g.choose_language()
				g.profile.save_now()


func rule(g, x, y, w):
	g.draw_line(Vector2(x, y), Vector2(x + w, y), RULE, 1.5)


func left(g, s, x, y, w, size = 20, c = INK):
	g.text_at(s, Rect2(x, y, w, 36), size, c, HORIZONTAL_ALIGNMENT_LEFT)


func row(g, name, val, y, x = 462, w = 341):
	left(g, name, x, y, w - 93, 17, MUTED)
	g.text_at(val, Rect2(x + w - 121, y, 121, 36), 21, INK, HORIZONTAL_ALIGNMENT_RIGHT)


func draw(g):
	g.draw_rect(Rect2(0, 0, 960, 540), Color("2516339b"))
	if g.page == "" and g.mode in [g.Mode.FAILED, g.Mode.DELIVERED]:
		result(g)
		return
	if g.page == "orders":
		orders(g)
		return
	g.paper(Rect2(70, 36, 820, 468))
	g.icon(0, Vector2(137, 97), 65, -0.10)
	if g.mode == g.Mode.PAUSED:
		left(g, g.loc("游戏暂停", "Paused"), 176, 79, 170, 27)
	else:
		left(g, "CAT STREET", 176, 79, 164, 23)
	var ts = [g.loc("键位", "Controls"), g.loc("语言", "Language"), g.loc("音量", "Volume"), g.loc("猫咪图鉴", "Cats"), g.loc("邮册", "Stamps"), g.loc("存档", "Save")]
	for i in 6:
		var name = ["keys", "language", "volume", "album", "stamps", "save"][i]
		var r = Rect2(342 + i * 86, 76, 83, 40)
		var active = (name == g.page or (g.page == "detail" and name == "album"))
		var hover = false if active else g.hit(name, r)
		if active or hover: g.rounded(r, BLUE if active else Color("f3d9a9"), 9)
		g.text_at(ts[i], r.grow(-5), 17, PAPER if active else INK)
	rule(g, 109, 133, 742)
	match g.page:
		"keys": controls(g)
		"album": album(g)
		"detail": detail(g)
		"language": language(g)
		"volume": mixer.draw(g)
		"stamps": stamps(g)
		"save": archive(g)
	rule(g, 109, 405, 742)
	g.stamp(Vector2(167, 442), 26)
	if g.page == "keys":
		left(g, g.audio.CREDITS[g.level], 210, 424, 342, 14, MUTED)
	else:
		left(g, g.loc("最高分", "Best") + "   %06d" % g.best, 212, 424, 290, 18, MUTED)
	if g.mode == g.Mode.PAUSED and g.page == "keys":
		g.btn("home", g.loc("主菜单", "Home"), Rect2(536, 422, 110, 40))
		g.btn("resume", g.loc("继续游戏", "Resume"), Rect2(660, 420, 182, 42), true)
	else:
		g.btn("back", g.loc("返回", "Back") + "   ESC", Rect2(660, 420, 182, 42), true)


func orders(g):
	var carry = g.mode == g.Mode.DELIVERED
	g.paper(Rect2(68, 24, 824, 492))
	g.icon(0, Vector2(133, 87), 70, -0.14)
	left(g, g.loc("接下一单", "Next delivery") if carry else g.loc("选择投递任务", "Choose a delivery"), 182, 67, 435, 30)
	g.text_at("CAT STREET   /   03", Rect2(629, 68, 206, 36), 15, MUTED)
	rule(g, 110, 122, 740)
	for i in 3:
		var route = g.deals[i]
		var color = [GREEN, BLUE, RED][i]
		var r = Rect2(105, 140 + i * 88, 750, 77)
		var hot = g.hit("deal:" + str(i), r)
		if g.focus == "" and g.over == "" and i == 0: hot = true
		g.rounded(r, Color("fffded") if hot else Color("fffaf0"), 11, color if hot else RULE, 3 if hot else 1)
		var y = r.position.y
		var p = Vector2(121, y + 9)
		g.draw_texture_rect(g.scenery.backgrounds[route[-1]], Rect2(p, Vector2(92, 59)), false)
		g.icon(0, p + Vector2(46, 29), 48, -0.21)
		var title = [g.loc("简单", "Easy"), g.loc("困难", "Hard"), g.loc("挑战", "Challenge")][i]
		left(g, "★".repeat(i + 1) + "  " + title, 232, y + 4, 204, 19, color)
		var via = ""
		if i == 2:
			for n in range(1, route.size() - 1):
				if route[n] in [2, 4]: via = "  ·  " + g.loc("取件", "Pickup") + " " + g.zone_name(route[n])
		left(g, g.loc("%d 跳", "%d jumps") % (route.size() - 1) + via, 443, y + 4, 244, 17, color)
		var steps = PackedStringArray()
		for id in route: steps.append(g.zone_name(id))
		left(g, "  →  ".join(steps), 232, y + 35, 463, 17)
		var call = Rect2(709, y + 16, 129, 45)
		g.rounded(call, color if hot else Color("f7e7c9"), 9)
		g.text_at(str(i + 1) + "    " + g.loc("接单", "Go"), call.grow(-6), 19, PAPER if hot else INK)
	rule(g, 110, 414, 740)
	if carry: left(g, g.loc("保留生命、累计得分与难度。", "Keep hearts, score and difficulty."), 118, 434, 490, 16, GREEN)
	else: left(g, g.loc("按 1 / 2 / 3 接单，或用方向键选择后按空格。", "Press 1, 2 or 3, or choose with arrows and Space."), 118, 434, 510, 17, MUTED)
	g.btn("back", g.loc("返回", "Back") + "   ESC", Rect2(688, 430, 154, 43))


func controls(g):
	var air = g.flying()
	var keys = [["左右移动", "Move", "A  /  D"], ["上升 / 下降", "Fly up / down", "W  /  S"] if air else ["跳跃 / 二段跳", "Double jump", "SPACE × 2"],
		["瞄准射击", "Aim and fire", g.loc("按住左键", "Mouse 1")] if air else ["下穿平台", "Drop", "S  /  ↓"], ["按住连射", "Hold to fire", "J  /  Z"],
		["键盘飞行", "Flight", "↑  /  ↓"] if air else ["瞄准射击", "Aim and fire", g.loc("按住左键", "Mouse 1")],
		["音乐开关", "Music", "M"], ["暂停 / 继续", "Pause", "P  /  ESC"], ["菜单选择", "Select", "←  →  Enter"]]
	for i in 8:
		var x = 114 + 381 * (i / 4)
		var y = 152 + i % 4 * 62
		left(g, g.loc(keys[i][0], keys[i][1]), x, y, 178, 19)
		var key = Rect2(x + 192, y, 148, 36)
		g.rounded(key, PAPER, 7, INK, 2)
		g.text_at(keys[i][2], key, 16, INK)
		if i % 4 != 3: rule(g, x, y + 48, 340)


func language(g):
	left(g, g.loc("显示语言", "Language"), 125, 157, 310, 23)
	for i in 7:
		var code = ["auto", "zh", "en", "ja", "ko", "ru", "es"][i]
		var txt = [g.loc("自动", "Auto"), "简体中文", "English", "日本語", "한국어", "Русский", "Español"][i]
		var r = Rect2(124 + 180 * (i % 4), 196 + 49 * (i / 4), 168, 40)
		g.btn("lang:" + code, ("✓   " if g.profile.data.language == code else "") + txt, r, g.profile.data.language == code)

	rule(g, 124, 298, 708)
	for i in 2:
		var k = ["music", "sound"][i]
		var name = g.loc("音乐", "Music") if i == 0 else g.loc("音效和猫叫", "Effects and voices")
		g.btn(k, name + "    " + (g.loc("开启", "On") if g.profile.data[k] else g.loc("关闭", "Off")), Rect2(124 + i * 361, 323, 345, 52))


func stamps(g):
	left(g, g.loc("成就邮册", "Stamp book") + "   %d / %d" % [g.profile.data.stamps.size(), STAMPS.size()], 121, 145, 300, 23)
	g.text_at(g.loc("成功投递", "Delivered") + "   %d     " % g.profile.data.deliveries + g.loc("最佳连击", "Top combo") + "   %d" % g.profile.data.combo, Rect2(430, 146, 399, 38), 17, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	for i in 6:
		var ix = stamps_page * 6 + i
		if ix >= STAMPS.size(): break
		var key = STAMPS.keys()[ix]
		var found = key in g.profile.data.stamps
		var x = 164 + (i % 2) * 323
		var y = 189 + (i / 2) * 68
		g.rounded(Rect2(x, y, 311, 62), PAPER, 8, RED if found else RULE, 1)
		if found: g.stamp(Vector2(x + 38, y + 31), 16)
		else: g.text_at("?", Rect2(x + 6, y, 54, 62), 25, RULE)
		var name = stamp_name(g, key)
		if not found:
			match key:
				"cats": name += "   %d / %d" % [g.profile.data.ko.size(), g.LABELS.size()]
				"refused":
					var counts = g.profile.data.killers.values()
					name += "   %d / 5" % (0 if counts.is_empty() else counts.max())
				"lost": name += "   %d / 10" % (g.mission.gates if g.mode == g.Mode.PAUSED else 0)
				"stomp": name += "   %d / 3" % (g.asia_streak if g.mode == g.Mode.PAUSED else 0)
		left(g, name, x + 66, y, 235, 17, RED if found else INK)
		left(g, g.loc(STAMPS[key][2], STAMPS[key][3]), x + 66, y + 24, 233, 14, MUTED)
	if stamps_page > 0: g.btn("older", "‹", Rect2(105, 259, 43, 54))
	else: g.btn("newer", "›", Rect2(812, 259, 43, 54))


func archive(g):
	var d = g.profile.data
	var pending = not g.profile.pending.is_empty()
	if pending: d = g.profile.pending
	left(g, g.loc("导入前确认", "Review import") if pending else g.loc("本地存档", "Local save"), 124, 150, 331, 23)
	var date = Time.get_datetime_string_from_unix_time(d.saved_at, true) + " UTC"
	g.text_at(date, Rect2(462, 150, 368, 34), 15, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	row(g, g.loc("最高分", "Best"), "%06d" % d.best, 206, 124, 314)
	row(g, g.loc("已送达", "Delivered"), d.deliveries, 253, 124, 314)
	row(g, g.loc("猫咪图鉴", "Cats"), d.ko.size(), 206, 508, 314)
	row(g, g.loc("成就邮票", "Stamps"), d.stamps.size(), 253, 508, 314)
	var msg = g.loc("仅保存在本机。换设备前请先导出。", "Local to this device. Export before switching devices.")
	if pending: msg = g.loc("原档会先备份，再用这份进度替换。", "The current save will be backed up before replacement.")
	var key = g.profile.feedback
	if RESULTS.has(key): msg = g.loc(RESULTS[key][0], RESULTS[key][1])
	g.text_at(msg, Rect2(116, 294, 728, 36), 16, RED if pending or key.ends_with("failed") else BLUE)
	if pending:
		g.btn("replace", g.loc("备份并替换", "Back up and replace"), Rect2(315, 342, 330, 44), true)
	elif g.mode == g.Mode.TITLE:
		g.btn("export", g.loc("导出备份", "Export"), Rect2(126, 342, 218, 44), true)
		g.btn("import", g.loc("导入存档", "Import"), Rect2(366, 342, 218, 44))
		if FileAccess.file_exists(g.profile.folder + g.profile.BEFORE_IMPORT):
			g.btn("restore", g.loc("恢复上份备份", "Restore previous"), Rect2(606, 342, 218, 44))
	else:
		g.btn("export", g.loc("导出备份", "Export"), Rect2(322, 342, 316, 44), true)


func album(g):
	var ids = g.LABELS.keys()
	ids.sort()
	var count = 0
	for id in ids:
		if str(id) in g.profile.data.ko: count += 1
	left(g, g.loc("已击败", "Defeated") + "   %d / %d" % [count, ids.size()], 118, 144, 270, 18)
	left(g, g.loc("点击已击败的猫咪，重播攻击和音效", "Select a defeated cat to replay its attack."), 375, 144, 426, 15, MUTED)
	for i in range(gallery_page * 8, mini(gallery_page * 8 + 8, ids.size())):
		var id = ids[i]
		var known = str(id) in g.profile.data.ko
		var r = Rect2(156 + (i % 4) * 164, 189 + (i % 8 / 4) * 102, 151, 95)
		var hot = known and g.hit("cat:" + str(id), r)
		g.rounded(r, PAPER if known else Color("edddbc"), 6, RED if hot else RULE, 3 if hot else 1)
		var foot = r.get_center() + Vector2(0, 18)
		if known:
			pose(g, id, foot, 56, false)
			g.text_at(g.cat_name(id), Rect2(r.position + Vector2(5, 67), Vector2(141, 23)), 15, INK)
		else:
			g.clips.draw_preview(g, id, "idle", 0, Rect2(r.position + Vector2(9, 9), Vector2(133, 75)), Color(0, 0, 0, 0.22))
			g.text_at("?", r, 30, PAPER, HORIZONTAL_ALIGNMENT_CENTER, 3)
			g.text_at("%02d" % id, Rect2(r.position + Vector2(4, 3), Vector2(28, 22)), 13, MUTED)
	if gallery_page > 0: g.btn("prev", "‹", Rect2(98, 249, 43, 54))
	if (gallery_page + 1) * 8 < ids.size(): g.btn("next", "›", Rect2(818, 249, 43, 54))


func pose(g, id, p, h, animate):
	var active = animate and playing and elapsed < g.clips.length(id, "attack")
	var r = Rect2(p - Vector2(68, 55), Vector2(136, 56))
	if h > 110: r = Rect2(143, 166, 298, 202)
	elif h > 74: r = Rect2(186, 178, 187, 135)
	g.clips.draw_preview(g, id, "attack" if active else "idle", elapsed if active else g.ui_time, r)


func detail(g):
	g.rounded(Rect2(132, 157, 320, 222), PAPER, 12, RULE, 2)
	pose(g, selected, Vector2(292, 340), 138, true)
	left(g, g.cat_name(selected), 486, 168, 333, 30)
	row(g, g.loc("击败次数", "Defeated"), g.profile.data.ko[str(selected)], 230, 486, 311)
	g.btn("replay", g.loc("重播攻击", "Replay attack"), Rect2(486, 304, 303, 52), true)


func result(g):
	var win = g.mode == g.Mode.DELIVERED
	var m = g.mission
	g.paper(Rect2(118, 45, 724, 450))
	var headline = g.loc("投递成功", "Delivered!") if win else g.loc("投递结束", "Delivery over")
	if g.killer == -2 and not win: headline = g.loc("投递结束：你被陨石击中了", "Hit by a meteor")
	if not win and g.killer >= 0:
		var template = g.loc("投递结束：你被%s击败了", "Defeated by %s").split("%s")
		var line = [template[0], g.cat_name(g.killer), template[1]]
		var size = 29
		while g.face_font.get_string_size("".join(line), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > 540 and size > 16: size -= 1
		var x = 163
		for i in 3:
			if line[i] == "": continue
			var w = ceili(g.face_font.get_string_size(line[i], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x)
			left(g, line[i], x, 86, w + 3, size, RED if i == 1 else INK)
			x += w + 2
	else: left(g, headline, 168, 86, 525, 29, GREEN if win else RED)
	g.icon(0, Vector2(754, 102), 77, -0.17)
	rule(g, 157, 139, 646)
	# Perforated photo stamp. The background is static and the subject remains live.
	g.rounded(Rect2(172, 165, 221, 203), Color("d6bb8f"), 4)
	g.rounded(Rect2(169, 162, 221, 203), PAPER, 4)
	for i in 17:
		for y in [162, 365]: g.draw_circle(Vector2(178 + 12.5 * i, y), 3.0, g.CREAM)
	g.draw_texture_rect(g.scenery.backgrounds[g.level], Rect2(182, 174, 195, 143), false)
	if win:
		g.field.draw_courier(g.field.hero_frame(g.level), Vector2(277, 294), 93)
		g.stamp(Vector2(365, 323), 32, GREEN)
	elif g.killer >= 0:
		pose(g, g.killer, Vector2(279, 294), 88, true)
	elif g.killer == -2:
		g.draw_line(Vector2(341, 184), Vector2(274, 246), Color("ff9c32"), 29, true)
		g.draw_circle(Vector2(274, 246), 33, Color("ed5229"), true, -1, true)
		g.draw_circle(Vector2(274, 246), 26, INK, true, -1, true)
		g.draw_circle(Vector2(263, 237), 9, MUTED)
		g.draw_circle(Vector2(281, 258), 6, MUTED)
	else: g.field.draw_courier(3, Vector2(279, 294), 85)
	g.text_at(g.zone_name(g.level), Rect2(172, 317, 210, 42), 19, BLUE)
	left(g, g.loc("本局得分", "Score"), 433, 146, 180, 16, MUTED)
	left(g, "%06d" % g.score, 430, 184, 188, 37, INK)
	left(g, g.loc("新纪录", "New best") if g.score > g.runs_best else g.loc("最高", "Best"), 642, 146, 163, 16, MUTED)
	left(g, "%06d" % g.best, 642, 184, 165, 26, RED)
	rule(g, 433, 232, 366)
	if win:
		left(g, g.zone_name(m.origin) + "  →  " + g.zone_name(m.target), 433, 238, 362, 20, BLUE)
		row(g, g.loc("本单用时", "Time"), "%.1f s" % m.time, 278, 433, 355)
		row(g, g.loc("送达单数 / 最佳连击", "Delivered / combo"), "%d / %d" % [m.delivered, m.best_chain], 316, 433, 355)
		var awards = [g.loc("送达", "Sent")]
		if "perfect" in m.seals: awards.append(g.loc("无伤", "Flawless"))
		if "first" in m.seals: awards.append(g.loc("一次投中", "First try"))
		if not g.fresh_stamps.is_empty(): awards.append("★ " + stamp_name(g, g.fresh_stamps[-1]))
		g.text_at("   ·   ".join(awards), Rect2(425, 353, 373, 27), 16, GREEN)
	else:
		row(g, g.loc("投递路程", "Distance"), "%d m" % int(g.travel / 30), 236, 433, 355)
		row(g, g.loc("穿门 / 已送达", "Gates / delivered"), "%d / %d" % [g.stage, m.delivered], 274, 433, 355)
	rule(g, 157, 385, 646)
	if win:
		g.btn("orders", g.loc("继续接单", "Next delivery") + "   ENTER", Rect2(549, 408, 244, 48), true)
		g.btn("home", g.loc("收工", "Finish shift"), Rect2(167, 410, 160, 44))
		g.btn("stamps", g.loc("成就邮册", "Stamps"), Rect2(341, 410, 160, 44))
	else:
		g.btn("retry", g.loc("再来一次", "Retry") + "   ENTER", Rect2(549, 408, 244, 48), true)
		g.btn("home", g.loc("主菜单", "Home"), Rect2(157, 410, 111, 44))
		g.btn("reselect", g.loc("换一单", "New route"), Rect2(278, 410, 130, 44))
		g.btn("album", g.loc("猫咪图鉴", "Cats"), Rect2(418, 410, 121, 44))
		if g.killer >= 0:
			g.btn("replay", g.loc("重播", "Replay"), Rect2(432, 322, 104, 40))
			g.btn("loop", (g.loc("循环", "Loop") + " " + ("✓" if g.profile.data.loop else "–")), Rect2(545, 322, 121, 40))
			g.btn("sound", g.loc("静音", "Mute") if g.profile.data.sound else g.loc("开启声音", "Unmute"), Rect2(675, 322, 116, 40))
