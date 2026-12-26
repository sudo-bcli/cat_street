extends "res://Asset/Post/Postcard.gd"

const MAP = preload("res://Asset/Cast.png")
const ITEMS = preload("res://Asset/Items.png")
const ABOVE = preload("res://Asset/Above.png")
const BELOW = preload("res://Asset/Below.png")
const HUH = 0
const NYAN = 1
const MAXWELL = 3
const MILK = 9
const ALIEN = 10
const SPIN = 11
const TRIO = 12
const KEYS = 13
const BANANA = 14
const COUGH = 15
const JAM = 16
const HISS = 17
const WINGS = 18
const SMUDGE = 19
const DAKAIMEN = 22
const EXTRA = preload("res://Asset/Encore.png")

const CATS_A = preload("res://Asset/CatsA.png")
const CATS_B = preload("res://Asset/CatsB.png")
const UNIFORMS = preload("res://Asset/Uniforms.png")
# Stable IDs from the approved v9 spreadsheet, in zone ID order.
const CAST = [
	[0,2,6,7,9,13,19,30,39,48],
	[1,4,18,24,27,29,33,38,42,43,46],
	[10,3,1,11,18,24,29,33,34,37,40,46,47],
	[15,6,8,9,11,14,16,17,31,36,46],
	[21,4,5,12,16,17,20,22,23,37,43,44,45]]
const ROUTE = preload("res://Asset/Post/Route.gd")
var deals := []
var attacks := preload("res://Asset/Post/Attacks.gd").new()
var terrain := preload("res://Asset/Post/Terrain.gd").new()
var asia_streak := 0
var source_id := -1
var fresh_stamps := []

var mission := preload("res://Asset/Post/Route.gd").new()
var run_combo := 0
var fever := 0.0
var killer := -1
var shift_best := 0
var runs_best := 0
var retirements := []
var shout := AudioStreamPlayer.new()
var death_sound := AudioStreamPlayer.new()
var preview := AudioStreamPlayer.new()
var scenes := []
var toast := ""
var toast_time := 0.0
var last_call := {}
var hold_fire := false
var bag = []
var previous_kind = -1

# Draw without replacement. The first visitor introduces the layer.
func draw_kind():
	if bag.is_empty():
		bag = CAST[level].duplicate()
		if serial==0:
			previous_kind = bag.pop_front()
			bag.shuffle()
			return previous_kind
		bag.shuffle()
		if bag.back()==previous_kind: bag.push_front(bag.pop_back())
	previous_kind = bag.pop_back()
	return previous_kind

const FLIGHT = 2.15
const ROCK_TRAVEL := 940.0
var cloud_edge := ShaderMaterial.new()
const Depth = preload("res://Asset/Depth.gd")
var arrows = []
var beam
var duration = FLIGHT
const SPAWN_INTERVAL_SCALE = [1.0, 0.90, 0.82, 0.90, 0.82]
const ZONES = ["STREET","SKY","ORBIT","CAVERN","ASIA"]
const INK = Color("201937")
const PAPER = Color("fff2cd")
const GOLD = Color("ffca43")
const RED = Color("ed485c")
const CUT = [
	Rect2(10,40,300,252),Rect2(330,40,290,252),Rect2(640,40,282,252),Rect2(940,40,310,252),
	Rect2(20,9,280,327),Rect2(334,9,280,327),Rect2(643,9,280,327),Rect2(954,9,280,327),
	Rect2(16,635,287,298),Rect2(329,635,287,298),Rect2(640,633,288,300),Rect2(950,635,288,298),
	Rect2(30,948,279,288),Rect2(332,948,285,288),Rect2(633,940,290,296),Rect2(934,948,315,288),
	Rect2(13,365,290,243),Rect2(321,365,300,243),Rect2(635,365,295,243),Rect2(946,365,305,243),
	Rect2(18,630,271,307),Rect2(337,630,265,307),Rect2(645,630,273,307),Rect2(960,630,270,307),
	Rect2(5,30,308,288),Rect2(316,30,309,288),Rect2(627,30,310,288),Rect2(937,30,317,288),
	Rect2(5,326,308,303),Rect2(316,326,309,303),Rect2(627,326,310,303),Rect2(937,326,317,303),
	Rect2(5,660,308,247),Rect2(316,660,309,247),Rect2(627,660,310,247),Rect2(937,660,317,247),
	Rect2(5,948,308,290),Rect2(316,948,309,290),Rect2(627,948,310,290),Rect2(937,948,317,290),
	Rect2(3,40,310,282),Rect2(314,40,313,282),Rect2(627,40,315,282),Rect2(942,40,312,282),
	Rect2(3,349,310,270),Rect2(314,349,313,270),Rect2(627,349,315,270),Rect2(942,349,312,270),
	Rect2(3,648,310,256),Rect2(314,648,313,256),Rect2(627,648,315,256),Rect2(942,648,312,256),
	Rect2(3,952,310,290),Rect2(314,952,313,290),Rect2(627,952,315,290),Rect2(942,952,312,290),
	Rect2(1,55,315,249),Rect2(325,55,295,249),Rect2(626,55,302,249),Rect2(929,55,324,249),
	Rect2(1,337,315,278),Rect2(325,337,295,278),Rect2(626,337,302,278),Rect2(929,337,324,278),
	Rect2(1,639,315,268),Rect2(325,639,295,268),Rect2(626,639,302,268),Rect2(929,639,324,268),
	Rect2(1,933,315,299),Rect2(325,933,295,299),Rect2(626,933,302,299),Rect2(929,933,324,299)]
const ICONS = [
	Rect2(8,108,406,266),Rect2(474,40,298,380),Rect2(837,95,410,284),
	Rect2(0,418,419,448),Rect2(423,450,403,378),Rect2(832,505,420,264),
	Rect2(0,955,416,178),Rect2(425,955,399,210),Rect2(827,955,427,179)]
var previous_zone = 0
var departure = Vector2.ZERO
var backgrounds = []
var icons = []

