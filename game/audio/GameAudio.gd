extends Node
## Owns playback for one game session. Mixer controls the buses independently
## so volume changes never interrupt a crossfade or restart the music.

const TRACKS = [
	preload("res://assets/audio/music/MidnightCruiser.mp3"),
	preload("res://assets/audio/music/OnceMore.wav"),
	preload("res://assets/audio/music/orbit.wav"),
	preload("res://assets/audio/music/AncientCaverns.ogg"),
	preload("res://assets/audio/music/Festival.mp3")]
# Full-loop loudness in zone order: -13.0, -12.2, -21.5, -13.6, -12.7 LUFS.
# Align to -17 LUFS before the gameplay mix. Leave extra room for Sky's dense intro.
const TRACK_TRIM_DB = [-4.0, -6.0, 4.5, -3.4, -4.3]
const CREDITS = [
	"Midnight Cruiser / Zane Little Music / CC0",
	"Once More [Metal] / nene / CC0",
	"Orbit / Cat Street",
	"Ancient caverns / congusbongus / CC0",
	"ASIA  /  Alex-Productions  /  CC BY 3.0"]

var _game
var music := AudioStreamPlayer.new()
var outgoing := AudioStreamPlayer.new()
var delivered_music := AudioStreamPlayer.new()
var muted := false
var mixing := false
var celebration_age := -1.0

var wind := AudioStreamPlayer.new()
var charged := AudioStreamPlayer.new()
var effects := AudioStreamPlayer.new()
var shout := AudioStreamPlayer.new()
var death_sound := AudioStreamPlayer.new()
var preview := AudioStreamPlayer.new()
var last_call := {}
var next_call := -1.0


func setup(game):
	_game = game
	muted = not _game.profile.data.music
	for ch in [shout, death_sound, preview]:
		add_child(ch)
		ch.volume_db = -4
	for player in [music, outgoing, charged, effects, wind, delivered_music]:
		add_child(player)
	delivered_music.stream = preload("res://assets/audio/music/Delivered.wav")
	delivered_music.volume_db = -0.5
	wind.stream = preload("res://assets/audio/sfx/flight.wav")
	charged.stream = preload("res://assets/audio/sfx/charged.wav")
	effects.volume_db = -4
	_game.desk.mixer.setup(_game)
	start_music(0, false)


func cancel_celebration():
	if celebration_age < 0: return
	delivered_music.stop()
	celebration_age = -1.0
	mix_music()


func celebrate_delivery():
	if muted or _game.profile.data.volume.master == 0 or _game.profile.data.volume.music == 0: return
	celebration_age = 0.0
	if DisplayServer.get_name() != "headless": delivered_music.play()


func update_celebration(dt):
	if celebration_age < 0: return
	celebration_age += dt
	if celebration_age >= delivered_music.stream.get_length():
		celebration_age = -1.0
	mix_music()


func start_music(zone, fade):
	cancel_celebration()
	mixing = fade and music.stream != null
	if mixing:
		var old = outgoing
		outgoing = music
		music = old
	else:
		outgoing.stop()
	music.stream = TRACKS[zone]
	mix_music()
	if DisplayServer.get_name() != "headless": music.play()


func track_gain_db(player, gain):
	# The two players swap roles at every portal. Follow the stream, not the level.
	var i = TRACKS.find(player.stream)
	if gain <= 0.00001 or i < 0: return -100.0
	return linear_to_db(gain) + TRACK_TRIM_DB[i]


# Equal-power fades follow the crossing clock. Pausing freezes both players
# at the same point in the transition, including the longer trip through Asia.
func mix_music():
	var gain = 0.0 if muted else 0.48
	if celebration_age >= 0:
		# Let the existing track keep its place under the short delivery cadence.
		var duck = smoothstep(0.0, 0.055, celebration_age) * (1.0 - smoothstep(0.96, 1.84, celebration_age))
		gain *= db_to_linear(-12.0 * duck)
	if _game.charge_age >= 0 and _game.charge_age < 1.15:
		gain *= lerpf(0.48, 1.0, smoothstep(0.44, 1.15, _game.charge_age))
	var angle = smoothstep(0.0, 1.0, 1.0 - _game.slide / _game.duration) * PI / 2 if mixing else PI / 2
	music.volume_db = track_gain_db(music, gain * sin(angle))
	outgoing.volume_db = track_gain_db(outgoing, gain * cos(angle))
	if mixing and _game.slide <= 0:
		outgoing.stop()
		mixing = false


# Menu previews still play while the rest of the world is paused.
func pause_audio(paused):
	for player in [music, outgoing, wind, charged, effects, shout, death_sound, delivered_music]:
		player.stream_paused = paused


func stop_combat():
	for player in [wind, charged, effects, shout, death_sound]: player.stop()


func can_sound():
	return _game.profile.data.sound and DisplayServer.get_name() != "headless"


# Short gameplay chirps are synthesized at 22.05 kHz in signed 16-bit mono.
func _wave(data):
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	wav.data = data
	return wav


func fx(start, finish):
	if not can_sound(): return
	var data = PackedByteArray()
	data.resize(6174)
	for i in 3087:
		var u = i / 22050.0
		data.encode_s16(i * 2, int(4600 * sin(TAU * u * lerpf(start, finish, u / 0.28)) * (1 - u / 0.14)))
	effects.stream = _wave(data)
	effects.play()


func play_defeat(kind):
	if can_sound():
		death_sound.stream = _game.clips.voice(kind, "dead")
		death_sound.play()


func play_attack(kind):
	# Keep the current call intelligible in a crowded wave. Do not queue late voices.
	if not can_sound() or shout.playing or _game.t < next_call or _game.t < last_call.get(kind, -1): return
	next_call = _game.t + 0.21
	last_call[kind] = _game.t + 1.4
	if _game.clips.has_clip(kind):
		shout.stream = _game.clips.voice(kind, "attack")
		shout.play()
		# The praise follows the two-paw tap at 1.10 s. Let both syllables finish.
		if kind == _game.DAKAIMEN:
			next_call = _game.t + _game.clips.length(kind, "attack")
