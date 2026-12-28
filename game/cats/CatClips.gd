extends RefCounted
## Loads cat animation frames and voices on demand for combat and album previews.

const CLIPS = preload("res://game/cats/ClipData.gd").DATA
# Clip filenames use the sparse two-digit IDs in ClipData. Keep the whole directory in exports.
const PATH := "res://assets/cats/"
# Five active cats plus death and preview slots. Keep only recent decodes.
const PAGE_LIMIT := 8
const PIXEL_BUDGET := 9_437_184
const VOICE_LIMIT := 16
var _pages := {}
var _drawn := {}
var _recent: Array[int] = []
var _sounds := {}
var _recent_sounds: Array[String] = []
var _pixel_cost := {}
var _pixels := 0
var _posters := {}


func faces_right(id: int) -> bool:
	return id in [1, 2, 3, 10, 22, 31, 36, 39, 40]


func has_clip(id: int) -> bool:
	return CLIPS.has(id)


func _timeline(id: int, action: String) -> Array:
	if not has_clip(id):
		return []
	# Huh's question mark is part of its gallery animation. In play the live
	# projectile is drawn by the game, so we use the same poses without it.
	if action == "strike" and not CLIPS[id].has(action):
		action = "attack"
	return CLIPS[id].get(action, [])


func length(id: int, action: String) -> float:
	var frames := _timeline(id, action)
	return 0.0 if frames.is_empty() else frames[-1][0] * 0.001


func voice(id: int, action: String) -> AudioStream:
	if action == "strike":
		action = "attack"
	if not has_clip(id) or action not in ["attack", "dead"]:
		return null
	# 00-attack already contains the original Huh recording at 160 ms.
	var file := PATH + "%02d-%s.wav" % [id, action]
	if _sounds.has(file):
		_recent_sounds.erase(file)
	else:
		if _recent_sounds.size() >= VOICE_LIMIT:
			_sounds.erase(_recent_sounds.pop_front())
		_sounds[file] = load(file)
	_recent_sounds.append(file)
	return _sounds[file]


# A CanvasItem keeps texture handles until the renderer consumes its draw list.
# Don't free any atlas referenced by this frame, even during overlapping deaths.
func finish_frame() -> void:
	while _recent.size() > PAGE_LIMIT or (_recent.size() > 6 and _pixels > PIXEL_BUDGET):
		if _drawn.has(_recent.front()): break
		var old: int = _recent.pop_front()
		_pixels -= _pixel_cost[old]
		_pixel_cost.erase(old)
		_pages.erase(old)
	_drawn.clear()


func _page(id: int) -> Array:
	_drawn[id] = true
	if _pages.has(id):
		_recent.erase(id)
		_recent.append(id)
		return _pages[id]
	var atlas: Texture2D = load(PATH + "%02d.png" % id)
	var regions: Array[AtlasTexture] = []
	for r in CLIPS[id].regions:
		var frame := AtlasTexture.new()
		frame.atlas = atlas
		frame.region = Rect2(r[0], r[1], r[2], r[3])
		frame.filter_clip = true
		regions.append(frame)
	var cost := atlas.get_width() * atlas.get_height()
	_pixels += cost
	_pixel_cost[id] = cost
	_recent.append(id)
	_pages[id] = regions
	return regions


func draw(g, id: int, action: String, seconds: float, foot: Vector2, height: float,
		flip = false, invert = false, tint = Color.WHITE) -> void:
	var frames := _timeline(id, action)
	if frames.is_empty() or height <= 0.0:
		return
	var time_ms := maxf(0.0, seconds * 1000.0)
	if action == "idle":
		time_ms = fposmod(time_ms, frames[-1][0])
	# Variable delays are common in GIFs. The end of each frame is exclusive.
	var lo := 0
	var hi := frames.size() - 1
	while lo < hi:
		var mid := (lo + hi) >> 1
		if time_ms < frames[mid][0]:
			hi = mid
		else:
			lo = mid + 1
	var row: Array = frames[lo]
	if row[1] < 0:
		return
	var tex: AtlasTexture = _page(id)[row[1]]
	var factor: float = height / CLIPS[id].height
	var offset := Vector2(-row[2] if flip else row[2], row[3]) * factor
	g.sprite(tex, foot + offset, tex.get_size() * factor, 0.0, flip, invert, tint)


# A single lightweight atlas for the stamp grid, including locked silhouettes.
func draw_poster(g, id: int, box: Rect2, tint = Color.WHITE) -> void:
	if not has_clip(id):
		return
	if not _posters.has(id):
		var r: Array = CLIPS[id].poster
		var poster := AtlasTexture.new()
		poster.atlas = load(PATH + "Posters.png")
		poster.region = Rect2(r[0], r[1], r[2], r[3])
		poster.filter_clip = true
		_posters[id] = poster
	var frame: AtlasTexture = _posters[id]
	var f := minf(box.size.x / frame.get_width(), box.size.y / frame.get_height())
	g.sprite(frame, box.get_center(), frame.get_size() * f, 0.0, false, false, tint)


# Use one fit for idle and attack to avoid zooming or jumping between frames.
func draw_preview(g, id: int, action: String, seconds: float, box: Rect2, tint = Color.WHITE) -> void:
	if not has_clip(id):
		return
	if action == "idle" and box.size.y <= 78.0:
		draw_poster(g, id, box, tint)
		return
	var bounds: Array = CLIPS[id].fit
	var f := minf(box.size.x / bounds[2], box.size.y / bounds[3])
	var foot := box.get_center() - Vector2(bounds[0], bounds[1]) * f
	draw(g, id, action, seconds, foot, f * CLIPS[id].height, false, false, tint)
