extends RefCounted

# Independent bus gain preserves the per-clip mix and the music crossfade.
const BUSES = [&"Master", &"PostMusic", &"PostEffects"]
const KEYS = ["master", "music", "sound"]
const LEFT := 350.0
const WIDTH := 375.0
const TOP := 179.0
const GAP := 73.0
var drag := -1


func setup(g):
	for i in [1, 2]:
		if AudioServer.get_bus_index(BUSES[i]) == -1:
			AudioServer.add_bus()
			var index := AudioServer.bus_count - 1
			AudioServer.set_bus_name(index, BUSES[i])
			AudioServer.set_bus_send(index, BUSES[0])
	for player in [g.audio.music, g.audio.outgoing, g.audio.delivered_music]:
		player.bus = BUSES[1]
	for player in [g.audio.effects, g.audio.wind, g.audio.charged, g.audio.shout, g.audio.death_sound, g.audio.preview]:
		player.bus = BUSES[2]
	apply(g)


func apply(g):
	if not g.profile.data.music or g.profile.data.volume.master == 0 or g.profile.data.volume.music == 0:
		g.audio.cancel_celebration()
	for i in 3:
		var value: int = g.profile.data.volume[KEYS[i]]
		var index := AudioServer.get_bus_index(BUSES[i])
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(0.0001, value * 0.01)))
		AudioServer.set_bus_mute(index, value == 0 or (i != 0 and not g.profile.data[KEYS[i]]))


func adjust(g, i: int, value: int):
	var key: String = KEYS[i]
	value = clampi(value, 0, 100)
	# Moving a muted channel up explicitly restores it. M retains the old level.
	var unmute: bool = i != 0 and value > 0 and not g.profile.data[key]
	if value == g.profile.data.volume[key] and not unmute: return
	g.profile.data.volume[key] = value
	if unmute:
		g.profile.data[key] = true
		if i == 1:
			g.audio.muted = false
			g.audio.mix_music()
	apply(g)
	g.profile.queue_save()


func track(i: int) -> Rect2:
	return Rect2(LEFT - 15, TOP + GAP * i - 24, WIDTH + 30, 48)


func handle(g, e) -> bool:
	if g.page != "volume": return false
	if e is InputEventMouse:
		var p: Vector2 = g.get_global_transform_with_canvas().affine_inverse() * e.position
		if e is InputEventMouseButton:
			if e.button_index != MOUSE_BUTTON_LEFT: return false
			if e.pressed:
				drag = -1
				for i in 3:
					if track(i).has_point(p):
						drag = i
						break
		elif drag >= 0 and not (e.button_mask & MOUSE_BUTTON_MASK_LEFT):
			drag = -1
		if drag < 0: return false
		g.over = ""
		g.focus = "gain:" + str(drag)
		adjust(g, drag, roundi(100 * (p.x - LEFT) / WIDTH))
		if e is InputEventMouseButton and not e.pressed: drag = -1
		return true
	if not e is InputEventKey or not e.pressed: return false
	var current: String = g.over if not g.over.is_empty() else g.focus
	if not current.begins_with("gain:"): return false
	var i := current.get_slice(":", 1).to_int()
	var value: int = g.profile.data.volume[KEYS[i]]
	var amount := 1 if e.shift_pressed else 5
	match e.keycode:
		KEY_LEFT, KEY_A: value -= amount
		KEY_RIGHT, KEY_D: value += amount
		KEY_HOME: value = 0
		KEY_END: value = 100
		_: return false
	g.over = ""
	g.focus = current
	adjust(g, i, value)
	return true


func draw(g):
	var names = [g.loc("总音量", "Master volume"), g.loc("音乐", "Music"), g.loc("音效和猫叫", "Effects and voices")]
	var colors = [g.desk.RED, g.desk.BLUE, g.desk.GREEN]
	for i in 3:
		var y := TOP + GAP * i
		var value: int = g.profile.data.volume[KEYS[i]]
		var hot: bool = g.hit("gain:" + str(i), track(i))
		var enabled: bool = i == 0 or g.profile.data[KEYS[i]]
		var color: Color = colors[i] if enabled else g.desk.MUTED
		if hot:
			g.rounded(Rect2(111, y - 29, 738, 58), g.desk.PAPER, 10, g.GOLDEN, 2)
		var label: String = names[i] if enabled else names[i] + " · " + g.loc("关闭", "Off")
		g.text_at(label, Rect2(128, y - 20, 198, 40), 21, color, HORIZONTAL_ALIGNMENT_LEFT)
		g.text_at(str(value) + "%", Rect2(744, y - 20, 84, 40), 23, color, HORIZONTAL_ALIGNMENT_RIGHT)
		var x := LEFT + WIDTH * value * 0.01
		g.rounded(Rect2(LEFT, y - 5, WIDTH, 10), g.desk.RULE, 5)
		if value > 0:
			g.rounded(Rect2(LEFT, y - 5, x - LEFT, 10), color, 5)
		for j in range(1, 4):
			g.draw_circle(Vector2(LEFT + j * WIDTH / 4, y), 2, g.desk.PAPER, true, -1, true)
		g.draw_circle(Vector2(x, y), 14 if hot else 12, color, true, -1, true)
		g.draw_circle(Vector2(x, y), 8, g.desk.PAPER, true, -1, true)
		if not enabled:
			for d in [-4, 4]:
				g.draw_line(Vector2(x - 4, y - d), Vector2(x + 4, y + d), g.desk.RED, 3, true)
	g.text_at(g.loc("拖动滑杆，或用 ← → 调节", "Drag or use ← →"), Rect2(125, 362, 315, 34), 17, g.desk.MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	for i in [1, 2]:
		var k = KEYS[i]
		var name = g.loc("音乐", "Music") if i == 1 else g.loc("音效", "Effects")
		var state = g.loc("开启", "On") if g.profile.data[k] else g.loc("关闭", "Off")
		g.btn(k, name + "   " + state, Rect2(453 + (i - 1) * 195, 360, 184, 36))
