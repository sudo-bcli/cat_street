extends Node2D
## Screen-space backdrop. Call set_view() with a zone ID and an absolute camera X.
## Keep this node at the top left of the logical game viewport, behind gameplay.

# Use the same layer specifications as the source art. Preloading the JSON
# makes these dependencies visible to the exporter, even on a clean checkout.
const ROOT := "res://assets/backdrops/"
const MANIFEST = [
	preload("res://assets/backdrops/street/layers.json"),
	preload("res://assets/backdrops/sky/layers.json"),
	preload("res://assets/backdrops/orbit/layers.json"),
	preload("res://assets/backdrops/cavern/layers.json"),
	preload("res://assets/backdrops/asia/layers.json"),
]

var _zone := -1
var _camera_x := 0.0
var _textures: Array[Texture2D] = []


func _init() -> void:
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


func set_view(zone_id: int, camera_x: float) -> bool:
	if zone_id < 0 or zone_id >= MANIFEST.size() or not is_finite(camera_x):
		return false
	if zone_id == _zone and camera_x == _camera_x:
		return true
	if zone_id != _zone:
		var incoming: Array[Texture2D] = []
		for plane in MANIFEST[zone_id].data["layers"]:
			var path := ROOT.path_join(plane["file"])
			var texture := load(path) as Texture2D
			if texture == null:
				return false
			incoming.append(texture)
		_textures = incoming
		_zone = zone_id
	_camera_x = camera_x
	queue_redraw()
	return true


func _source_rect(plane: Dictionary) -> Rect2:
	# The sampler wraps across the seam within a single quad, including for negative X.
	var x := fposmod(_camera_x * float(plane["scroll"]), float(plane["repeat_width"]))
	var density := 1.0 / float(plane["scale"])
	var width := float(MANIFEST[_zone].data["width"])
	# Only the horizontal axis tiles. Keep bilinear samples off the opposite edge
	# when the panorama is scaled for the ascent through the atmosphere.
	return Rect2(x * density, 0.5, width * density, float(plane["height"]) * density - 1.0)


func _draw() -> void:
	if _zone < 0:
		return
	var world: Dictionary = MANIFEST[_zone].data
	for i in _textures.size():
		var plane: Dictionary = world["layers"][i]
		var target := Rect2(0.0, plane["y"], world["width"], plane["height"])
		# The vertical inversion in Asia and depth blur are baked into the art.
		draw_texture_rect_region(_textures[i], target, _source_rect(plane), Color.WHITE, false, false)


func release() -> void:
	_textures.clear()
	_zone = -1
	queue_redraw()