var pos := Vector2(45,492)
var speed := Vector2.ZERO
var face := 1
var floor_time := 0.1
var buffer := 0.0
var shield := 0.0
var hp := 5
var level := 0
var kills := 0
var score := 0
var best := 0
var chain := 0
var mode := 0
var t := 0.0
var mobs := []
var pops := []
var music := AudioStreamPlayer.new()
var muted := false
var frames := []
const TRACKS = [
	preload("res://Asset/Audio/Music/MidnightCruiser.mp3"),
	preload("res://Asset/Audio/Music/OnceMore.wav"),
	preload("res://Asset/Audio/orbit.wav"),
	preload("res://Asset/Audio/Music/AncientCaverns.ogg"),
	preload("res://Asset/Audio/Music/Festival.mp3")]
# Full-loop loudness in zone order: -13.0, -12.2, -21.5, -13.6, -12.7 LUFS.
# Align to -17 LUFS before the gameplay mix. Leave extra room for Sky's dense intro.
const TRACK_TRIM_DB = [-4.0, -6.0, 4.5, -3.4, -4.3]
const CREDITS = [
	"Midnight Cruiser / Zane Little Music / CC0",
	"Once More [Metal] / nene / CC0",
	"Orbit / Cat Street",
	"Ancient caverns / congusbongus / CC0",
	"ASIA  /  Alex-Productions  /  CC BY 3.0"]


var outgoing := AudioStreamPlayer.new()
var delivered_music := AudioStreamPlayer.new()
var celebration_age := -1.0
var wind := AudioStreamPlayer.new()
var charged := AudioStreamPlayer.new()
var charge_age := -1.0
var mixing := false
var next_call := -1.0

func setup_audio():
	for ch in [shout,death_sound,preview]:
		add_child(ch)
		ch.volume_db = -4


	for player in [music,outgoing,charged,effects,wind,delivered_music]: add_child(player)
	delivered_music.stream = preload("res://Asset/Audio/Music/Delivered.wav")
	delivered_music.volume_db = -0.5
	wind.stream = preload("res://Asset/Audio/flight.wav")
	charged.stream = preload("res://Asset/Audio/charged.wav")
	effects.volume_db = -4
	desk.mixer.setup(self)
	start_music(0,false)

func cancel_celebration():
	if celebration_age<0: return
	delivered_music.stop()
	celebration_age = -1.0
	mix_music()

func celebrate_delivery():
	if muted or profile.data.volume.master==0 or profile.data.volume.music==0: return
	celebration_age = 0.0
	if DisplayServer.get_name()!="headless": delivered_music.play()

func update_celebration(dt):
	if celebration_age<0: return
	celebration_age += dt
	if celebration_age>=delivered_music.stream.get_length():
		celebration_age = -1.0
	mix_music()

func start_music(zone,fade):
	cancel_celebration()
	mixing = fade and music.stream!=null
	if mixing:
		var old = outgoing
		outgoing = music
		music = old
	else:
		outgoing.stop()
	music.stream = TRACKS[zone]
	mix_music()
	if DisplayServer.get_name()!="headless": music.play()

func track_gain_db(player, gain):
	# The two players swap roles at every portal. Follow the stream, not the level.
	var i = TRACKS.find(player.stream)
	if gain<=0.00001 or i<0: return -100.0
	return linear_to_db(gain) + TRACK_TRIM_DB[i]

func mix_music():
	var gain = 0.0 if muted else 0.48
	if celebration_age>=0:
		# Let the existing track keep its place under the short delivery cadence.
		var duck = smoothstep(0.0,0.055,celebration_age)*(1.0-smoothstep(0.96,1.84,celebration_age))
		gain *= db_to_linear(-12.0*duck)
	if charge_age>=0 and charge_age<1.15:
		gain *= lerpf(0.48,1.0,smoothstep(0.44,1.15,charge_age))
	var angle = smoothstep(0.0,1.0,1.0-slide/duration)*PI/2 if mixing else PI/2
	music.volume_db = track_gain_db(music,gain*sin(angle))
	outgoing.volume_db = track_gain_db(outgoing,gain*cos(angle))
	if mixing and slide<=0:
		outgoing.stop()
		mixing = false

func region(sheet,rect):
	var tex = AtlasTexture.new()
	tex.atlas = sheet
	tex.region = rect
	tex.filter_clip = true
	return tex

func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for i in CUT.size():
		var sheet = EXTRA if i in [4,5,6,7] or i>=16 else MAP
		if i>=56: sheet = UNIFORMS
		elif i>=40: sheet = CATS_B
		elif i>=24: sheet = CATS_A
		frames.append(region(sheet,CUT[i]))
	beam = Depth.beam_texture()
	for x in [10,322]: arrows.append(region(EXTRA,Rect2(x,976,300,249)))
	for rect in ICONS: icons.append(region(ITEMS,rect))
	backgrounds.append(preload("res://Asset/StreetTown.png"))
	for i in range(1, 6):
		backgrounds.append(region(ABOVE if i<3 else BELOW,Rect2(0,[1,557,1116,558,1115,1][i],941,[541,555,554,482,461,553][i])))
	setup_desk()
	best = profile.data.best
	muted = not profile.data.music
	setup_audio()
	var fade := Shader.new()
	fade.code = """
shader_type canvas_item;
uniform float edge;
varying float screen_y;
void vertex() {
    screen_y = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).y;
}
void fragment() {
    float wave = 16.0 * sin(SCREEN_UV.x * 8.0) + 9.0 * sin(SCREEN_UV.x * 19.0);
    COLOR.a *= 1.0 - smoothstep(edge-154.0, edge+154.0, screen_y + wave);
}
"""
	cloud_edge.shader = fade
	for zone in 5:
		var scenery = preload("res://Asset/Post/Backdrop/CatParallax.gd").new()
		scenery.z_index = -6 + zone
		scenery.visible = false
		add_child(scenery)
		scenes.append(scenery)
	arrive()
	update_scenery()

