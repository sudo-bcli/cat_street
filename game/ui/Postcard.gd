extends Node2D
## Provides the shared 960 x 540 canvas, localization and input handling for Delivery.

const BLUE := Color("2b5782")
const BROWN := Color("815435")
const RUBY := Color("b23428")
const NAVY := Color("2d203e")
const CREAM := Color("fff4d7")
const HAIR := Color("e2c28b")
const LABELS = preload("res://game/cats/Roster.gd").LABELS
const WORLDS = [["街头", "Street"], ["天空", "Sky"], ["宇宙", "Orbit"], ["洞穴", "Cavern"], ["亚洲", "Asia"]]
const LANGS = ["zh", "en", "ja", "ko", "ru", "es"]
const WORDS = preload("res://game/ui/Words.gd").MESSAGES
var locale_index := 1
var zh := false
var face_font: Font = preload("res://assets/fonts/PostDisplay.ttf")
var hits := {}
var focus := ""
var over := ""
var page := ""
var ui_time := 0.0
var profile := preload("res://game/save/Profile.gd").new()
var clips := preload("res://game/cats/CatClips.gd").new()
var front := preload("res://game/ui/Front.gd").new()
var desk := preload("res://game/ui/Desk.gd").new()


func setup_desk():
	face_font.fallbacks = [preload("res://assets/fonts/Korean.ttf")]
	add_child(profile)
	profile.startup()
	choose_language()


func choose_language():
	var lang = profile.data.language
	if lang == "auto":
		var langs = [OS.get_locale()]
		if OS.has_feature("web"):
			var browser = JavaScriptBridge.eval("JSON.stringify(navigator.languages || [navigator.language])")
			var preferences = JSON.parse_string(str(browser))
			if preferences is Array: langs = preferences
		for tag in langs:
			var code = str(tag).to_lower().left(2)
			if code in LANGS:
				lang = code
				break
	locale_index = LANGS.find(lang) if lang in LANGS else 1
	zh = locale_index == 0


func loc(c, e) -> String:
	if zh: return c
	if locale_index >= 2 and WORDS.has(e): return WORDS[e][locale_index - 2]
	return e


func zone_name(id: int) -> String:
	return loc(WORLDS[id][0], WORLDS[id][1])


func cat_name(id: int) -> String:
	return LABELS[id][locale_index] if LABELS.has(id) else "?"


func rounded(r: Rect2, color: Color, radius: int, border = Color.TRANSPARENT, width = 0):
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)
	style.corner_detail = 7
	draw_style_box(style, r)


func paper(r: Rect2):
	rounded(Rect2(r.position + Vector2(4, 9), r.size), Color("20152cb0"), 16)
	rounded(r, CREAM, 16, NAVY, 5)
	var count = floori((r.size.x - 18) / 29.0)
	var advance = (r.size.x - 26) / count
	for j in count:
		for dy in [12, r.size.y - 22]:
			var p = r.position + Vector2(12 + j * advance, dy)
			draw_colored_polygon(PackedVector2Array([p + Vector2(7, 0), p + Vector2(23, 0), p + Vector2(16, 10), p + Vector2(0, 10)]),
				Color("e34b36") if j % 2 == 0 else Color("2a6a95"))


func text_at(s, r: Rect2, size: int, color: Color, align = HORIZONTAL_ALIGNMENT_CENTER, outline = 0):
	var txt = str(s)
	var w = face_font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	if w > r.size.x and r.size.x > 1:
		size = maxi(10, floori(size * r.size.x / w))
	var baseline = r.get_center().y + (face_font.get_ascent(size) - face_font.get_descent(size)) * 0.5
	var p = Vector2(r.position.x, roundf(baseline))
	if outline > 0: draw_string_outline(face_font, p, txt, align, r.size.x, size, outline, NAVY)
	draw_string(face_font, p, txt, align, r.size.x, size, color)


# Drawing builds the hit map in keyboard navigation order. The first registered
# action is the default when neither the mouse nor the keyboard has focus.
func hit(action: String, r: Rect2) -> bool:
	hits[action] = r
	return action == (over if not over.is_empty() else focus)


func btn(action: String, s: String, r: Rect2, primary = false):
	var hot = hit(action, r)
	if primary:
		rounded(Rect2(r.position + Vector2(0, 4), r.size), Color("7d2639"), 13)
		rounded(r, Color("eb5135") if not hot else Color("ff7041"), 13, Color("862939"), 3)
		draw_line(r.position + Vector2(12, 5), r.position + Vector2(r.size.x - 12, 5), Color("ffb06d"), 2)
	else:
		rounded(r, BLUE if hot else Color("fffbef"), 9, BLUE if hot else Color("dbb985"), 2)
	if hot: rounded(r.grow(3), Color.TRANSPARENT, 14, GOLDEN, 2)
	text_at(s, r.grow_individual(-6, 0, -6, 0), 21 if primary else 17, Color.WHITE if primary or hot else NAVY)

const GOLDEN := Color("f0a524")


func stamp(p: Vector2, radius: float, color = Color("c73929")):
	draw_arc(p, radius, 0, TAU, 60, color, 2, true)
	draw_arc(p, radius - 4, 0, TAU, 60, color, 1, true)
	draw_circle(p + Vector2(0, 0.18) * radius, radius * 0.29, color, true, -1, true)
	for j in 4:
		var a = -2.92 + j * 0.91
		draw_circle(p + Vector2(cos(a), sin(a)) * radius * 0.5, radius * 0.14, color, true, -1, true)
	for j in 3:
		var prev = p + Vector2(-radius * 2.05, j * 5.0)
		for i in 22:
			var q = p + Vector2(-radius * 2.05 + i * radius * 0.06, j * 5.0 + sin(i * 0.25) * 2.5)
			draw_line(prev, q, color, 1.4, true)
			prev = q


func go(next: String):
	page = next
	hits.clear()
	over = ""
	focus = ""
	desk.stop(self)
	queue_redraw()


func point_action(point: Vector2) -> String:
	for k in hits:
		if hits[k].has_point(point): return k
	return ""


func nav(e) -> String:
	if e is InputEventMouseMotion:
		over = point_action(get_local_mouse_position())
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		return point_action(get_local_mouse_position())
	elif e is InputEventKey and e.pressed and not e.echo:
		var keys = hits.keys()
		if keys.is_empty(): return ""
		var idx = keys.find(over if over in hits else focus)
		match e.keycode:
			KEY_TAB, KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN, KEY_A, KEY_D, KEY_W, KEY_S:
				var forward = not (e.keycode in [KEY_LEFT, KEY_UP, KEY_A, KEY_W] or e.shift_pressed)
				over = ""
				if idx < 0: idx = 0
				focus = keys[posmod(idx + (1 if forward else -1), keys.size())]
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				return keys[0] if idx < 0 else keys[idx]
	return ""
