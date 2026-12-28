extends SceneTree

# Exercise paths built at runtime without starting Delivery or opening a profile.
const Parallax = preload("res://game/world/CatParallax.gd")
const Clips = preload("res://game/cats/CatClips.gd")


func _initialize():
	var backdrop := Parallax.new()
	var passed = check_backdrops(backdrop) and check_atlases()
	backdrop.free()
	if passed:
		print("PASS five backdrops, 40 layers, 43 cat atlases and album posters")
	quit(0 if passed else 1)


func check_backdrops(backdrop) -> bool:
	assert(Parallax.MANIFEST.size() == 5)
	for zone in 5:
		var manifest: Dictionary = Parallax.MANIFEST[zone].data
		assert(manifest.zone == zone and manifest.layers.size() == 8, "Invalid zone %d" % zone)
		assert(backdrop.set_view(zone, 0.0), "Failed to load zone %d" % zone)
		assert(backdrop._textures.size() == 8)
		backdrop.release()
		assert(backdrop._textures.is_empty())
	return true


func check_atlases() -> bool:
	assert(Clips.CLIPS.size() == 43)
	for id in Clips.CLIPS:
		var path := Clips.PATH + "%02d.png" % id
		assert(load(path) is Texture2D, path)
	assert(load(Clips.PATH + "Posters.png") is Texture2D, "Missing album poster atlas")
	return true