func update_scenery():
	# Keep only the current panorama and its neighbor during crossings.
	var u = smoothstep(0.0,1.0,1.0-slide/duration)
	var altitude = u if last_dir==1 else 1.0-u
	if slide>0 and 1 in [previous_zone,level]:
		cloud_edge.set_shader_parameter("edge",lerpf(-182,722,altitude))
	for i in 5:
		var scenery=scenes[i]
		var show=i==level or (slide>0 and i==previous_zone)
		if not show:
			if scenery.visible:
				scenery.visible=false
				scenery.release()
			continue
		scenery.visible=true
		scenery.set_view(i,camera_x)
		scenery.material = null
		scenery.scale.y = 1.0
		scenery.position.y = 0.0
		if slide<=0: continue
		if 4 in [previous_zone,level]:
			# Match the exact offset of the floor under the feathered ends of the core.
			var v=1.0-slide/duration if level==4 else slide/duration
			var distance=Depth.scroll_at(v)
			var shift = -distance if i==3 else Depth.DISTANCE+2*Depth.BLEND-distance
			scenery.position.y = signf(shift) * Depth.surface_shift(absf(shift))
		elif 3 in [previous_zone,level]:
			scenery.position.y = roundf(ROCK_TRAVEL*last_dir*(u-(1 if i==level else 0)))
		else:
			# Sweep through both live panoramas, retaining each plane's horizontal offset.
			var upper = i==maxi(previous_zone,level)
			var drift = 185.0*(1.0-altitude if upper else altitude)
			scenery.scale.y = 1.0+drift/540.0
			if upper:
				scenery.material = cloud_edge
				scenery.position.y = -drift

func goal_text():
	if slide>0: return loc("穿越中","In transit")
	if mission.target<0: return ""
	if mission.collecting:
		return loc("向右飞，取信","Fly right to collect") + "  →"
	if mission.ready(level):
		if not mission.available: return loc("躲开这一波！","Dodge the wave!")
		return loc("投进邮箱","Reach mailbox")+("  >" if mission.mailbox.x>pos.x else "  <")
	var next=mission.goal()
	var index=ORDER.find(level)
	var required=ORDER.find(next)
	var d=signi(required-index)
	# After a detour, lead the player back to the next unchecked stop.
	var stop=ORDER[index+d]
	var progress="%d/%d"%[mission.progress,mission.path.size()-1]
	if energy()>=quota(): progress=loc("充能完毕","CHARGED!")
	return "%s   %s %s"%[progress,"↑" if d>0 else "↓",zone_name(stop)]

func open_orders():
	cancel_celebration()
	deals=ROUTE.offers()
	go("orders")

func take_order(i):
	if i>=0 and i<deals.size():
		var route=deals[i]
		begin_order(route[-1],mode==4,route)

func begin_order(target:int,continuing=false,itinerary=[]):
	if not continuing:
		level=0
		travel=0
		hp=5
		score=0
		stage=0
		runs_best=best
		shift_best=0
	if not itinerary.is_empty(): level=itinerary[0]
	camera_x=0
	slide=0
	fresh_stamps.clear()
	mission.begin(level,target,continuing,itinerary)
	killer=-1
	toast_time=0
	last_call.clear()
	reset_chain()
	stop_combat()
	mode=1
	go("")
	hold_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	arrive()
	pause_audio(false)
	start_music(level,false)
	update_scenery()

func pause_audio(paused):
	for player in [music,outgoing,wind,charged,effects,shout,death_sound,delivered_music]:
		player.stream_paused=paused

func stop_combat():
	for player in [wind,charged,effects,shout,death_sound]: player.stop()

func back_home():
	stop_combat()
	pause_audio(false)
	mode=0
	level=0
	slide=0
	camera_x=0
	mission.target=-1
	mission.collecting=false
	mission.path.clear()
	mission.enter()
	arrive()
	start_music(0,false)
	go("")

func reset_chain():
	run_combo=0
	chain=0
	streak=0
	fever=0

func add_stamp(id):
	if id in profile.data.stamps: return
	profile.data.stamps.append(id)
	fresh_stamps.append(id)
	toast=desk.stamp_name(self,id)
	toast_time=2.25
	profile.save_now()

func complete_order():
	if mode!=1: return
	mode=4
	terrain.reset()
	profile.data.deliveries+=1
	if not mission.damaged: add_stamp("perfect")
	if level==2: add_stamp("mars")
	save_best()
	profile.save_now()
	stop_combat()
	go("")
	celebrate_delivery()

func pause_game():
	if mode not in [1,2]: return
	mode=3-mode
	pause_audio(mode==2)
	go("keys" if mode==2 else "")
	hold_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if mode==2: profile.save_now()

# Horizontal coordinates are in world space. The camera follows in both directions.
const ORDER = [4,3,0,1,2]
var camera_x := 0.0
var travel := 0.0
var shots := []
var hazards := []
var cooldown := 0.0
var spawn_clock := 0.0
var waves := preload("res://Asset/Post/Waves.gd").new()
var serial := 0
var stage := 0
var slide := 0.0
var last_dir := 1
var look := 1
var air_jump := true
var streak := 0.0

func flying():
	return level in [1,2]

func arrive():
	terrain.reset()
	asia_streak=0
	pos = Vector2(camera_x+235,310 if flying() else 492)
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
	next_call = -1
	cooldown = 0
	waves.reset()
	spawn_clock = 1.70 if stage==0 else 1.20
	mobs.clear()
	pops.clear()
	shots.clear()
	hazards.clear()
	if mission.collecting:
		shield = 0
		mission.letter = pos+Vector2(625,-26)
	else:
		spawn_cat(720)

func protected_index(index):
	if charge_age<0: return false
	# Do not call platform() here. Only the discrete index matters.
	var delta=(index-gate_origin)*gate_sign
	var n=delta if delta>=0 else (back_origin-index)*gate_sign
	if n<0: return false
	var slot=posmod(n,24)
	var cursor=0
	for gap in exit_spacing:
		if slot==cursor: return true
		cursor+=gap
	return false

func platform(index,zone):
	return terrain.platform(self,index,zone)

func flight_floor(kind):
	var overhead = 1.7 if kind in [WINGS,NYAN] else (1.36 if kind==MAXWELL else 1.1)
	return 104.0+visual_height(kind)*overhead

