extends SceneTree
var g
var failed:=false
func _initialize()->void:
	call_deferred("run")
func check(ok:bool,msg:String)->void:
	print("PASS " if ok else "FAIL ",msg)
	if not ok:
		failed=true
func run()->void:
	g=load("res://scenes/main.tscn").instantiate()
	root.add_child(g)
	g.save=g.Profile.new()
	g.save.path="user://pass-test.json"
	var movie:=OS.get_cmdline_user_args().has("movie")
	if not movie:
		var tap:=InputEventScreenTouch.new()
		tap.index=1
		tap.position=g.home_rect(0).get_center()
		tap.pressed=true
		g._input(tap)
		check(g.mode=="menu" and g.pressed_row==0,"press gives feedback before play")
		var swipe:=InputEventScreenDrag.new()
		swipe.index=1
		swipe.position=Vector2.ZERO
		g._input(swipe)
		tap.pressed=false
		g._input(tap)
		check(g.mode=="menu" and g.pressed_row==-1,"drag out cancels play")
		tap.pressed=true
		g._input(tap)
		tap.pressed=false
		g._input(tap)
		check(g.mode=="play" and g.mission!=null,"release starts the mill")
		await physics_frame
		var touch:=InputEventScreenTouch.new()
		touch.index=2
		touch.position=Vector2(150,g.ui.size.y-182)
		touch.pressed=true
		g._input(touch)
		await physics_frame
		check(g.hero.velocity.x>4 and absf(g.hero.velocity.z)<.1,"push stick up to advance")
		var drag:=InputEventScreenDrag.new()
		drag.index=2
		drag.position=Vector2(85,g.ui.size.y-117)
		g._input(drag)
		await physics_frame
		check(g.hero.velocity.z< -4 and absf(g.hero.velocity.x)<.1,"drag stick left into reeds")
		g._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
		check(g.mission.stick==Vector2.ZERO and g.mode=="paused","suspend clears 3D stick")
		g.choose(1)
		check(g.mode=="menu","return to menu from pass")
	if movie:
		for j in 155:
			await physics_frame
	for stealth in ([false] if OS.get_cmdline_user_args().has("alarm") else [true,false]):
		g.start(0)
		g.choose(0)
		await physics_frame
		var m=g.mission
		var pause:=0
		var frame:=0
		var did_climb:=false
		for i in 1900:
			await physics_frame
			frame=i
			if g.mode!="play":
				break
			var h=g.hero
			var x:float=h.position.x
			var z:float=h.position.z
			g.held.clear()
			var opponent=m.nearest(2.12)
			if i%100==0:
				print(i," ",h.position," ",m.goal," ",h.hp)
			if opponent and not m.ascent:
				if opponent.wind>0 and opponent.wind<.14 and h.recovery<.03:
					g.held[6]=true
				elif h.recovery<.055:
					g.press(7 if g.focus>=100 else (3 if g.previous==4 else 4))
			elif not m.climbed:
				if m.ascent:
					did_climb=true
				elif (stealth or x>10) and z> -2.66:
					g.held[0]=true
				else:
					g.held[8]=true
			elif not stealth and pause<220:
				pause+=1
			else:
				if z<-.3:
					g.held[1]=true
				g.held[8]=true
		check(m.detected!=stealth,"sentry detection")
		check(did_climb and m.climbed,"scaled the mill")
		check(m.caught if stealth else m.escaped,"courier outcome")
		var expected = ["SENTRY_CLEAR","COURIER_STOP"] if stealth else ["SENTRY_ALERT","COURIER_FLED"]
		check(m.result_keys()==expected,"mill victory recap")
		check(g.mode=="won","bridge duel %d %s %s"%[frame,g.mode,g.hero.position])
		if movie:
			for j in 105:
				await physics_frame
			break
	g.free()
	await process_frame
	quit(1 if failed else 0)
