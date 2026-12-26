extends Node2D
## Screen-space backdrop. Call set_view() with a zone ID and an absolute camera X.
## Keep this node at the top left of the logical game viewport, behind gameplay.

const MANIFEST = [
	{"zone":0,"world":"street","width":960,"height":540,"baked_inversion":false,"layers":[
		{"name":"dusk","description":"晚霞与云","index":0,"file":"street/01-dusk.png","scroll":0.02,"repeat_width":960,"y":0,"height":540,"scale":1,"baked_blur":1.05},
		{"name":"hills","description":"远山","index":1,"file":"street/02-hills.png","scroll":0.07,"repeat_width":960,"y":282,"height":258,"scale":1,"baked_blur":1.55},
		{"name":"town","description":"水塔与民居","index":2,"file":"street/03-town.png","scroll":0.14,"repeat_width":1710,"y":217,"height":286,"scale":1,"baked_blur":1.05},
		{"name":"gardens","description":"树木与围栏","index":3,"file":"street/04-gardens.png","scroll":0.21,"repeat_width":1610,"y":168,"height":330,"scale":1,"baked_blur":0.78},
		{"name":"shops","description":"店铺与餐车","index":4,"file":"street/05-shops.png","scroll":0.29,"repeat_width":1600,"y":108,"height":382,"scale":0.5,"baked_blur":0.45},
		{"name":"lines","description":"电线杆","index":5,"file":"street/06-lines.png","scroll":0.38,"repeat_width":700,"y":136,"height":358,"scale":0.5,"baked_blur":0.28},
		{"name":"pickup","description":"红色皮卡","index":6,"file":"street/07-pickup.png","scroll":0.49,"repeat_width":1420,"y":365,"height":137,"scale":0.5,"baked_blur":0.16},
		{"name":"road","description":"路面与标线","index":7,"file":"street/08-road.png","scroll":1,"repeat_width":960,"y":478,"height":62,"scale":0.5,"baked_blur":0}
	]},
	{"zone":1,"world":"sky","width":960,"height":540,"baked_inversion":false,"layers":[
		{"name":"daylight","description":"天幕","index":0,"file":"sky/01-daylight.png","scroll":0.014,"repeat_width":1216,"y":0,"height":540,"scale":1,"baked_blur":0.7},
		{"name":"sunbeams","description":"高云与光束","index":1,"file":"sky/02-sunbeams.png","scroll":0.027,"repeat_width":1452,"y":0,"height":355,"scale":1,"baked_blur":0.44},
		{"name":"cirrus","description":"云海远缘","index":2,"file":"sky/03-cirrus.png","scroll":0.055,"repeat_width":1172,"y":178,"height":362,"scale":1,"baked_blur":1.04},
		{"name":"towers","description":"高积云","index":3,"file":"sky/04-towers.png","scroll":0.097,"repeat_width":1792,"y":46,"height":342,"scale":1,"baked_blur":0.58},
		{"name":"cloud-sea","description":"层云","index":4,"file":"sky/05-cloud-sea.png","scroll":0.145,"repeat_width":1248,"y":291,"height":249,"scale":1,"baked_blur":0.7},
		{"name":"rolling-bank","description":"近处云浪","index":5,"file":"sky/06-rolling-bank.png","scroll":0.218,"repeat_width":1568,"y":326,"height":214,"scale":1,"baked_blur":0.46},
		{"name":"rim-light","description":"前景云峰","index":6,"file":"sky/07-rim-light.png","scroll":0.325,"repeat_width":1860,"y":317,"height":223,"scale":0.5,"baked_blur":0.27},
		{"name":"flyby","description":"掠过的浮云","index":7,"file":"sky/08-flyby.png","scroll":0.46,"repeat_width":1492,"y":30,"height":489,"scale":0.5,"baked_blur":0.31}
	]},
	{"zone":2,"world":"orbit","width":960,"height":540,"baked_inversion":false,"layers":[
		{"name":"deep-space","description":"深空","index":0,"file":"orbit/01-deep-space.png","scroll":0.006,"repeat_width":1200,"y":0,"height":540,"scale":1,"baked_blur":0},
		{"name":"nebula","description":"星云","index":1,"file":"orbit/02-nebula.png","scroll":0.016,"repeat_width":1492,"y":0,"height":540,"scale":1,"baked_blur":0.47},
		{"name":"far-stars","description":"远星群","index":2,"file":"orbit/03-far-stars.png","scroll":0.028,"repeat_width":1181,"y":0,"height":540,"scale":1,"baked_blur":0},
		{"name":"moon","description":"弦月","index":3,"file":"orbit/04-moon.png","scroll":0.043,"repeat_width":1429,"y":0,"height":375,"scale":0.5,"baked_blur":0.28},
		{"name":"giant","description":"环形行星","index":4,"file":"orbit/05-giant.png","scroll":0.067,"repeat_width":2424,"y":0,"height":540,"scale":1,"baked_blur":0.49},
		{"name":"asteroid-field","description":"远处陨石","index":5,"file":"orbit/06-asteroid-field.png","scroll":0.117,"repeat_width":1814,"y":0,"height":540,"scale":1,"baked_blur":0.66},
		{"name":"orbit-dust","description":"星尘","index":6,"file":"orbit/07-orbit-dust.png","scroll":0.189,"repeat_width":1321,"y":0,"height":540,"scale":1,"baked_blur":0.16},
		{"name":"near-rocks","description":"近处碎石","index":7,"file":"orbit/08-near-rocks.png","scroll":0.342,"repeat_width":1972,"y":0,"height":540,"scale":0.5,"baked_blur":0.38}
	]},
	{"zone":3,"world":"cavern","width":960,"height":540,"baked_inversion":false,"layers":[
		{"name":"grotto","description":"岩洞深处","index":0,"file":"cavern/01-grotto.png","scroll":0.02,"repeat_width":1190,"y":0,"height":540,"scale":1,"baked_blur":0.96},
		{"name":"distant-arches","description":"深处岩柱","index":1,"file":"cavern/02-distant-arches.png","scroll":0.063,"repeat_width":1274,"y":0,"height":540,"scale":1,"baked_blur":1.39},
		{"name":"ledges","description":"中层矿脉","index":2,"file":"cavern/03-ledges.png","scroll":0.115,"repeat_width":1586,"y":0,"height":540,"scale":1,"baked_blur":0.78},
		{"name":"mist","description":"幽蓝薄雾","index":3,"file":"cavern/04-mist.png","scroll":0.163,"repeat_width":1398,"y":108,"height":432,"scale":1,"baked_blur":1.1},
		{"name":"vault","description":"钟乳石","index":4,"file":"cavern/05-vault.png","scroll":0.224,"repeat_width":1192,"y":0,"height":212,"scale":0.5,"baked_blur":0.32},
		{"name":"crystals","description":"水晶石簇","index":5,"file":"cavern/06-crystals.png","scroll":0.31,"repeat_width":2004,"y":0,"height":540,"scale":0.5,"baked_blur":0.37},
		{"name":"glints","description":"矿尘与碎岩","index":6,"file":"cavern/07-glints.png","scroll":0.44,"repeat_width":1336,"y":40,"height":486,"scale":0.5,"baked_blur":0.14},
		{"name":"bedrock","description":"脚下岩台","index":7,"file":"cavern/08-bedrock.png","scroll":1,"repeat_width":960,"y":442,"height":98,"scale":0.5,"baked_blur":0}
	]},
	{"zone":4,"world":"asia","width":960,"height":540,"baked_inversion":true,"layers":[
		{"name":"evening","description":"晚霞","index":0,"file":"asia/01-evening.png","scroll":0.019,"repeat_width":1136,"y":0,"height":540,"scale":1,"baked_blur":0.7},
		{"name":"peaks","description":"暮色山峦","index":1,"file":"asia/02-peaks.png","scroll":0.062,"repeat_width":1448,"y":0,"height":515,"scale":1,"baked_blur":1.13},
		{"name":"temples","description":"山城与拱桥","index":2,"file":"asia/03-temples.png","scroll":0.12,"repeat_width":1850,"y":0,"height":431,"scale":1,"baked_blur":0.67},
		{"name":"cloud-valley","description":"山间云雾","index":3,"file":"asia/04-cloud-valley.png","scroll":0.154,"repeat_width":1290,"y":0,"height":335,"scale":1,"baked_blur":1.37},
		{"name":"pavilions","description":"灯笼与楼阁","index":4,"file":"asia/05-pavilions.png","scroll":0.26,"repeat_width":2072,"y":40,"height":460,"scale":0.5,"baked_blur":0.31},
		{"name":"sakura","description":"樱花树","index":5,"file":"asia/06-sakura.png","scroll":0.339,"repeat_width":2012,"y":60,"height":480,"scale":0.5,"baked_blur":0.29},
		{"name":"balustrade","description":"石栏与松树","index":6,"file":"asia/07-balustrade.png","scroll":0.43,"repeat_width":1330,"y":61,"height":223,"scale":0.5,"baked_blur":0.25},
		{"name":"walkway","description":"石板路面","index":7,"file":"asia/08-walkway.png","scroll":1,"repeat_width":960,"y":0,"height":118,"scale":0.5,"baked_blur":0}
	]}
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
		var script_file: Script = get_script()
		var base := script_file.resource_path.get_base_dir()
		var incoming: Array[Texture2D] = []
		for plane in MANIFEST[zone_id]["layers"]:
			var path := base.path_join(plane["file"])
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
	var width := float(MANIFEST[_zone]["width"])
	# Only the horizontal axis tiles. Keep bilinear samples off the opposite edge
	# when the panorama is scaled for the ascent through the atmosphere.
	return Rect2(x * density, 0.5, width * density, float(plane["height"]) * density - 1.0)


func _draw() -> void:
	if _zone < 0:
		return
	var world: Dictionary = MANIFEST[_zone]
	for i in _textures.size():
		var plane: Dictionary = world["layers"][i]
		var target := Rect2(0.0, plane["y"], world["width"], plane["height"])
		# The vertical inversion in Asia and depth blur are baked into the art.
		draw_texture_rect_region(_textures[i], target, _source_rect(plane), Color.WHITE, false, false)


func release() -> void:
	_textures.clear()
	_zone=-1
	queue_redraw()
