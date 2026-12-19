extends Node2D

const MAP = preload("res://Asset/Cast.png")
const ITEMS = preload("res://Asset/Items.png")
const ABOVE = preload("res://Asset/Above.png")
const BELOW = preload("res://Asset/Below.png")
const HUH = 4
const HUH_SOUND = preload("res://Asset/Audio/huh.wav")
const MILK = 8
const ALIEN = 12
const SPIN = 16
const TRIO = 20
const EXTRA = preload("res://Asset/Encore.png")
const KEYS = 24
const BANANA = 28
const MAXWELL = 32
const COUGH = 36
const JAM = 40
const HISS = 44
const WINGS = 48
const SMUDGE = 52
const CATS_A = preload("res://Asset/CatsA.png")
const CATS_B = preload("res://Asset/CatsB.png")
const UNIFORMS = preload("res://Asset/Uniforms.png")
const CAST = [
	[HUH,KEYS,SMUDGE,SPIN,MILK],
	[WINGS,BANANA,TRIO,HUH],
	[ALIEN,MAXWELL,JAM,TRIO],
	[COUGH,SPIN,BANANA,MILK],
	[HISS,TRIO,MILK,JAM,HUH]]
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
var voices = {}
var backgrounds = []
var calm_view := true
const BACKDROP_TINT = Color(0.10,0.12,0.22,0.49)
var icons = []
var channels = {}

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
const CREDITS = [
	"Midnight Cruiser / Zane Little Music / CC0",
	"Once More [Metal] / nene / CC0",
	"Orbit / Cat Street",
	"Ancient caverns / congusbongus / CC0",
	"ASIA  /  Alex-Productions  /  CC BY 3.0"]
const CALLS = {
	HUH: HUH_SOUND, MILK: preload("res://Asset/Audio/milk.wav"),
	ALIEN: preload("res://Asset/Audio/alien.wav"),
	SPIN: preload("res://Asset/Audio/oiia.wav"), TRIO: preload("res://Asset/Audio/dance.wav"),
	KEYS: preload("res://Asset/Audio/keys.wav"),
	BANANA: preload("res://Asset/Audio/sob.wav"),
	MAXWELL: preload("res://Asset/Audio/loaf.wav"),
	COUGH: preload("res://Asset/Audio/cough.wav"),
	JAM: preload("res://Asset/Audio/jam.wav"),
	HISS: preload("res://Asset/Audio/hiss.wav"),
	WINGS: preload("res://Asset/Audio/swoop.wav"),
	SMUDGE: preload("res://Asset/Audio/plate.wav")}
var outgoing := AudioStreamPlayer.new()
var wind := AudioStreamPlayer.new()
var charged := AudioStreamPlayer.new()
var charge_age := -1.0
var mixing := false
var next_call := -1.0

func setup_audio():
	for k in CALLS:
		voices[k] = CALLS[k]
		var channel = AudioStreamPlayer.new()
		channel.stream = voices[k]
		channel.max_polyphony = 1
		channel.volume_db = -6 if k in [SPIN,TRIO,HISS] else (-3 if k!=HUH else 0)
		channels[k] = channel
		add_child(channel)
	for player in [music,outgoing,charged,effects,wind]: add_child(player)
	wind.stream = preload("res://Asset/Audio/flight.wav")
	charged.stream = preload("res://Asset/Audio/charged.wav")
	effects.volume_db = -4
	start_music(0,false)

func start_music(zone,fade):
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

func mix_music():
	var gain = 0.0 if muted else 0.48
	if charge_age>=0 and charge_age<1.15:
		gain *= lerpf(0.48,1.0,smoothstep(0.44,1.15,charge_age))
	var angle = smoothstep(0.0,1.0,1.0-slide/duration)*PI/2 if mixing else PI/2
	music.volume_db = linear_to_db(maxf(0.00001,gain*sin(angle)))
	outgoing.volume_db = linear_to_db(maxf(0.00001,gain*cos(angle)))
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
	setup_audio()
	var cfg = ConfigFile.new()
	if cfg.load("user://mail.cfg") == OK:
		best = cfg.get_value("run","best",0)
		calm_view = cfg.get_value("display","calm_view",true)
	arrive()

