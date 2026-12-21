extends Node3D
const Fighter = preload("../characters/fighter.gd")
const Valley = preload("../environments/valley.gd")
const Profile = preload("../resources/profile.gd")
const KEYS := [KEY_A,KEY_D,KEY_SPACE,KEY_J,KEY_K,KEY_L,KEY_I,KEY_U]
const LABELS := ["◀","▶","JUMP","CUT","HEAVY","ROLL","GUARD","FOCUS"]
const TITLES := ["","MILL","BRIDGE","CAPTAIN"]
const GOALS := ["","FIRST","SECOND","THIRD"]
const LANG := ["en_GB","ar","pt_BR","ru","tr","zh_CN"]
const NAMES := ["English","العربية","Português","Русский","Türkçe","简体中文"]
var language := 0
var font := SystemFont.new()
var prefs := ConfigFile.new()
var sound := preload("../audio/sound.gd").new()
var save := Profile.new()
var world: Valley
var hero: Fighter
var foes: Array[Fighter] = []
var cam := Camera3D.new()
var ui := Control.new()
var level := 0
var mode := "menu"
var touches := {}
var held := {}
var stamina := 100.0
var focus := 0.0
var dodge := 0.0
var guard_time := 0.0
var counter := 0.0
var grace := 0.0
var air := true
var pending := -1
var buffer := 0.0
var charge := 0.0
var combo := 0
var previous := -1
var freeze := 0.0
var target := 0.0
var cage: Node3D
var strikes := 0
var impact:=Vector3.ZERO
var impact_left:=0.0
var last_heavy:=-10.0
var hurt := 0.0
var clock := 0.0

func _ready() -> void:
	add_child(sound)
	save.read()
	font.font_names = PackedStringArray(["Noto Sans","DejaVu Sans","Roboto"])
	if prefs.load("user://settings.cfg")==OK:
		language = LANG.find(prefs.get_value("ui","locale","en_GB"))
		language = maxi(0,language)
	TranslationServer.set_locale(LANG[language])
	add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 7.6
	cam.rotation.x = -.13
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.draw.connect(paint)
	start(0)

func start(id: int) -> void:
	clear_keys()
	if world:
		world.free()
	foes.clear()
	level = id
	mode = "menu" if id==0 else "play"
	world = Valley.new()
	add_child(world)
	world.build(id)
	hero = spawn(0,0)
	stamina = 100
	focus = 0
	previous = -1
	combo = 0
	strikes = 0
	freeze = 0
	dodge = 0
	counter = 0
	guard_time = 0
	grace = 0
	air = true
	hurt = 0
	clock = 0
	impact_left=0
	last_heavy=-10
	cage = null
	cam.size = 2.46 if id==0 else 5.85
	cam.position = Vector3(-.84 if id==0 else 1.75,2.35 if id==0 else 2.53,11)
	match id:
		0:
			hero.art.rotation.y = -.72
		1:
			spawn(1,6)
			spawn(2,13)
			spawn(4,19)
		2:
			spawn(3,4)
			spawn(4,22)
			cage = Node3D.new()
			world.add_child(cage)
			cage.position = Vector3(15,2,0)
			var prisoner := Fighter.Figure.new()
			cage.add_child(prisoner)
			prisoner.build(Color("4fd1ba"),.76)
			for i in 6:
				var bar := world.block(Vector3(14.25+.3*i,3,.65),Vector3(.09,2,.1),"2c2931")
				bar.reparent(cage)
		3:
			spawn(5,6)
	target = 22 if id==1 else 25
	if id in [1,2]:
		world.block(Vector3(target,1.55,-.6),Vector3(.22,3.1,.3),"d23529")
		world.block(Vector3(target,3,-.6),Vector3(2.5,.28,.4),"d23529")
	ui.queue_redraw()

func spawn(role: int, x: float) -> Fighter:
	var f := Fighter.new()
	world.add_child(f)
	f.setup(role,x,.02)
	if role:
		foes.append(f)
	return f