func spawn_cat(screen_x):
	var kind=draw_kind()
	var at=Vector2(camera_x+screen_x,492)
	var perch=null
	if flying():
		at.y=[330,200,420,260,370,160][serial%6]
		at.y=maxf(flight_floor(kind),at.y)
	elif (serial%3==1 or kind==22) and kind!=SPIN:
		var idx=roundi((at.x-415)/345)
		var ledge=platform(idx,level)
		if ledge.size.x>0 and absf(ledge.get_center().x-pos.x)>220:
			perch=idx
			at=Vector2(ledge.get_center().x,ledge.position.y)
	var m={"k":kind,"p":at,"home":at,"age":0.0,"clock":0.0,
		"aim":Vector2.ZERO,"dir":-1 if screen_x>pos.x-camera_x else 1,
		"life":4 if kind==SPIN else (3 if kind in [ALIEN,TRIO] else 2),"flash":0.0}
	if perch!=null: m.ledge=perch
	mobs.append(m)
	serial+=1

var bonus := 0


func energy():
	return kills+bonus

func route_for(r):
	if level==4: return 1
	return 1 if r.position.y<=326 else -1

func current_route():
	if flying():
		if pos.y>=413: return -1
		if pos.y<=193 and level!=2: return 1
		return 0
	if speed.y!=0: return 0
	for r in platforms_for_zone(level):
		if is_equal_approx(pos.y,r.position.y) and pos.x>=r.position.x and pos.x<=r.end.x:
			return route_for(r)
	return 0

func destination(direction):
	var index = ORDER.find(level)+direction
	return ORDER[index] if index>=0 and index<ORDER.size() else -1

# Anchor exits once per charge, so turning back never rerolls a missed portal.
var gate_origin := 0
var gate_sign := 1
var first_up := true
var back_origin := 0
var exit_spacing := [3,5,5,3,5,3]

func place_exits():
	gate_sign = -1 if speed.x<0 else 1
	first_up = randf()<0.5
	exit_spacing.shuffle()
	var edge = maxf(camera_x+1080,pos.x+1040) if gate_sign>0 else minf(camera_x-120,pos.x-1040)
	var index = (edge-355.0)/345.0
	gate_origin = ceili(index) if gate_sign>0 else floori(index)
	if not flying() and level!=4 and (route_for(platform(gate_origin,level))==1)!=first_up:
		gate_origin += gate_sign

	# Leave a clear area on both sides of the player at unlock.
	back_origin = gate_origin-7*gate_sign
	while (pos.x-(back_origin*345+355))*gate_sign<1040:
		back_origin -= gate_sign*2

func exit_at(n):
	var k = n if n>=0 else -1-n
	var sign_x = gate_sign if n>=0 else -gate_sign
	var index = (gate_origin if n>=0 else back_origin)+sign_x*floori(k/6.0)*24
	for j in posmod(k,6): index += sign_x*exit_spacing[j]
	if flying():
		var up = level!=2 and (first_up if posmod(n,2)==0 else not first_up)
		return [Vector2(index*345+355,161 if up else 438),1 if up else -1]
	var ledge = platform(index,level)
	return [Vector2(ledge.get_center().x-50,ledge.position.y-43),route_for(ledge)]

func portals():
	var result = []
	if mission.collecting or energy()<quota() or slide>0 or mission.ready(level): return result
	var cycle = floori(((camera_x+480-355)/345.0-gate_origin)*gate_sign/24.0)
	for n in range(cycle*6-3,cycle*6+10):
		var gate = exit_at(n)
		if absf(gate[0].x-camera_x-480)<550: result.append(gate)
	return result

func portal_contact():
	if charge_age<0.35: return 0
	for gate in portals():
		var delta = pos-Vector2(0,27)-gate[0]
		if absf(delta.x)>33 or absf(delta.y)>46: continue
		# A jump through the underside of a platform should never choose a route.
		if not flying() and (speed.y<0 or pos.y>gate[0].y+44): continue
		return gate[1]
	return 0