# Horizontal coordinates are in world space. The camera follows in both directions.
const ORDER = [4,3,0,1,2]
var camera_x := 0.0
var camera_anchor := 285.0
var travel := 0.0
var shots := []
var hazards := []
var cooldown := 0.0
var spawn_clock := 0.0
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
	pos = Vector2(camera_x+235,310 if flying() else 492)
	camera_anchor = 285.0
	speed = Vector2.ZERO
	face = 1
	look = 1
	shield = 1.25
	floor_time = 0.1
	buffer = 0
	air_jump = true
	chain = 0
	kills = 0
	bonus = 0
	charge_age = -1
	serial = 0
	bag.clear()
	next_call = -1
	cooldown = 0
	spawn_clock = 1.85
	mobs.clear()
	pops.clear()
	shots.clear()
	hazards.clear()
	spawn_cat(720)

func platform(index,zone):
	var step = posmod(index+zone,6)
	var y = [384,272,358,226,397,298][step]
	return Rect2(315+index*345,y,172 if step%2 else 202,20)

func spawn_cat(screen_x):
	var kind = draw_kind()
	var at = Vector2(camera_x+screen_x,492)
	if flying():
		at.y = [330,200,420,260,370,160][serial%6]
	elif serial%3==1 and kind!=SPIN:
		var ledge = platform(roundi((at.x-415)/345),level)
		if absf(ledge.get_center().x-pos.x)>220:
			at = Vector2(ledge.get_center().x,ledge.position.y)
	mobs.append({"k":kind,"p":at,"home":at,"age":0.0,"clock":0.0,
		"aim":Vector2.ZERO,"dir":-1 if screen_x>pos.x-camera_x else 1,
		"life":4 if kind==SPIN else (3 if kind in [ALIEN,TRIO] else 2),"flash":0.0})
	serial += 1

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
	if energy()<quota() or slide>0: return result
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
		var target = ZONES[destination(direction)]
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
		var width = ThemeDB.fallback_font.get_string_size(target,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x
		box(Rect2(tag-Vector2(width/2+9,11),Vector2(width+18,22)),INK)
		label(target,tag.x-width/2,tag.y+6,16,color)

func draw_charge():
	var p = view(pos)-Vector2(0,26)
	if level==4: p.y = 555-p.y
	var pulse = sin(8*t)
	for i in 6: draw_circle(p,48-i*3+pulse*3,Color(1,0.8,0.16,0.084))
	for i in 10:
		var a = t*2.7+TAU*i/10
		var q = p+Vector2(cos(a)*42,sin(a)*33)
		var r = 2.8+1.8*sin(9*t+i)
		draw_colored_polygon(PackedVector2Array([q-Vector2(r,0),q-Vector2(0,1.8*r),q+Vector2(r,0),q+Vector2(0,1.8*r)]),PAPER if i%2 else GOLD)
	if charge_age<0.62:
		draw_arc(p,32+charge_age*132,0,TAU,64,Color(GOLD,1-charge_age/0.62),4,true)
		var tag = Vector2(clampf(p.x,64,896),p.y+69 if p.y<150 else p.y-70)
		box(Rect2(tag-Vector2(49,12),Vector2(98,24)),INK)
		label("CHARGED!",tag.x-44,tag.y+6,16,GOLD)

func quota():
	return mini(12+stage*2,18)

func switch_layer(direction):
	var next = destination(direction)
	if slide>0 or energy()<quota() or portal_contact()!=direction or next<0 or next>=ORDER.size(): return
	previous_zone = level
	departure = view(pos)-Vector2(0,28)
	if level==4: departure.y = 555-departure.y
	level = next
	stage += 1
	score += 500
	hp = mini(hp+1,5)
	save_best()
	last_dir = direction
	duration = Depth.CROSSING if 4 in [previous_zone,level] else FLIGHT
	slide = duration
	wind.pitch_scale = FLIGHT/duration
	arrive()
	start_music(level,true)
	if DisplayServer.get_name()!="headless": wind.play()

func _input(e):
	if slide>0 and mode==1 and e is InputEventKey and e.keycode in [KEY_SPACE,KEY_UP,KEY_W]: return
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and mode==1:
		fire(mouse_target())
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_B:
				calm_view = not calm_view
				save_settings()
			KEY_M:
				muted = not muted
				mix_music()
			KEY_ESCAPE,KEY_P:
				if mode in [1,2]:
					mode = 3-mode
					for player in [music,outgoing,wind,charged]: player.stream_paused = mode==2
			KEY_SPACE,KEY_UP,KEY_W,KEY_ENTER:
				if mode in [0,3]:
					if mode==3: start_music(0,false)
					hp = 5
					level = 0
					stage = 0
					camera_x = 0
					travel = 0
					score = 0
					slide = 0
					arrive()
					mode = 1
				elif mode==1: buffer = 0.13

func height_of(k):
	return 82 if k==ALIEN else (55 if k in [TRIO,SPIN,WINGS,MAXWELL] else 74)

func center(m):
	return m.p-Vector2(0,height_of(m.k)*0.46)

func fire(target=null):
	if slide>0 or cooldown>0: return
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
	shots.append([start,dir*890,1.25])
	cooldown = 0.215
	fx(920,460)

func hurt():
	if shield>0: return
	hp -= 1
	shield = 1.35
	chain = 0
	fx(230,55)
	if hp<=0:
		mode = 3
		save_best()

func defeat(m):
	mobs.erase(m)
	var was_ready = energy()>=quota()
	kills += 1
	if not flying() and current_route()!=0: bonus += 1
	if not was_ready and energy()>=quota():
		charge_age = 0
		place_exits()
		if DisplayServer.get_name()!="headless": charged.play()
		mix_music()
	chain = mini(chain+1,5) if streak>0 else 1
	streak = 2.5
	score += 100*chain
	pops.append([m.p,0.55,m.k,"+%d"%(100*chain)])
	fx(540+chain*95,1240)

func hazard(at,v,style,r=10.0,gravity=0.0,life=3.5):
	hazards.append({"p":at,"v":v,"style":style,"r":r,"g":gravity,"life":life})

func antenna(m,side):
	return m.p+Vector2(12*side,-73)

func attack(m):
	var at = center(m)
	if absf(m.p.x-camera_x-480)<530: play_attack(m.k)
	match m.k:
		KEYS:
			for j in [-1,0,1]:
				hazard(at,at.direction_to(m.aim)*(235+j*46),"note",12)
		BANANA:
			for side in [-1,1]:
				var eye = at+Vector2(10*side,-9)
				hazard(eye,eye.direction_to(m.aim)*245+Vector2(side*70,-135),"tear",12,215)
		MAXWELL:
			for j in 7:
				hazard(at,Vector2.RIGHT.rotated(j*TAU/7+m.age)*184,"orbit",11)
		COUGH:
			for a in [-0.28,0,0.28]:
				hazard(at,at.direction_to(m.aim).rotated(a)*435,"puff",15,0,0.91)
		JAM:
			for j in [-1,1]:
				hazard(at,at.direction_to(m.aim)*(255+40*j),"pulse",16)
		HISS:
			for j in [-1,0,1]:
				hazard(at,at.direction_to(m.aim).rotated(j*0.16)*530,"hiss",12,0,0.66)
		WINGS:
			m.dive = at.direction_to(m.aim)*705
		SMUDGE:
			hazard(at,Vector2(m.dir*382,-198),"salad",16,390)
			hazard(at,Vector2(m.dir*322,-286),"salad",16,430)

		ALIEN:
			for i in [-1,1]:
				var tip = antenna(m,i)
				hazard(tip,tip.direction_to(m.aim).rotated(i*0.085)*315,"wave",18)
		MILK:
			var span = clampf(absf(m.aim.x-at.x)/410,0.8,1.55)
			for offset in [-105,0,105]:
				var to = m.aim+Vector2(offset,0)
				hazard(at,(to-at)/span-Vector2(0,310*span),"milk",13,620)
		SPIN: m.dir = 1 if pos.x>m.p.x else -1
		TRIO:
			for j in [-1,0,1]:
				var from = at+Vector2(38*j,0)
				hazard(from,from.direction_to(m.aim).rotated(j*0.23)*275,"beat",13)
		HUH: hazard(at,at.direction_to(m.aim)*236,"?",16)

func update_cat(m,dt):
	var prev = m.clock
	m.age += dt
	m.clock += dt
	m.flash -= dt
	if m.clock<0.85:
		m.dir = 1 if pos.x>m.p.x else -1
		m.p.x += dt*(125 if m.k!=MILK else 65)*m.dir
		if flying(): m.p.y = m.home.y+28*sin(m.age*3)
		elif m.home.y<492: m.p.x = clampf(m.p.x,m.home.x-60,m.home.x+60)
		m.aim = pos-Vector2(0,26)
		m.aim.x += clampf(speed.x*0.85,-185,185)
	elif prev<1.46 and m.clock>=1.46:
		attack(m)
	elif m.k==WINGS and m.clock>1.46 and m.clock<2.34:
		m.p += m.dive*dt
		m.p.y = clampf(m.p.y,130,490)
		m.home.y = m.p.y
	elif m.k==SPIN and m.clock<2.34 and m.clock>1.46:
		m.p.x += m.dir*605*dt
	elif m.clock>2.34:
		m.clock = 0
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
	shield -= dt
	buffer -= dt
	floor_time -= dt
	cooldown -= dt
	streak -= dt
	var axis = Input.get_axis("left","right")
	if Input.is_key_pressed(KEY_LEFT): axis = -1
	if Input.is_key_pressed(KEY_RIGHT): axis = 1
	if axis!=0:
		face = 1 if axis>0 else -1
		look = face
	speed.x = move_toward(speed.x,145+axis*365,dt*2900)
	if flying():
		var vertical = Input.get_axis("up","down")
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
	var drop = Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)
	if not flying() and not drop and speed.y>=0:
		for r in platforms_for_zone(level):
			if old.y<=r.position.y and pos.y>=r.position.y and pos.x>=r.position.x and pos.x<=r.end.x:
				pos.y = r.position.y
				speed.y = 0
				floor_time = 0.12
				air_jump = true
	if pos.y>=492:
		pos.y = 492
		speed.y = 0
		floor_time = 0.12
		air_jump = true
	if energy()>=quota():
		var direction = portal_contact()
		if direction!=0:
			switch_layer(direction)
			return
	travel += absf(pos.x-old.x)
	# Ease the look-ahead across the screen when the player turns.
	var target = 285.0 if look>0 else 675.0
	camera_anchor = move_toward(camera_anchor,target,180*dt) if calm_view else target
	camera_x = lerpf(camera_x,pos.x-camera_anchor,1-exp(-dt*4))
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): fire(mouse_target())
	elif Input.is_key_pressed(KEY_J) or Input.is_key_pressed(KEY_Z): fire()
	spawn_clock -= dt
	if spawn_clock<=0 and mobs.size()<5:
		spawn_cat(993 if speed.x>=0 else -33)
		spawn_clock = maxf(1.35,2.45-stage*0.11) * SPAWN_INTERVAL_SCALE[level]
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
			if abs(b[0].x-m.p.x)<32 and b[0].y<=m.p.y and b[0].y>=m.p.y-height_of(m.k):
				shots.erase(b)
				m.life -= 1
				m.flash = 0.09
				if m.life<=0: defeat(m)
				break
	for m in mobs:
		if abs(pos.x-m.p.x)>39: continue
		var top = m.p.y-height_of(m.k)+12
		if not flying() and speed.y>0 and old.y<=top+14 and pos.y>=top:
			pos.y = top
			speed.y = -700
			air_jump = true
			defeat(m)
			break
		if pos.y>top+12 and pos.y<m.p.y+38: hurt()
	for b in hazards.duplicate():
		b.life -= dt
		b.v.y += b.g*dt
		b.p += b.v*dt
		if b.style=="pulse": b.r = 17+6*sin(14*b.life)
		if b.style=="?": b.r = minf(47,b.r+dt*17)
		if b.life<=0 or b.p.y>550:
			hazards.erase(b)
		elif b.p.distance_to(pos-Vector2(0,25))<b.r+18:
			hurt()
			hazards.erase(b)