func clear_keys() -> void:
	touches.clear()
	held.clear()
	pending = -1
	buffer = 0
	charge = 0

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]:
		clear_keys()
		if mode=="play":
			mode = "paused"
			ui.queue_redraw()

func down(i: int) -> bool:
	return held.has(i) or touches.values().has(i)

func press(i: int) -> void:
	if i in [2,3,5,7]:
		pending = i
		buffer = .18
	if i==4:
		pending = -1
		charge = .01

func centre(i: int) -> Vector2:
	var s := ui.size
	return [Vector2(95,s.y-99),Vector2(225,s.y-99),s-Vector2(85,208),s-Vector2(93,85),s-Vector2(217,92),s-Vector2(333,90),s-Vector2(210,211),s-Vector2(332,210)][i]

func menu_rect(i: int) -> Rect2:
	return Rect2(76,312+i*79,414,64)

func _input(e: InputEvent) -> void:
	if e is InputEventScreenDrag and mode=="play":
		if e.index in touches and touches[e.index]<2:
			touches[e.index] = 0 if e.position.x<160 else 1
	if e is InputEventKey and not e.echo:
		if e.pressed and e.keycode==KEY_ESCAPE:
			mode = "paused" if mode=="play" else ("play" if mode=="paused" else mode)
			clear_keys()
		elif mode!="play" and e.pressed and e.keycode==KEY_ENTER:
			choose(0)
		elif mode=="play":
			var i := KEYS.find(e.keycode)
			if e.pressed:
				held[i] = true
				press(i)
			else:
				held.erase(i)
	if e is InputEventScreenTouch or (e is InputEventMouseButton and e.device!=-1):
		var finger: int = e.index if e is InputEventScreenTouch else -1
		touches.erase(finger)
		if not e.pressed:
			return
		var p: Vector2 = e.position
		if mode=="menu" and Rect2(76,24,310,60).has_point(p):
			language = (language+1)%LANG.size()
			TranslationServer.set_locale(LANG[language])
			prefs.set_value("ui","locale",LANG[language])
			prefs.save("user://settings.cfg")
			return
		if mode!="play":
			for i in 3:
				if menu_rect(i).has_point(p):
					choose(i)
		elif p.x>ui.size.x-92 and p.y<90:
			mode="paused"
			clear_keys()
		else:
			for i in 8:
				if p.distance_to(centre(i))<57:
					touches[finger] = i
					press(i)
					break

func choose(i: int) -> void:
	sound.play(3)
	if mode=="menu":
		if i<save.unlocked:
			start(i+1)
	elif i==1:
		start(0)
	elif i==0:
		if mode=="paused":
			mode="play"
		elif mode=="won":
			start(level+1 if level<3 else 0)
		else:
			start(level)

func gain(n: float) -> void:
	focus = minf(100,focus+n)

func attack(action: int) -> void:
	var special := action>=7
	var heavy := action==4
	var repeated:=heavy and previous==4 and clock-last_heavy<1.2
	if heavy:
		last_heavy=clock
	var charged := heavy and charge>=.48
	var cost := 0 if special else (26 if heavy else 11)
	if stamina<cost or (action==7 and focus<100):
		return
	sound.play(0)
	stamina -= cost
	if special:
		focus = 0
		strikes = 2 if action==7 else strikes
	combo = (combo+1)%3 if hero.flash>0 else 0
	hero.flash = .5
	hero.recovery = .52 if heavy else .29
	var reach := 3.1 if special else (2.4 if heavy or dodge>0 else hero.reach)
	var power := 54 if charged else (32 if heavy else 14+combo*3)
	if counter>0 or dodge>0 or not hero.is_on_floor():
		power += 12
	if special:
		power = 20
		hero.recovery = .14
	for enemy in foes:
		if not hero.close_to(enemy,reach):
			continue
		impact=enemy.position+Vector3.UP*1.13
		impact_left=.19
		if repeated and enemy.kind in [2,5] and not charged and counter<=0:
			hero.damage(0,-hero.face,.26)
			enemy.stun=0
			enemy.recovery=0
			enemy.wind=.34
			enemy.face=-hero.face
			sound.play(2)
			break
		if enemy.guard and not heavy and not special and counter<=0:
			hero.recovery = .45
			continue
		if enemy.guard:
			gain(22)
		enemy.damage(power,hero.face,.1 if enemy.kind==5 and not heavy else (.72 if heavy else .27))
		if not special:
			gain(6 if previous==action else 17)
		sound.play(1)
		freeze = .053
	if is_instance_valid(cage) and absf(hero.position.x-15)<1.8 and hero.position.y>1:
		cage.free()
		gain(25)
	counter = 0
	previous = action