func draw_portals():
	for gate in portals():
		var p = view(gate[0])
		if p.x < -45 or p.x>1005: continue
		if level==4: p.y = 555-p.y
		var direction = gate[1]
		var color = GOLD if direction>0 else Color("4ef2ff")
		var target=zone_name(destination(direction))
		if mission.target>=0 and signi(ORDER.find(mission.goal())-ORDER.find(level))==direction:
			target="★ "+target
		var pulse = sin(t*5+p.x*0.01)
		draw_set_transform(p,0,Vector2(0.73,1))
		for n in 5:
			draw_circle(Vector2.ZERO,50-n*2+pulse,Color(color,0.08))
		draw_circle(Vector2.ZERO,41,Color("201645dc"))
		draw_arc(Vector2.ZERO,40,0,TAU,60,color,4,true)
		draw_arc(Vector2.ZERO,36,0,TAU,60,Color.WHITE,1.5,true)
		for n in 3:
			var a = t*direction*3+TAU*n/3
			draw_arc(Vector2.ZERO,30+pulse*2,a,a+1.36,22,color,2.8,true)
			draw_circle(Vector2.RIGHT.rotated(-a)*46,3,Color.WHITE)
		draw_set_transform(Vector2.ZERO)
		sprite(arrows[0 if direction>0 else 1],p+Vector2(0,-direction*pulse*3),Vector2(42,35))
		var tag = Vector2(clampf(p.x,51,909),p.y+(59 if level==4 else -60))
		var width = face_font.get_string_size(target,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x
		box(Rect2(tag-Vector2(width/2+9,11),Vector2(width+18,22)),INK)
		text_at(target,Rect2(tag-Vector2(width/2+7,11),Vector2(width+14,22)),16,color)

func draw_charge():
	var p = hero_center()
	var glow = hero_height(level)/60.0
	var pulse = sin(8*t)
	for i in 6: draw_circle(p,(48-i*3+pulse*3)*glow,Color(1,0.8,0.16,0.084))
	for i in 10:
		var a = t*2.7+TAU*i/10
		var q = p+Vector2(cos(a)*42,sin(a)*33)*glow
		var r = 2.8+1.8*sin(9*t+i)
		draw_colored_polygon(PackedVector2Array([q-Vector2(r,0),q-Vector2(0,1.8*r),q+Vector2(r,0),q+Vector2(0,1.8*r)]),PAPER if i%2 else GOLD)
	if charge_age<0.62:
		draw_arc(p,32*glow+charge_age*132,0,TAU,64,Color(GOLD,1-charge_age/0.62),4,true)
		var tag = Vector2(clampf(p.x,64,896),p.y+69 if p.y<150 else p.y-70)
		box(Rect2(tag-Vector2(49,12),Vector2(98,24)),INK)
		text_at(loc("充能完毕","CHARGED!"),Rect2(tag-Vector2(48,12),Vector2(96,24)),16,GOLD)

func quota():
	return mini(12+stage*2,18)

func switch_layer(direction):
	var next = destination(direction)
	if slide>0 or energy()<quota() or portal_contact()!=direction or next<0 or next>=ORDER.size(): return
	stop_combat()
	previous_zone = level
	departure = hero_center()
	level = next
	stage += 1
	if mission.target>=0:
		if mission.crossed(level):
			toast=loc("已取件 · 折返投递","Collected · Return trip")
			toast_time=2.2
		if mission.gates>=10: add_stamp("lost")
	if level==4: add_stamp("asia")
	if level==2: add_stamp("orbit")
	score += 500
	hp = mini(hp+1,5)
	save_best()
	last_dir = direction
	duration = Depth.CROSSING if 4 in [previous_zone,level] else FLIGHT
	slide = duration
	wind.pitch_scale = FLIGHT/duration
	arrive()
	start_music(level,true)
	if can_sound(): wind.play()

func _input(e):
	if profile.is_choosing(): return
	if desk.mixer.handle(self,e): return
	if e is InputEventKey and e.pressed and not e.echo:
		if page=="orders" and e.keycode in [KEY_1,KEY_2,KEY_3]:
			take_order(e.keycode-KEY_1)
			return
		if e.keycode==KEY_M or e.physical_keycode==KEY_M:
			muted=not muted
			profile.data.music=not muted
			desk.mixer.apply(self)
			profile.queue_save()
			mix_music()
			return
		if (e.keycode==KEY_P or e.physical_keycode==KEY_P) and mode in [1,2]:
			pause_game()
			return
		if e.keycode==KEY_ESCAPE:
			if mode==1 or (mode==2 and page=="keys"): pause_game()
			else: desk.back(self)
			return
		if mode==1 and slide<=0 and (e.keycode in [KEY_SPACE, KEY_W, KEY_UP, KEY_ENTER] or e.physical_keycode==KEY_W):
			buffer=0.13
		# Gameplay keys must not activate the pause button underneath the cursor.
		if mode==1: return
	var action=nav(e)
	if action!="":
		desk.activate(self,action)
		return
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if not e.pressed: hold_fire=false
		elif mode==1 and not hold_fire: fire(mouse_target())

func can_sound():
	return profile.data.sound and DisplayServer.get_name()!="headless"

func height_of(k):
	if k==NYAN: return 53
	if k==24: return 90
	return 82 if k==ALIEN else (55 if k in [TRIO,SPIN,WINGS,MAXWELL] else 74)

# Maintain safe contact bounds while giving narrow silhouettes enough pixels.
func visual_height(k:int) -> float:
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
	return m.p-Vector2(0,height_of(m.k)*0.46)

func fire(target=null):
	if mission.collecting or slide>0 or cooldown>0 or mode!=1: return
	var start = pos-Vector2(0,26)
	var dir = Vector2(face,0)
	if target!=null:
		dir = start.direction_to(target)
		if abs(dir.x)>0.05: face = signi(roundi(dir.x*100))
	else:
		var nearest = INF
		for m in mobs:
			var diff = center(m)-start
			if diff.x*face>0 and abs(diff.y)<minf(85,maxf(40,abs(diff.x)*0.15)) and diff.length()<nearest:
				nearest = diff.length()
				dir = diff.normalized()
		if level==2:
			var intercept=terrain.aim(self,start,face)
			if intercept!=Vector2.ZERO: dir=intercept
	shots.append([start,dir*890,1.25])
	if run_combo>=8 or fever>0:
		shots.append([start+dir.orthogonal()*9,dir.rotated(-0.036)*890,1.25])
	cooldown = 0.095 if fever>0 else (0.172 if run_combo>=5 else 0.215)
	fx(920,460)

func hurt(kind=-1):
	if shield>0 or hp<=0 or mode!=1: return
	hp-=1
	shield=1.35
	mission.damaged=true
	asia_streak=0
	reset_chain()
	fx(230,55)
	if hp<=0:
		mode=3
		killer=kind
		if killer>=0:
			var key=str(killer)
			profile.data.killers[key]=profile.data.killers.get(key,0)+1
			if killer==0: add_stamp("huh")
			if profile.data.killers[key]>=5: add_stamp("refused")
		terrain.reset()
		stop_combat()
		save_best()
		profile.save_now()
		go("")
		desk.show_killer(self)

func meteor_reward():
	var ready=energy()>=quota()
	bonus+=1
	check_charge(ready)

func check_charge(was_ready):
	if not was_ready and energy()>=quota() and not mission.ready(level):
		charge_age=0
		place_exits()
		if can_sound(): charged.play()
		mix_music()

func defeat(m,stomp=false):
	if mode!=1 or not mobs.has(m): return
	mobs.erase(m)
	var id=m.k
	if level==4:
		asia_streak=asia_streak+1 if stomp else 0
		if asia_streak>=3: add_stamp("stomp")
	var key=str(id)
	var first=not profile.data.ko.has(key)
	profile.data.ko[key]=profile.data.ko.get(key,0)+1
	if profile.data.ko.size()==LABELS.size(): add_stamp("cats")
	if clips.has_clip(id):
		retirements.append({"id":id,"p":m.p,"age":0.0,"h":visual_height(m.k),"flip":flip_for(m)})
		if can_sound():
			death_sound.stream=clips.voice(id,"dead")
			death_sound.play()
	var was_ready = energy()>=quota()
	kills += 1
	if not flying() and current_route()!=0: bonus += 1
	check_charge(was_ready)

	run_combo=run_combo+1 if streak>0 else 1
	chain=mini(run_combo,5)
	streak=4.0
	if run_combo==12:
		fever=5
		fx(780,1750)
	elif not clips.has_clip(id): fx(540+chain*95,1240)
	mission.best_chain=maxi(mission.best_chain,run_combo)
	shift_best=maxi(shift_best,run_combo)
	profile.data.combo=maxi(profile.data.combo,run_combo)
	score+=100*chain
	pops.append([m.p,0.55,m.k,"+%d"%(100*chain)])
	save_best()
	if first: profile.save_now()
	else: profile.queue_save()

func hazard(at,v,style,r=10.0,gravity=0.0,life=3.5):
	var b={"p":at,"v":v,"style":style,"r":r,"g":gravity,"life":life,"source":source_id,"kind":source_id}
	hazards.append(b)
	return b

func attack(m):
	source_id=m.k
	attacks.attack(self,m)
	source_id=-1

func flip_for(m):
	return clips.faces_right(m.k) != (m.dir>0)

func update_cat(m,dt):
	var prev = m.clock
	m.age += dt
	m.flash -= dt
	if waves.staging(self,m,dt): return
	var waiting = waves.wait_for_warning(self,m,dt)
	if not waiting: m.clock += dt
	var cue = 1.30 if m.k==HUH else (1.16 if m.k==WINGS else 1.36)
	if prev<cue and m.clock>=cue and clips.has_clip(m.k):
		m.pose_age = m.clock - cue
		if absf(m.p.x-camera_x-480)<530: play_attack(m.k)
	elif m.has("pose_age"):
		m.pose_age += dt
	if m.clock<0.85:
		m.dir = 1 if pos.x>m.p.x else -1
		if not waiting: m.p.x += dt*(125 if m.k!=MILK else 65)*m.dir
		if flying(): m.p.y = move_toward(m.p.y,m.home.y+28*sin(m.age*3),dt*98)
		elif m.home.y<492: m.p.x = clampf(m.p.x,m.home.x-60,m.home.x+60)
		m.aim = pos-Vector2(0,26)
		m.lock=m.aim
		m.aim.x += clampf(speed.x*0.85,-185,185)
	elif prev<1.46 and m.clock>=1.46:
		attack(m)
	elif m.clock>1.46:
		source_id=m.k
		attacks.move(self,m,dt)
		source_id=-1
		if m.clock>2.34 and m.get("pose_age",INF)>=clips.length(m.k,"attack"):
			m.clock=0
			m.erase("pose_age")

	if abs(m.p.x-pos.x)>1100: mobs.erase(m)

func mouse_target():
	var p = get_local_mouse_position()
	if level==4: p.y = 555-p.y
	return p+Vector2(camera_x,0)

func _physics_process(dt):
	if mode!=1: return
	if slide>0:
		slide = maxf(0,slide-dt)
		mix_music()
		return
	if charge_age>=0:
		charge_age += dt
		if charge_age<1.3: mix_music()
	t += dt
	if not mission.collecting: terrain.update(self,dt)
	if mode!=1: return
	shield -= dt
	buffer -= dt
	floor_time -= dt
	cooldown -= dt
	streak -= dt
	fever = maxf(0,fever-dt)
	if streak<=0 and run_combo>0: reset_chain()
	toast_time-=dt
	for d in retirements.duplicate():
		d.age+=dt
		if d.age>=clips.length(d.id,"dead"): retirements.erase(d)
	var axis = Input.get_axis("left","right")
	if axis==0: axis = int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A))
	if Input.is_key_pressed(KEY_LEFT): axis = -1
	if Input.is_key_pressed(KEY_RIGHT): axis = 1
	if axis!=0:
		face = 1 if axis>0 else -1
		look = face
	speed.x = move_toward(speed.x,145+axis*365,dt*2900)
	if flying():
		var vertical = Input.get_axis("up","down")
		if vertical==0: vertical = int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W))
		if Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_UP): vertical = -1
		if Input.is_key_pressed(KEY_DOWN): vertical = 1
		speed.y = move_toward(speed.y,vertical*360,dt*2400)
	else:
		if buffer>0 and (floor_time>0 or air_jump):
			if floor_time<=0: air_jump = false
			speed.y = -650
			buffer = 0
			floor_time = 0
			fx(420,880)
		speed.y += 1430*dt
	var old = pos
	pos += speed*dt
	pos.y = maxf(pos.y,110)
	if not flying(): terrain.land(self,old)
	elif pos.y>=492:
		pos.y=492
		speed.y=0

	if energy()>=quota():
		var direction = portal_contact()
		if direction!=0:
			switch_layer(direction)
			return
	travel += absf(pos.x-old.x)
	profile.data.distance+=absf(pos.x-old.x)/30.0
	if mission.collecting:
		camera_x = lerpf(camera_x,pos.x-285,1-exp(-dt*4))
		if mission.collect(self,dt):
			shield = 1.25
			spawn_cat(800)
			toast = loc("已取信，出发！","Mail collected!") + "   ↓ " + zone_name(mission.goal())
			toast_time = 1.55
			fx(710,1430)
		return
	if mission.step(self,dt):
		complete_order()
		return
	camera_x = lerpf(camera_x,pos.x-(285 if look>0 else 675),1-exp(-dt*4))
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not hold_fire and point_action(get_local_mouse_position())=="": fire(mouse_target())
	elif (Input.is_key_pressed(KEY_J) or Input.is_key_pressed(KEY_Z)
			or Input.is_physical_key_pressed(KEY_J) or Input.is_physical_key_pressed(KEY_Z)):
		fire()
	waves.tick(self,dt)
	for p in pops: p[1] -= dt
	while pops and pops[0][1]<=0: pops.pop_front()
	for m in mobs.duplicate(): update_cat(m,dt)
	for b in shots.duplicate():
		b[0] += b[1]*dt
		b[2] -= dt
		if b[2]<=0:
			shots.erase(b)
			continue
		for m in mobs:
			if abs(b[0].x-m.p.x)<32 and b[0].y<=m.p.y and b[0].y>=m.p.y-visual_height(m.k):
				shots.erase(b)
				m.life -= 1
				m.flash = 0.09
				if m.life<=0: defeat(m)
				break
	for m in mobs:
		if abs(pos.x-m.p.x)>39: continue
		var top = m.p.y-height_of(m.k)+12
		var crown = m.p.y-visual_height(m.k)+12
		if not flying() and speed.y>0 and old.y<=top+14 and pos.y>=crown:
			pos.y = minf(pos.y,maxf(old.y,crown))
			speed.y = -700
			air_jump = true
			defeat(m,true)
			break
		if pos.y>top+12 and pos.y<m.p.y+38: hurt(m.k)
	for b in hazards.duplicate():
		if mode!=1: break
		source_id=b.source
		attacks.tick(self,b,dt)
		source_id=-1