func save_best():
	if score<=best: return
	best = score
	save_settings()

func save_settings():
	var cfg = ConfigFile.new()
	cfg.set_value("run","best",best)
	cfg.set_value("display","calm_view",calm_view)
	cfg.save("user://mail.cfg")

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

func hero_frame(zone):
	if zone==0: return 3 if speed.y!=0 else int(t*12)%3
	var base = 56+(zone-1)*4
	if zone==1: return base+int(t*10)%4
	if zone==2: return base+[3,1,2,1][int(t*5)%4]
	return base+(3 if speed.y!=0 else int(t*12)%3)

func draw_hero():
	var h = [56,62,62,58,65][level]
	if level==3:
		var lamp = view(pos)+Vector2(face*17,-44)
		var angle = 0.105 if face>0 else PI-0.105
		sprite(beam,lamp+Vector2.RIGHT.rotated(angle)*112,Vector2(224,128),angle)
		draw_circle(lamp,3,GOLD)
	cat(hero_frame(level),view(pos),h,face<0,level==4)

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
	var frame = 0
	if m.clock>=0.85: frame = 1
	if m.clock>=1.46 or (m.k==ALIEN and m.clock>=1.22): frame = 2
	if m.clock>=1.85: frame = 3
	var h = height_of(m.k)
	var p = view(m.p)
	if m.k==KEYS: frame = int(m.age*7)%2 if m.clock<0.85 else (2 if m.clock<1.46 else 3)
	if m.k==JAM: frame = int(m.age*9)%4
	if m.k==MAXWELL: frame = int(m.age*(14 if m.clock>1.0 else 4))%4
	if m.k==SMUDGE and m.clock>=1.46: frame = 3
	if m.k==WINGS:
		if m.clock>=1.46: frame = 2
		elif m.clock>0.85: draw_dashed_line(view(center(m)),view(m.aim),GOLD,2,9)
	if m.k==SPIN:
		frame = int(m.age*(19 if m.clock>1.46 else 6))%4
		if m.clock>=0.85 and m.clock<1.46: p.x -= m.dir*12
	if m.k==TRIO:
		frame = int(m.age*8)%4
		for j in [-1,0,1]:
			cat(TRIO+frame,p+Vector2(j*37,-absf(sin(m.age*12))*10),h, false,level==4)
		return
	if frame==1: p.x += sin(t*38)*1.5
	cat(m.k+frame,p,h,m.dir>0,level==4,Color(2,1,1) if m.flash>0 else Color.WHITE)
	if frame==2 and m.k==ALIEN and m.clock<1.46:
		for side in [-1,1]:
			icon(3,view(antenna(m,side)),16+6*sin(m.clock*9))