func defend(enemy: Fighter) -> void:
	if dodge>0 or strikes>0:
		gain(24)
	elif hero.guard and hero.face!=enemy.face and guard_time<=.17:
		enemy.damage(0,hero.face,1)
		sound.play(2)
		gain(38)
		counter = .78
	elif hero.guard and hero.face!=enemy.face and stamina>=18:
		stamina -= 18
	else:
		hero.damage([0,12,16,14,10,21][enemy.kind],enemy.face,.32)
		sound.play(1)
		hurt = .32
		focus = maxf(0,focus-15)
		strikes = 0
		freeze = .062

func _physics_process(dt: float) -> void:
	world.advance(dt if mode in ["play","menu"] else 0,cam.position.x)
	ui.queue_redraw()
	if mode=="menu":
		clock += dt
		hero.art.pose(dt,0,0,false)
		cam.position.x = -.84+.06*sin(clock)
		return
	if mode!="play":
		return
	if freeze>0:
		freeze -= dt
		return
	clock += dt
	impact_left=maxf(0,impact_left-dt)
	hurt = maxf(0,hurt-dt)
	dodge = maxf(0,dodge-dt)
	counter = maxf(0,counter-dt)
	buffer -= dt
	grace -= dt
	if hero.is_on_floor():
		grace = .11
		air = true
	var axis := int(down(1))-int(down(0))
	hero.guard = down(6) and hero.stun<=0 and dodge<=0 and hero.recovery<=0
	guard_time = guard_time+dt if hero.guard else 0.0
	if charge>0 and not down(4) and buffer<=0 and pending==4:
		charge = 0
	if charge>0:
		if down(4):
			charge += dt
		else:
			pending = 4
			buffer = .16
	if hero.stun<=0:
		if axis and dodge<=0 and strikes==0:
			hero.face = axis
		hero.velocity.x = axis*(1.6 if hero.guard or charge>0 else 5.1)
		if hero.recovery<=0 and not hero.guard:
			stamina = minf(100,stamina+dt*26)
		if strikes>0 and hero.recovery<=0:
			attack(8)
			strikes -= 1
		elif buffer>0 and strikes==0:
			if pending==2 and (grace>0 or air):
				if grace<=0:
					air = false
				grace = 0
				hero.velocity.y = 9
				buffer = 0
			elif pending==5 and stamina>=19 and dodge<=0 and hero.recovery<.23:
				stamina -= 19
				dodge = .26
				buffer = 0
			elif pending in [3,4,7] and hero.recovery<=0 and not hero.guard:
				attack(pending)
				charge = 0
				buffer = 0
		if dodge>0:
			hero.velocity.x = hero.face*9.3
	hero.tick(dt)
	hero.position.x = clampf(hero.position.x,-2,11 if level==3 else target+1)
	var slot := true
	for f in foes.duplicate():
		var enemy: Fighter = f
		if enemy.hp<=0 or enemy.position.y< -3:
			foes.erase(enemy)
			enemy.queue_free()
			continue
		if enemy.think(hero,dt,slot):
			defend(enemy)
		if enemy.wind>0:
			slot = false
		enemy.tick(dt)
		if level==3:
			enemy.position.x = clampf(enemy.position.x,-2,11)
	cam.position.x = lerpf(cam.position.x,hero.position.x+1.35,dt*6)+hurt*.1*sin(clock*80)
	cam.position.y = lerpf(cam.position.y,2.53+maxf(0,hero.position.y)*.57,dt*5)
	if hero.hp<=0 or hero.position.y< -3:
		mode="lost"
	elif (level==3 and foes.is_empty()) or (hero.position.x>=target and ((level==1 and foes.is_empty()) or (level==2 and not is_instance_valid(cage)))):
		mode = "won" if save.finish(level) else "error"
	if mode!="play":
		clear_keys()