func save_best():
	if score>best:
		best=score
		profile.data.best=best
		profile.queue_save()

func label(s,x,y,size,c=PAPER):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func box(r,c):
	draw_rect(r.grow(3),INK)
	draw_rect(r,c)

func view(p):
	return p-Vector2(camera_x,0)

func sprite(tex,p,size,angle=0.0,flip=false,invert=false,tint=Color.WHITE):
	if invert: p.y = 555-p.y
	draw_set_transform(p,-angle if invert else angle,Vector2(-1 if flip else 1,-1 if invert else 1))
	draw_texture_rect(tex,Rect2(-size/2,size),false,tint)
	draw_set_transform(Vector2.ZERO)

func icon(i,p,width,angle=0.0,invert=false):
	sprite(icons[i],p,Vector2(width,width/ICONS[i].size.aspect()),angle,false,invert)

func cat(i,p,h,flip=false,invert=false,tint=Color.WHITE):
	sprite(frames[i],p-Vector2(0,h/2),Vector2(h*CUT[i].size.aspect(),h),0,flip,invert,tint)

# Presentation only. Feet, hurtbox, projectile origins and gate contacts stay in world space.
const COSTUME_HEIGHT = [56.0,62.0,62.0,58.0,65.0]
const HERO_SCALE = 4.0/3.0