func draw_hazard(b):
	match b.style:
		"beat": icon(4,view(b.p),34,t*4,level==4)
		"wave": icon(3,view(b.p),52,b.v.angle())
		"milk": icon(2,view(b.p),42,b.v.angle(),level==4)
		"?": icon(1,view(b.p),b.r*1.7,0.16*sin(t*9),level==4)

		_: draw_meme_shot(b)

func panorama(zone,y):
	# Mirror alternating scenery at the edges, keeping the same horizon.
	var offset = 0.0 if calm_view else camera_x*0.18
	var first = floori(offset/960)
	for n in [first,first+1]:
		var x = n*960-offset+480
		sprite(backgrounds[zone],Vector2(x,277.5+(-y if zone==4 else y)),Vector2(961,450),0,posmod(n,2)==1,zone==4)
	if calm_view:
		draw_rect(Rect2(0,52.5+(-y if zone==4 else y),960,450),BACKDROP_TINT)
	elif zone==1:
		for j in 4:
			icon(5,Vector2(fposmod(j*373-camera_x*0.46,1492)-150,y+118+j*91),150+j*21)
	if zone in [0,3,4]:
		for r in platforms_for_zone(zone):
			var i = 8 if zone==0 else (7 if zone==3 else 6)
			var p = view(r.position)+Vector2(r.size.x/2,24+y*(-1 if zone==4 else 1))
			sprite(icons[i],p,Vector2(r.size.x,56),0,false,zone==4)