func label(at: Vector2, value: String, px:=22, tint:=Color.WHITE) -> void:
	var limit := (290 if at.y>=310 and at.y<=555 else 406) if mode!="play" else 608
	while px>11 and font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>limit:
		px -= 1
	ui.draw_string(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,tint)

func slash_panel(r: Rect2, col: Color, slope:=13.0) -> void:
	var p:=r.position
	var end:=r.end
	ui.draw_colored_polygon(PackedVector2Array([p+Vector2(slope,0),Vector2(end.x,p.y),end-Vector2(slope,0),Vector2(p.x,end.y)]),col)

func glyph(c: Vector2, points: Array, tint: Color, w:=3.5) -> void:
	var line:=PackedVector2Array()
	for i in range(0,points.size(),2):
		line.append(c+Vector2(points[i],points[i+1]))
	ui.draw_polyline(line,tint,w,true)

func button_icon(i: int, c: Vector2, col: Color) -> void:
	match i:
		0,1:
			var d:=1 if i==1 else -1
			glyph(c,[-7*d,-19,10*d,0,-7*d,19],col,6)
		2:
			glyph(c,[-19,1,0,-17,19,1],col,5)
			glyph(c,[-14,16,0,3,14,16],col)
		3,4:
			glyph(c,[-8,5,14,-19,23,-23,19,-12,-4,9],col,4)
			glyph(c,[-15,-2,3,16],col,4)
			glyph(c,[-5,7,-19,21],col,5)
			if i==4:
				glyph(c,[-21,-9,-24,-23,-11,-19,11,5],col)
				glyph(c,[3,16,15,3],col)
				glyph(c,[9,10,21,21],col,5)
		5:
			for x in [-10,5]:
				glyph(c,[x-7,-15,x+7,0,x-7,15],col,5)
		6:
			glyph(c,[-17,-15,0,-21,17,-15,15,4,9,14,0,21,-9,14,-15,4,-17,-15],col)
			glyph(c,[0,-13,0,12],col)
		7:
			for k in 4:
				var a:=k*PI*.5
				var shape:=PackedVector2Array()
				for v in [Vector2(0,-6),Vector2(10,-24),Vector2(5,-9),Vector2(10,-2)]:
					shape.append(c+v.rotated(a))
				ui.draw_colored_polygon(shape,col)
			ui.draw_circle(c,3,col)

