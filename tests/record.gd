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
	game.save = game.Profile.new()
	game.save.path = "user://recording.json"
	for i in 180:
		await physics_frame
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
		for i in 65:
			await physics_frame
	game.start(0)
	for i in 160:
		await physics_frame
	quit(failed)