func platforms_for_zone(zone):
	var out = []
	var chunk = floori(camera_x/345)
	for i in range(chunk-2,chunk+3): out.append(platform(i,zone))
	return out

func atmosphere(low,u):
	# Sweep the actual upper panorama down over the lower one with a soft edge.
	var height = u if last_dir==1 else 1.0-u
	var bottom = ORDER[low]
	var top = ORDER[low+1]
	var edge = lerpf(-190,645,height)
	var drift = 0.0 if calm_view else camera_x*0.18
	var start = floori(drift/960)
	var down = 185*height
	var up = -185*(1-height)
	for n in [start,start+1]:
		var x = n*960-drift+480
		var flip = posmod(n,2)==1
		sprite(backgrounds[bottom],Vector2(x,277.5+down*0.5),Vector2(961,450+down),0,flip)
		# Keep both texture edges outside the visible blend band.
		for j in 90:
			var y = j*5.0
			var alpha = 1.0-smoothstep(edge-168,edge+168,y)
			if alpha<=0: continue
			var src = clampf((y-up)/(450-up),0.0,0.988)
			var tex = backgrounds[top]
			var h = tex.region.size.y
			draw_set_transform(Vector2(x,53+y),0,Vector2(-1 if flip else 1,1))
			draw_texture_rect_region(ABOVE,Rect2(-481,0,962,5.1),Rect2(0,tex.region.position.y+src*h,941,h*5.0/(450-up)),Color(1,1,1,alpha))
			draw_set_transform(Vector2.ZERO)
	if calm_view:
		draw_rect(Rect2(0,53,960,449),BACKDROP_TINT)
	if low==2:
		for r in platforms_for_zone(0):
			sprite(icons[8],view(r.position)+Vector2(r.size.x/2,24+height*900),Vector2(r.size.x,56))
	if not calm_view:
		var sky_shift = (height-(1 if low==2 else 0))*900
		for j in 4:
			icon(5,Vector2(fposmod(j*373-camera_x*0.46,1492)-150,sky_shift+118+j*91),150+j*21)
	for j in 4:
		var p = Vector2(85+j*274,277+sin(j*4.2)*126+(height-0.5)*1250)
		var w = (155+39*(j%3))*(0.76 if low==3 else 1.0)
		sprite(icons[5],p,Vector2(w,w*0.6),0,false,false,Color(1,1,1,0.68))