func hero_height(zone:int) -> float:
	return roundf(COSTUME_HEIGHT[zone]*HERO_SCALE)

func hero_center() -> Vector2:
	var p = view(pos) - Vector2(0,hero_height(level)*0.5)
	if level==4: p.y=555-p.y
	return p

func hero_frame(zone):
	if zone==0: return 3 if speed.y!=0 else int(t*12)%3
	var base = 56+(zone-1)*4
	if zone==1: return base+int(t*10)%4
	if zone==2: return base+[3,1,2,1][int(t*5)%4]
	return base+(3 if speed.y!=0 else int(t*12)%3)

func draw_hero():
	var h = hero_height(level)
	var factor = h/COSTUME_HEIGHT[level]
	if level==3:
		var lamp = view(pos)+Vector2(face*17,-44)*factor
		var angle = 0.105 if face>0 else PI-0.105
		sprite(beam,lamp+Vector2.RIGHT.rotated(angle)*112,Vector2(224,128),angle)
		draw_circle(lamp,3,GOLD)
	var foot=view(pos)
	if fever>0:
		# Afterimages use the current costume, leaving enemy silhouettes clear.
		var direction=Vector2(face,clampf(speed.y/580.0,-0.6,0.6))
		for j in [3,2,1]:
			cat(hero_frame(level),foot-direction*(11*j*factor),h,face<0,level==4,Color(1,0.72,0.18,0.12*(4-j)))
		var p=foot-Vector2(0,h*0.56)
		if level==4: p.y=555-p.y
		draw_circle(p,(34+sin(t*15)*2)*factor,Color(1,0.73,0.07,0.18))
		for j in 4:
			var a=t*3.5+j*PI/2
			var star=p+Vector2.from_angle(a)*38*factor
			draw_line(star-Vector2(4,0),star+Vector2(4,0),GOLD,2,true)
			draw_line(star-Vector2(0,5),star+Vector2(0,5),PAPER,2,true)
	# A shield pulse should never hide the player completely in a crowd.
	var pulse = shield>0 and int(t*14)%2!=0 and not (mission.handoff>=1.0 and mission.time<1.25)
	cat(hero_frame(level),foot,h,face<0,level==4,Color(1.25,1.25,1.25,0.62) if pulse else Color.WHITE)

func draw_meme_shot(b):
	var p = view(b.p)
	if level==4: p.y = 555-p.y
	match b.style:
		"note":
			draw_set_transform(p,0.24*sin(t*9))
			for w in [7,3]:
				var c = INK if w==7 else GOLD
				draw_polyline(PackedVector2Array([Vector2(-6,7),Vector2(-6,-9),Vector2(8,-12),Vector2(8,4)]),c,w,true)
				for a in [Vector2(-9,8),Vector2(5,5)]:
					draw_circle(a,7 if w==7 else 4,c)
			draw_set_transform(Vector2.ZERO)
		"tear":
			draw_circle(p,12,INK)
			draw_circle(p,10,Color("37bfff"))
			draw_circle(p+Vector2(-3,-3),4,Color.WHITE)
		"orbit":
			draw_circle(p,11,INK)
			draw_circle(p,9,Color("ef9eff"))
			draw_set_transform(p,t*4,Vector2(1,0.36))
			draw_arc(Vector2.ZERO,17,0,TAU,24,PAPER,3,true)
			draw_set_transform(Vector2.ZERO)
		"pulse":
			for i in [0,1]:
				var r = b.r-6*i
				draw_arc(p,r,0,TAU,32,INK,6,true)
				draw_arc(p,r,0,TAU,32,Color("ff75af"),3,true)
		"puff": icon(5,p,42,t*2)
		"hiss": icon(4,p,38,t*8)
		"salad":
			draw_set_transform(p,t*8)
			for j in 5:
				var leaf = Vector2.RIGHT.rotated(j*TAU/5)*8
				draw_circle(leaf,10,INK)
				draw_circle(leaf,8,Color("99cb36"))
			draw_circle(Vector2.ZERO,7,RED)
			draw_circle(Vector2(-2,-2),2,PAPER)
			draw_set_transform(Vector2.ZERO)

func draw_enemy(m):
	var age=m.get("pose_age",INF)
	var acting=age<clips.length(m.k,"strike")
	if m.clock>=0.85: attacks.warn(self,m)
	clips.draw(self,m.k,"strike" if acting else "idle",age if acting else m.age,
		view(m.p),visual_height(m.k),flip_for(m),level==4,Color(2,1,1) if m.flash>0 else Color.WHITE)

func panorama(zone,y):
	if zone in [0,3,4] and mode!=0:
		terrain.draw_platforms(self,zone,y)

func platforms_for_zone(zone):
	var out = []
	var chunk = floori(camera_x/345)
	for i in range(chunk-2,chunk+3): out.append(platform(i,zone))
	return out