func paint() -> void:
	var gold:=Color("ffce79")
	var dark:=Color("0b131bea")
	var ivory:=Color("fff4d9")
	if mode!="play":
		for i in 90:
			ui.draw_rect(Rect2(i*9,0,9.1,ui.size.y),Color(.016,.048,.072,.98*(1.0-smoothstep(.26,.92,i/90.0))))
		if mode=="menu":
			label(Vector2(78,62),"‹   "+NAMES[language]+"   ›",18,ivory)
		ui.draw_line(Vector2(78,117),Vector2(127,117),gold,2)
		label(Vector2(144,123),tr("VALLEY"),17,gold)
		if mode=="menu":
			var title_font:=ThemeDB.fallback_font
			ui.draw_string(title_font,Vector2(72,213),"SHINOVARO",HORIZONTAL_ALIGNMENT_LEFT,-1,75,ivory)
		else:
			label(Vector2(72,213),tr({"lost":"FALLEN","paused":"PAUSED","won":"VICTORY","error":"ERROR_SAVE"}[mode]),56,ivory)
		label(Vector2(79,255),tr("SUBTITLE"),23,gold)
		ui.draw_arc(Vector2(387,247),9,0,TAU,22,gold,3,true)
		label(Vector2(406,254),str(save.coins),20,ivory)
		for i in (save.unlocked if mode=="menu" else 2):
			var r:=menu_rect(i)
			var active: bool=i==0
			slash_panel(r,Color("bd321d") if active else Color("102432ea"))
			slash_panel(Rect2(r.position,Vector2(18,64)),gold)
			var title:String=tr(TITLES[i+1]) if mode=="menu" else tr("VALLEY" if i else {"paused":"RESUME","lost":"RETRY","won":"NEXT","error":"RETRY"}[mode])
			if mode=="menu":
				label(r.position+Vector2(29,41),"0%d"%(i+1),19,gold)
			label(r.position+Vector2(73,41),title,20,ivory)
			glyph(r.position+Vector2(380,32),[-4,-7,3,0,-4,7],gold,2)
		label(Vector2(78,632),tr("HINT"),16,ivory)
		return
	var origin:=Vector2(62,58)
	ui.draw_circle(origin,39,dark)
	ui.draw_arc(origin,37,0,TAU,56,gold,2,true)
	button_icon(7,origin,gold)
	for i in 3:
		var y:=32+i*20
		var value:float=[hero.hp,stamina,focus][i]
		var span:float=[237,196,154][i]
		slash_panel(Rect2(92,y,span+6,17),dark,6)
		if value>0:
			slash_panel(Rect2(95,y+3,span*value*.01,11),[Color("fa4936"),gold,Color("39e4dc")][i],minf(5,span*value*.005))
	if clock<3.7:
		var text:=tr(GOALS[level])
		slash_panel(Rect2(358,22,651,46),dark)
		label(Vector2(380,52),text,18,ivory)
	ui.draw_circle(Vector2(ui.size.x-53,53),30,dark)
	for offset in [-5,5]:
		ui.draw_line(Vector2(ui.size.x-53+offset,44),Vector2(ui.size.x-53+offset,62),ivory,4)
	for e in foes:
		var p:=cam.unproject_position(e.position+Vector3.UP*(2.51 if e.kind==5 else 2.04))
		slash_panel(Rect2(p.x-42,p.y,84,9),dark,3)
		slash_panel(Rect2(p.x-40,p.y+2,80.*e.hp/[100,40,55,32,36,170][e.kind],5),Color("ff6342"),2)
		if e.wind>0 or e.guard:
			ui.draw_circle(p+Vector2.UP*23,16,Color("a62a1a") if e.wind>0 else dark)
			label(p+Vector2(-4,-16),"!" if e.wind>0 else "◆",19,ivory)
	for i in 8:
		var c:=centre(i)
		var prime:=i==3 or (i==7 and focus>=100)
		var r:=51 if prime else 43
		var col:=gold if prime else ivory
		ui.draw_circle(c,r,Color("b6341cee") if down(i) or prime else Color("071721b8"))
		ui.draw_arc(c,r-3,.08,TAU-.08,48,col,2 if prime else 1,true)
		button_icon(i,c,col)
		if i>=2 and clock<4.5:
			ui.draw_string(font,c+Vector2(-50,68),tr(LABELS[i]),HORIZONTAL_ALIGNMENT_CENTER,100,14,ivory)
		if i==4 and charge>0:
			ui.draw_arc(c,46,0,TAU*minf(1,charge/.48),36,gold,5,true)
	if counter>0:
		label(cam.unproject_position(hero.position+Vector3.UP*2.1),tr("COUNTER"),18,gold)
	if hero.flash>.31:
		var point:=cam.unproject_position(hero.position+Vector3.UP*1.12)
		var a:=-1.1 if hero.face>0 else PI-1.1
		for j in 3:
			ui.draw_arc(point,ui.size.y*(.26+j*.012),a+j*.23,a+1.55,24,Color(1,.94,.71,(hero.flash-.31)*(4-j)),4-j,true)
	if impact_left>0:
		var at:=cam.unproject_position(impact)
		for i in 11:
			var v:=Vector2.RIGHT.rotated(i*2.4)
			var p:=at+v*(1-impact_left/.19)*(45+6*i)
			ui.draw_line(p,p+v*(12+i),Color(1,.82,.41,impact_left/.19),3,true)