func journey():
	if 4 in [previous_zone,level]:
		Depth.travel(self,1.0-slide/duration)
		return
	var u = smoothstep(0.0,1.0,1.0-slide/duration)
	var dy = last_dir*900*u
	var low = mini(ORDER.find(previous_zone),ORDER.find(level))
	var mid = dy-last_dir*450
	if low==1:
		panorama(previous_zone,dy)
		panorama(level,dy-last_dir*900)
		sprite(backgrounds[5],Vector2(480,277.5+mid),Vector2(960,451))
	else:
		atmosphere(low,u)
	var dest = view(pos)-Vector2(0,28)
	if level==4: dest.y = 555-dest.y
	var p = departure.lerp(dest,u)
	p.y = lerpf(p.y,262-last_dir*60,sin(PI*u))
	var tilt = lerpf(PI if previous_zone==4 else 0.0,PI if level==4 else 0.0,u)
	var skin = previous_zone if u<0.5 else level
	var idx = 3 if skin==0 else 59+4*(skin-1)
	sprite(frames[idx],p,Vector2(60*CUT[idx].size.aspect(),60),-last_dir*sin(PI*u)*0.98+tilt)
	if absf(u-0.5)<0.07: icon(4,p,91*(1-absf(u-0.5)/0.07))
	if u>0.68: label(ZONES[level],430,105,26,PAPER)