func draw_strata(top:float):
	# The middle panel of Below.png is the rock bed between town and cavern.
	var r:Rect2 = backgrounds[5].region
	var clear = Color(1,1,1,0)
	var bottom = top + ROCK_TRAVEL - 540
	for span in [[top-66,top,clear,Color.WHITE],[top,bottom,Color.WHITE,Color.WHITE],[bottom,bottom+66,Color.WHITE,clear]]:
		var a:float=span[0]
		var b:float=span[1]
		if b<=0 or a>=540: continue
		var va = (r.position.y + 1 + (a-top+66)/(bottom-top+132)*(r.size.y-2)) / BELOW.get_height()
		var vb = (r.position.y + 1 + (b-top+66)/(bottom-top+132)*(r.size.y-2)) / BELOW.get_height()
		var x = (r.size.x-1)/BELOW.get_width()
		draw_polygon(PackedVector2Array([Vector2(0,a),Vector2(960,a),Vector2(960,b),Vector2(0,b)]),
			PackedColorArray([span[2],span[2],span[3],span[3]]),
			PackedVector2Array([Vector2(0,va),Vector2(x,va),Vector2(x,vb),Vector2(0,vb)]),BELOW)

func journey():
	if 4 in [previous_zone,level]:
		Depth.travel(self,1.0-slide/duration)
		return
	var u = smoothstep(0.0,1.0,1.0-slide/duration)
	if 3 in [previous_zone,level]:
		var dy = roundf(last_dir*ROCK_TRAVEL*u)
		panorama(previous_zone,dy)
		panorama(level,dy-last_dir*ROCK_TRAVEL)
		draw_strata(dy+540 if previous_zone==0 else dy-(ROCK_TRAVEL-540))
	else:
		var altitude = u if last_dir==1 else 1.0-u
		var space = 2 in [previous_zone,level]
		if not space: panorama(0,altitude*900)
		# Pass a bank of clouds in front of the softly blended atmosphere.
		for j in 5:
			var cloud=Vector2(48+j*221,270+sin(j*4.2)*121+(altitude-0.5)*1230)
			var w=(172+42*(j%3))*(0.83 if space else 1.0)
			sprite(icons[5],cloud,Vector2(w,w*0.59),0,false,false,Color(1,1,1,0.70))

	var p = departure.lerp(hero_center(),u)
	p.y = lerpf(p.y,262-last_dir*60,sin(PI*u))
	var tilt = lerpf(PI if previous_zone==4 else 0.0,PI if level==4 else 0.0,u)
	var skin = previous_zone if u<0.5 else level
	var idx = 3 if skin==0 else 59+4*(skin-1)
	var h = lerpf(hero_height(previous_zone),hero_height(level),u)
	sprite(frames[idx],p,Vector2(CUT[idx].size.aspect(),1)*h,-last_dir*sin(PI*u)*0.98+tilt)
	if absf(u-0.5)<0.07: icon(4,p,h*1.52*(1-absf(u-0.5)/0.07))
	if u>0.68: text_at(zone_name(level),Rect2(328,83,304,46),26,PAPER,HORIZONTAL_ALIGNMENT_CENTER,4)

func _draw():
	hits.clear()
	if mode==0:
		if page=="": front.draw_title(self)
	elif slide>0:
		journey()
	else:
		panorama(level,0)
		draw_portals()
		for m in mobs: draw_enemy(m)
		for b in hazards: attacks.draw(self,b)
		if level==2: terrain.draw_meteors(self)
		for b in shots:
			if run_combo>=3:
				var p=view(b[0])
				var end=p-b[1]*0.067
				if level==4:
					p.y=555-p.y
					end.y=555-end.y
				draw_line(p,end,Color("ffbb38a0"),6,true)
				draw_line(p,end,Color("ffefb1"),2,true)
			icon(0,view(b[0]),44,b[1].angle(),level==4)
		for d in retirements:
			clips.draw(self,d.id,"dead",d.age,view(d.p),d.h,d.flip,level==4)
		for p in pops:
			var at = view(p[0])-Vector2(0,52+80*(0.55-p[1]))
			if level==4: at.y = 555-at.y
			text_at(p[3],Rect2(at-Vector2(54,15),Vector2(108,30)),21,GOLD,HORIZONTAL_ALIGNMENT_CENTER,4)
		mission.draw(self)
		if charge_age>=0: draw_charge()
	if mode in [1,2]:
		front.draw_hud(self)
		if toast_time>0:
			text_at(toast,Rect2(280,88,400,38),22,GOLD,HORIZONTAL_ALIGNMENT_CENTER,5)
	if mode!=0 and slide<=0:
		draw_hero()
		if mission.collecting: mission.draw_letter(self)
	if page!="" or mode in [2,3,4]:
		hits.clear()
		desk.draw(self)
	if not profile.persistent and page!="save":
		text_at(loc("本次进度可能无法保留，请导出备份","Progress may be temporary. Export a backup."),Rect2(40,507,880,32),16,GOLD,HORIZONTAL_ALIGNMENT_CENTER,4)
	clips.finish_frame()

var effects := AudioStreamPlayer.new()

func wave(data):
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	wav.data = data
	return wav

func fx(start,finish):
	if not can_sound(): return
	var data = PackedByteArray()
	data.resize(6174)
	for i in 3087:
		var u = i/22050.0
		data.encode_s16(i*2,int(4600*sin(TAU*u*lerpf(start,finish,u/0.28))*(1-u/0.14)))
	effects.stream = wave(data)
	if DisplayServer.get_name() != "headless": effects.play()

func _process(dt):
	update_celebration(dt)
	ui_time+=dt
	update_scenery()
	desk.step(self,dt)
	queue_redraw()

func play_attack(kind):
	# Keep the current call intelligible in a crowded wave. Do not queue late voices.
	if not can_sound() or shout.playing or t<next_call or t<last_call.get(kind,-1): return
	next_call=t+0.21
	last_call[kind]=t+1.4
	var id=kind
	if clips.has_clip(id):
		shout.stream=clips.voice(id,"attack")
		shout.play()
		# The praise follows the two-paw tap at 1.10 s. Let both syllables finish.
		if id==DAKAIMEN:
			next_call=t+clips.length(id,"attack")
