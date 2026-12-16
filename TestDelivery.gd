extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var g = load("res://Delivery.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	assert(g.channels[g.HUH].stream.resource_path=="res://Asset/Audio/huh.wav")
	assert(absf(g.voices[g.HUH].get_length()-0.475)<0.01)
	print("PASS Huh recording ",g.voices[g.HUH].get_length())
	g.mode = 1
	if "--samples" in OS.get_cmdline_user_args():
		for k in g.voices: g.voices[k].save_to_wav("user://attack%d.wav"%k)
	g.best = 9999999
	g.switch_layer(1)
	assert(g.level==0)
	g.buffer = 0.12
	for i in 25: g._physics_process(1.0/60)
	assert(g.pos.y<395)
	g.arrive()
	for i in 50:
		g.fire()
		g._physics_process(1.0/60)
	assert(g.kills==1)
	assert(g.camera_x>0)
	g.arrive()
	g.pos = g.mobs[0].p-Vector2(0,61)
	g.speed.y = 200
	g._physics_process(0.01)
	assert(g.kills==1 and g.speed.y<0)
	g.shield = 0
	g.hazard(g.pos-Vector2(0,25),Vector2.ZERO,"milk")
	g._physics_process(0.01)
	assert(g.hp==4)
	var heights = {}
	for n in 6:
		var ledge = g.platform(n,0)
		heights[ledge.position.y] = true
		g.camera_x = ledge.position.x-285
		g.pos = Vector2(ledge.get_center().x,ledge.position.y-1)
		g.speed.y = 210
		g._physics_process(0.01)
		assert(g.pos.y==ledge.position.y)
	assert(heights.size()==6)
	g.camera_x = 0
	g.arrive()
	g.pos = Vector2(410,384)
	g.defeat(g.mobs[0])
	assert(g.energy()==2 and g.portals().is_empty())
	for j in 5:
		g.spawn_cat(835)
		g.defeat(g.mobs[0])
	assert(g.charge_age==0 and g.kills==6 and g.portals().is_empty())
	for zone in 5:
		g.level = zone
		for dir in [-1,1]:
			for trial in 15:
				g.camera_x = randf_range(-30000,30000)
				g.pos.x = g.camera_x+(285 if dir==1 else 675)
				g.speed.x = dir*145
				g.place_exits()
				assert(g.portals().is_empty())
				var first = g.exit_at(0)
				for j in range(-12,13):
					var gate = g.exit_at(j)
					var other = g.exit_at(j+1)
					var gap = absf(gate[0].x-other[0].x)
					assert(gap>990 and (j==-1 or gap<1770))
					if zone not in [2,4]: assert(gate[1]!=other[1])
					g.camera_x = gate[0].x-275
					assert(g.portals().has(gate))
				assert(first==g.exit_at(0))
	g.level = 0
	g.camera_x = 0
	print("PASS 150 maps, stable backtracking and separated portals")
	g.charge_age = 0.18
	g.spawn_cat(930)
	g.defeat(g.mobs[0])
	assert(g.charge_age==0.18)
	for track in g.TRACKS:
		assert(track.loop_mode==AudioStreamWAV.LOOP_FORWARD if track is AudioStreamWAV else track.loop)
		print(track.resource_path," ",track.get_length())
	assert(g.charged.stream.get_length()>1)
	print("PASS one charge per layer, five looping songs")
	g.arrive()
	g.gate_origin = 1
	g.gate_sign = 1
	g.back_origin = -6
	g.pos = Vector2(524,492)
	g.mobs.clear()
	g.kills = g.quota()
	g.charge_age = 1
	assert(g.portal_contact()==0)
	for j in 87:
		if j in [0,26]: g.buffer = 0.12
		g._physics_process(1.0/60)
		if g.slide>0: break
	assert(g.level==1 and g.slide>0)
	print("PASS ground blocked, double jump to high platform and launch")
	g.slide = 0
	g.level = 0
	g.stage = 0
	g.start_music(0,false)
	g.camera_x = 0
	g.arrive()
	for direction in [1,1,-1,-1,-1,-1,1,1]:
		g.kills = g.quota()
		var before = g.level
		g.charge_age = 1.0
		assert(g.portal_contact()==0)
		g.place_exits()
		for gate in [g.exit_at(0),g.exit_at(1)]:
			if gate[1]==direction:
				g.camera_x = gate[0].x-235
				g.pos = gate[0]+Vector2(0,27 if g.flying() else 43)
				break
		g.speed = Vector2.ZERO
		assert(g.portal_contact()==direction)
		g._physics_process(1.0/60)
		assert(g.level==[4,3,0,1,2][[4,3,0,1,2].find(before)+direction])
		assert(g.outgoing.stream==g.TRACKS[before] and g.music.stream==g.TRACKS[g.level])
		assert(g.slide>0 and g.shots.is_empty() and g.hazards.is_empty() and g.kills==0)
		var at = g.pos
		var old_best = g.best
		g.best = g.score
		var half = roundi(g.duration*30)
		assert(g.duration==(3.8 if 4 in [before,g.level] else 2.15))
		for j in half:
			g._physics_process(1.0/60)
			if before==3 and g.level==4 and j in [15,36,72,95,102]:
				await snap(g,"core%d"%j)
			if before==4 and j==36: await snap(g,"back36")
		assert(g.pos==at)
		assert(absf(g.music.volume_db-g.outgoing.volume_db)<1.0)
		g.muted = true
		g.mix_music()
		assert(g.music.volume_db < -80 and g.outgoing.volume_db < -80)
		g.muted = false
		g.mix_music()
		await snap(g,"flight%d-%d"%[g.previous_zone,g.level])
		for j in range(half+3):
			g._physics_process(1.0/60)
			if before==3 and g.level==4 and j in [19,45,78,98]:
				await snap(g,"core%d"%(j+half))
		g.best = old_best
		assert(g.slide==0 and not g.mixing and g.outgoing.volume_db < -70)
	assert(g.level==0)
	print("PASS fire, stomp, damage, six platforms, eight layer transitions")
	g.best = 0
	g.score = 0
	g.stage = 0
	g.travel = 0
	for zone in 5:
		g.camera_x = 0
		g.level = zone
		g.arrive()
		g.shield = 0
		var roster = g.CAST[zone]
		var unique = false
		for k in roster:
			var appearances = 0
			for group in g.CAST:
				if k in group: appearances += 1
			if appearances==1: unique = true
		assert(unique)
		for j in range(1,roster.size()): g.spawn_cat(900)
		var seen = []
		for m in g.mobs:
			assert(m.k not in seen)
			seen.append(m.k)
			var n = g.hazards.size()
			m.aim = g.pos-Vector2(0,25)
			m.clock = 1.455
			g.update_cat(m,0.01)
			assert(g.voices[m.k].get_length()>0)
			assert(m.k in roster and (m.k!=g.ALIEN or zone==2))
			if m.k in [g.SPIN,g.WINGS]:
				var start = m.p
				g.update_cat(m,0.1)
				assert(start.distance_to(m.p)>48)
			else: assert(g.hazards.size()>n)
		assert(g.hero_frame(zone) in (range(4) if zone==0 else range(52+zone*4,56+zone*4)))
		g.mobs.clear()
		g.hazards.clear()
		for j in 2:
			g.serial = 0
			g.spawn_cat(595+j*245)
			var m = g.mobs.back()
			m.k = [[g.KEYS,g.SMUDGE],[g.WINGS,g.BANANA],[g.MAXWELL,g.ALIEN],[g.COUGH,g.SPIN],[g.HISS,g.JAM]][zone][j]
			m.aim = g.pos-Vector2(0,25)
			m.clock = 1.455
			g.update_cat(m,0.01)
		for b in g.hazards:
			b.p += b.v*0.4+Vector2(0,b.g*0.08)
			b.v.y += b.g*0.4
		g.fire()
		g.shots[0][0].x += 110
		await snap(g,"play%d"%zone)
		g.kills = g.quota()
		g.charge_age = 0.19
		if zone==3 or zone==4:
			g.gate_origin = 1 if zone==3 else 0
			g.gate_sign = 1
		await snap(g,"gates%d"%zone)
		if zone==3:
			var spinner = g.mobs[1]
			var x = spinner.p.x
			g.update_cat(spinner,0.1)
			assert(absf(spinner.p.x-x)>50)
	print("Oiia ",g.voices[g.SPIN].get_length()," dance ",g.voices[g.TRIO].get_length())
	assert(absf(g.voices[g.SPIN].get_length()-0.32)<0.001 and absf(g.voices[g.TRIO].get_length()-0.30)<0.001)
	assert(absf(g.wind.stream.get_length()-g.FLIGHT)<0.001)
	print("PASS all 13 attacks, unique cats, costumes and short audio")
	for channel in g.channels.values(): channel.stop()
	g.level = 0
	g.arrive()
	g.best = 9999999
	var total = 0
	var moving = 0
	g.travel = 0
	var unlock = -1
	var passed = -1
	for i in 3600:
		var prior = g.kills
		if g.slide<=0: moving += 1
		if i%102==0 and unlock<0: g.buffer = 0.13
		if g.mobs.size(): g.fire(g.center(g.mobs[0]))
		g._physics_process(1.0/60)
		total += maxi(0,g.kills-prior)
		if g.charge_age>=0 and unlock<0:
			unlock = i
			print("Full at ",i/60.0,"s after ",g.kills," kills")
		if unlock>=0 and g.pos.x>g.exit_at(0)[0].x and passed<0:
			passed = i
			print("First gate passed at ",i/60.0,"s")
		if passed>=0 and g.pos.x>g.exit_at(1)[0].x:
			print("Next gate after ",(i-passed)/60.0,"s")
			break
	print("distance ",g.travel," HP ",g.hp," KOs ",total," journeys ",g.stage)
	assert(g.travel>moving*2.1 and total>=6 and g.hp>0 and passed>unlock and g.stage==0 and g.energy()>=g.quota() and g.pos.x>g.exit_at(1)[0].x)
	print("PASS combat + missed gate retains power")
	for channel in g.channels.values(): channel.stop()
	g.music.stop()
	g.outgoing.stop()
	g.charged.stop()
	g.wind.stop()
	g.effects.stop()
	await create_timer(0.25).timeout
	g.queue_free()
	await process_frame
	quit()

func snap(g,id):
	if DisplayServer.get_name()=="headless": return
	g.queue_redraw()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://"+id+".png")