func _draw():
	var z = level
	if slide>0:
		journey()
	else:
		panorama(z,0)
		draw_portals()
		for m in mobs: draw_enemy(m)
		for b in hazards: draw_hazard(b)
		for b in shots: icon(0,view(b[0]),44,b[1].angle(),z==4)
		for p in pops:
			var at = view(p[0])-Vector2(0,35+80*(0.55-p[1]))
			icon(4,at,145*p[1],0,z==4)
			if z==4: at.y = 555-at.y
			label(p[3],at.x-24,at.y-35,22,GOLD)
		if charge_age>=0: draw_charge()
		if mode==0 or shield<=0 or int(t*14)%2==0:
			draw_hero()
	draw_rect(Rect2(0,0,960,53),INK)
	label("%s   %dm"%[ZONES[z],int(travel/30)],19,34,19)
	for i in 5: draw_circle(Vector2(221+i*21,27),7,RED if i<hp else Color("50475d"))
	var route = "FLY INTO A PORTAL" if flying() else "JUMP INTO A PORTAL"
	if portals().is_empty(): route = "FIND A PORTAL"
	if energy()<quota(): route = "POWER  %d/%d   %s"%[energy(),quota(),"PLATFORM x2" if not flying() else ""]
	if slide>0: route = "IN TRANSIT"
	label(route,344,34,18,GOLD)
	label("%06d     BEST  %06d"%[score,maxi(best,score)],650,35,19)
	draw_rect(Rect2(0,502,960,38),INK)
	label("A/D  MOVE    "+("W/S  FLY" if flying() else "SPACE x2  JUMP    S  DROP")+"    J  FIRE    MOUSE  AIM + FIRE    P  PAUSE    M  MUSIC",20,527,15)
	if mode!=1:
		box(Rect2(141,147,678,222),INK)
		label("B   /   VIEW   " + ("CALM" if calm_view else "CLASSIC"),535,329,18,GOLD)
		label(["CAT STREET","","PAUSED","OUT OF LIVES"][mode],180,219,49,GOLD)
		cat(hero_frame(level) if mode==2 else 3,Vector2(704,234),98)
		if mode==2:
			label(CREDITS[z],180,263,19,PAPER)
			if z==4: label("onsound.eu  /  free-stock-music.com  /  See MUSIC.md",180,288,15,GOLD)
			elif z!=2: label("OpenGameArt.org",180,288,15,GOLD)
		else:
			label("Platform KOs count twice. Charge up, then find a portal.",180,271,18)
		label(["SPACE   /   RUN","","P   /   RESUME","SPACE   /   RETRY"][mode],180,329,24)

var effects := AudioStreamPlayer.new()

func wave(data):
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	wav.data = data
	return wav

func fx(start,finish):
	var data = PackedByteArray()
	data.resize(6174)
	for i in 3087:
		var u = i/22050.0
		data.encode_s16(i*2,int(4600*sin(TAU*u*lerpf(start,finish,u/0.28))*(1-u/0.14)))
	effects.stream = wave(data)
	if DisplayServer.get_name() != "headless": effects.play()

func _process(_dt):
	queue_redraw()

func play_attack(kind):
	if DisplayServer.get_name()=="headless" or t<next_call: return
	next_call = t+0.21
	channels[kind].play()
