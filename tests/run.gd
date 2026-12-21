extends SceneTree
var game
var failed := 0
func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, title: String) -> void:
	print("PASS " if ok else "FAIL ",title)
	if not ok:
		failed += 1

func touch(i: int, active: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = game.centre(i)
	event.index = i
	event.pressed = active
	game._input(event)

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for locale in game.LANG:
		var resource = load("res://localization/words.%s.translation"%locale)
		var valid := true
		for key in game.TITLES.slice(1)+game.GOALS.slice(1)+game.LABELS.slice(2)+["PLAY","OLD","SHADOW","SEEN","RUNG","HUNT","WEAK","ALARM","ROPE","RETURN","CLUE","REN","HOME","VALLEY","HP","STA","COUNTER","FALLEN","PAUSED","VICTORY","ERROR_SAVE","SUBTITLE","COINS","RESUME","RETRY","NEXT","HINT"]:
			if resource.get_message(key).is_empty():
				valid=false
		check(valid,"translation "+locale)
	game.save = game.Profile.new()
	game.save.path = "user://test-%s.json"%Time.get_ticks_usec()
	game.start(1)
	for i in 5:
		await physics_frame
	for i in [1,2,3]:
		touch(i,true)
		await physics_frame
	await physics_frame
	check(game.hero.velocity.x>0 and game.hero.velocity.y>0 and game.hero.recovery>0,"multi-touch walk jump cut")
	game._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(game.mode=="paused" and game.touches.is_empty(),"pause releases touch")
	game.start(1)
	game.foes[0].position.x=1
	game.attack(3)
	game.foes[0].position.x=5
	for i in 12:
		await physics_frame
	check(game.foes[0].hp==40,"leaving range during wind-up evades the strike")
	game.start(1)
	game.hero.position=Vector3(15.6,1,0)
	game.attack(3)
	for i in 12:
		await physics_frame
	check(game.world.open and game.world.floor_body.collision_layer==0,"bridge stays closed while lowering")
	for i in 36:
		await physics_frame
	check(game.world.barrier.collision_layer==0 and game.world.floor_body.collision_layer==1,"bridge becomes traversable on landing")
	game.start(1)
	game.foes[0].position.x=1
	game.charge=.51
	game.attack(4)
	check(game.foes[0].hp==40,"wind-up causes no instant damage")
	for i in 20:
		await physics_frame
	check(game.foes.size()==2 and game.stamina==74,"charged hit")
	game.start(1)
	game.hero.guard = true
	game.guard_time=.4
	game.defend(game.foes[0])
	check(game.stamina==82 and game.hero.hp==100,"ordinary guard")
	game.start(1)
	game.hero.guard = true
	game.defend(game.foes[0])
	check(game.hero.hp==100 and game.counter>0 and game.focus==38,"parry")
	game.dodge = .12
	game.defend(game.foes[0])
	check(game.hero.hp==100 and game.focus==62,"perfect dodge")
	for stage in [1,3]:
		game.start(stage)
		var opponent = game.foes[1 if stage==1 else 0]
		if stage==1:
			game.hero.position=Vector3(12,1,0)
		opponent.position.x = game.hero.position.x+1.3
		game.attack(4)
		for i in 38:
			await physics_frame
		var health: int = opponent.hp
		game.attack(4)
		for i in 20:
			await physics_frame
		check(opponent.hp==health and game.hero.stun>0 and opponent.wind>0,"punish heavy repetition stage %d"%stage)
	game.start(1)
	game.foes[0].position.x=1
	game.focus=100
	game.attack(7)
	for i in 38:
		await physics_frame
	check(game.strikes==0 and game.focus==0 and game.foes.size()==2,"focus burst")
	for level in [1,2,3]:
		game.start(level)
		var jumps := [8.25] if level==1 else [5.9,10.6,16.0]
		for frame in 2400:
			await physics_frame
			if game.mode!="play":
				break
			var x: float = game.hero.position.x
			var dx := 100.0
			for e in game.foes:
				if absf(e.position.x-x)<absf(dx):
					dx = e.position.x-x
			game.held.clear()
			if absf(dx)<1.82 and (level!=2 or x<6 or x>18):
				if dx*game.hero.face<0 or absf(dx)>1.62:
					game.held[1 if dx>0 else 0]=true
				if game.hero.recovery<.08:
					game.press(3 if game.previous==4 else 4)
			elif level==1 and x>=15.13 and not game.world.open:
				game.press(3)
			elif level==2 and x>=14 and is_instance_valid(game.cage):
				game.press(3)
			else:
				game.held[1]=true
				if level!=3 and jumps.size() and x>=jumps[0] and game.hero.is_on_floor():
					game.press(2)
					jumps.pop_front()
		check(game.mode=="won","stage %d %s %s hp=%d"%[level,game.mode,game.hero.position,game.hero.hp])
	check(game.save.coins==1200 and game.save.finish(1) and game.save.coins==1200,"once-only rewards")
	var f := FileAccess.open(game.save.path,FileAccess.WRITE)
	f.store_string("{")
	f.close()
	game.save.coins=0
	game.save.read()
	check(game.save.coins==1200,"backup recovery")
	f = FileAccess.open(game.save.path,FileAccess.WRITE)
	f.store_string('{"version":1,"coins":-8,"cleared":1}')
	f.close()
	game.save.read()
	check(game.save.coins==0 and game.save.unlocked==2,"v1 import and negative clamp")
	game.free()
	await process_frame
	quit(1 if failed else 0)
