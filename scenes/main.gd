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
var menu_finger:=-2
var pressed_row:=-1
var title_face:=SystemFont.new()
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
const Gorge=preload("res://environments/gorge.gd")
const PassMission=preload("res://levels/pass.gd")
const TITLE_ART=preload("res://assets/title.png")
var mission:PassMission
var hit_delay:=-1.0
var queued_hit:Callable
var advance_left:=0.0
var trail:=PackedVector3Array()
var mode := "menu"
var touches := {}
var stick_id:=-2
var stick_axis:=0.0
var miller:Node3D
var fallen:Array[Fighter]=[]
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
	title_face.font_names=PackedStringArray(["Noto Serif","DejaVu Serif","serif"])
	title_face.font_weight=700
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
	fallen.clear()
	level = id
	hit_delay=-1
	queued_hit=Callable()
	advance_left=0
	trail.clear()
	mode = "menu" if id==0 else "play"
	mission=null
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.rotation=Vector3(-.13,0,0)
	world = Gorge.new() if id==4 else Valley.new()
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
		4:
			mission=PassMission.new()
			mission.enter(self)
		0:
			world.visible=false
		1:
			spawn(1,6)
			spawn(2,14)
			foes[-1].position.y=1.03
			spawn(4,25)
		2:
			spawn(3,4)
			spawn(4,22)
			cage = Node3D.new()
			world.add_child(cage)
			cage.position = Vector3(15,2,0)
			var prisoner := Fighter.Figure.new()
			cage.add_child(prisoner)
			prisoner.build(Color("4fd1ba"),.76,1)
			prisoner.weapon.visible=false
			prisoner.scale=Vector3.ONE*.82
			for i in 6:
				var bar := world.block(Vector3(14.25+.3*i,3,.65),Vector3(.09,2,.1),"2c2931")
				bar.reparent(cage)
		3:
			spawn(5,6)
			miller=Node3D.new()
			world.add_child(miller)
			miller.position=Vector3(8,0,-.63)
			var captive:=Fighter.Figure.new()
			miller.add_child(captive)
			captive.build(Color.WHITE,.85,3)
			captive.weapon.visible=false
			captive.look=-1
			captive.pose(.1,0,0,false)
			for i in 6:
				var grille:=world.block(Vector3(7.34+i*.26,1,-.21),Vector3(.054,2,.055),"263643")
				grille.reparent(miller)
			world.block(Vector3(8,2,-.6),Vector3(1.62,.13,1.25),"2c1919")
	target = 28 if id==1 else 25
	if id==2:
		for x in [5,10,15,21]:
			var y:=2.8 if x==15 else (1.9 if x==10 else .82)
			for d in [-1,1]:
				world.block(Vector3(x,y,-1.12),Vector3(.085,.47,.084),"df2117",false,d*.58)
	if id in [1,2]:
		world.block(Vector3(target,1.55,-.6),Vector3(.22,3.1,.3),"d23529")
		world.block(Vector3(target,3,-.6),Vector3(2.5,.28,.4),"d23529")
	ui.queue_redraw()

func spawn(role: int, x: float) -> Fighter:
	var f := Fighter.new()
	world.add_child(f)
	f.setup(role,x,.02)
	if level in [1,2,3]: f.equip(false)
	if role:
		foes.append(f)
	return f

func clear_keys() -> void:
	menu_finger=-2
	pressed_row=-1
	touches.clear()
	if mission:
		mission.stick=Vector2.ZERO
	stick_id=-2
	stick_axis=0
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
	var s:=ui.size
	return [Vector2(88,s.y-117),Vector2(212,s.y-117),s-Vector2(72,246),s-Vector2(110,111),s-Vector2(192,238),s-Vector2(251,95),s-Vector2(319,200),s-Vector2(433,102)][i]

func steer(p:Vector2)->void:
	var x:=p.x
	if mission:
		mission.stick=((p-Vector2(150,ui.size.y-117))/66).limit_length()
		if mission.stick.length()<.15:
			mission.stick=Vector2.ZERO
	stick_axis=clampf((x-150)/62,-1,1)
	touches[stick_id]=-1 if absf(stick_axis)<.16 else (0 if stick_axis<0 else 1)

func menu_rect(i: int) -> Rect2:
	return Rect2(76,312+i*79,414,64)

func home_rect(i:int)->Rect2:
	var offset:=Vector2(maxf(62,ui.size.x*.058),(ui.size.y-720)*.5)
	if i==0: return Rect2(offset+Vector2(0,245),Vector2(410,80))
	if i==4: return Rect2(offset+Vector2(0,600),Vector2(245,62))
	return Rect2(offset+Vector2(0,386+(i-1)*63),Vector2(410,58))

func row_at(p:Vector2)->int:
	if mode=="menu":
		if home_rect(4).has_point(p): return 4
		for i in save.unlocked+1:
			if home_rect(i).has_point(p): return i
	else:
		for i in 2:
			if menu_rect(i).has_point(p): return i
	return -1

func menu_pointer(finger:int,p:Vector2,pressed:bool,cancelled:bool)->void:
	if pressed and menu_finger==-2:
		pressed_row=row_at(p)
		if pressed_row>=0: menu_finger=finger
	elif not pressed and menu_finger==finger:
		var row:=pressed_row
		menu_finger=-2
		pressed_row=-1
		if cancelled or row<0 or row!=row_at(p): return
		if row==4:
			sound.play(3)
			language=(language+1)%LANG.size()
			TranslationServer.set_locale(LANG[language])
			prefs.set_value("ui","locale",LANG[language])
			prefs.save("user://settings.cfg")
		else:
			choose(row)

func _input(e: InputEvent) -> void:
	if mode!="play" and (e is InputEventScreenDrag or e is InputEventMouseMotion):
		var id:int=e.index if e is InputEventScreenDrag else -1
		if id==menu_finger and pressed_row!=row_at(e.position): pressed_row=-1
		return
	if e is InputEventScreenDrag and mode=="play":
		if e.index==stick_id:
			steer(e.position)
	if e is InputEventMouseMotion and stick_id==-1 and mode=="play":
		steer(e.position)
	if e is InputEventKey and not e.echo:
		if e.pressed and e.keycode==KEY_ESCAPE:
			mode = "paused" if mode=="play" else ("play" if mode=="paused" else mode)
			clear_keys()
		elif mode!="play" and e.pressed and e.keycode==KEY_ENTER:
			choose(0)
		elif mode=="play":
			var i := KEYS.find(e.keycode)
			if e.keycode==KEY_W: i=8
			if e.keycode==KEY_S: i=9
			if e.pressed:
				held[i] = true
				press(i)
			else:
				held.erase(i)
	if e is InputEventScreenTouch or (e is InputEventMouseButton and e.device!=-1):
		var finger: int = e.index if e is InputEventScreenTouch else -1
		touches.erase(finger)
		if finger==stick_id and mission:
			mission.stick=Vector2.ZERO
		if finger==stick_id:
			stick_id=-2
			stick_axis=0
		var p:Vector2=e.position
		if mode!="play":
			if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT: return
			menu_pointer(finger,p,e.pressed,e.canceled)
			return
		if not e.pressed: return
		if p.x>ui.size.x-92 and p.y<90:
			mode="paused"
			clear_keys()
		else:
			if p.distance_to(Vector2(150,ui.size.y-117))<=111 and stick_id==-2:
				stick_id=finger
				steer(p)
				return
			for i in range(2,8):
				if p.distance_to(centre(i))<(69 if i==3 else 55):
					touches[finger] = i
					press(i)
					break

func choose(i: int) -> void:
	sound.play(3)
	if mode=="menu":
		if i==0:
			start(4)
		elif i<=save.unlocked:
			start(i)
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
	hero.art.swing(4 if special else (3 if heavy else combo),.29 if special else (.56 if heavy else .34))
	hero.recovery = .52 if heavy else .29
	var reach := 3.1 if special else (2.4 if heavy or dodge>0 else hero.reach)
	var power := 54 if charged else (32 if heavy else 14+combo*3)
	if counter>0 or dodge>0 or not hero.is_on_floor():
		power += 12
	if special:
		power = 20
		hero.recovery = .14
	hit_delay=.27 if heavy else (.084 if special else [.13,.085,.11][combo])
	advance_left=.14 if heavy else .075
	queued_hit=resolve.bind(action,reach,power,charged,repeated,counter>0)
	trail.clear()

func resolve(action:int,reach:float,power:int,charged:bool,repeated:bool,riposte:bool)->void:
	var heavy:=action==4
	var special:=action>=7
	for enemy in foes:
		if (mission and enemy==mission.courier) or not hero.close_to(enemy,reach):
			continue
		impact=enemy.position+Vector3.UP*1.13
		impact_left=.19
		if repeated and enemy.kind in [2,5] and not charged and not riposte:
			hero.damage(0,-hero.face,.26)
			enemy.stun=0
			enemy.recovery=0
			enemy.wind=.34
			enemy.face=-hero.face
			sound.play(2)
			break
		if enemy.guard and not heavy and not special and not riposte:
			hero.recovery = .45
			continue
		if enemy.guard:
			gain(22)
		if mission and enemy==mission.captain and enemy.wind>0 and not riposte and not charged:
			enemy.hp=maxi(0,enemy.hp-roundi(power*.48))
		else:
			enemy.damage(power,hero.face,.1 if enemy.kind==5 and not heavy else (.72 if heavy else .27))
			if mission:
				enemy.velocity=hero.heading*3.2
		if not special:
			gain(6 if previous==action else 17)
		sound.play(1)
		freeze = .053
	if level==1 and not world.open and hero.position.y>.61 and hero.face>0 and hero.position.x+reach>=16.7:
		world.sever()
		gain(25)
		sound.play(2)
		impact=Vector3(16.68,1.84,0)
		impact_left=.19
	if is_instance_valid(cage) and absf(hero.position.x-15)<1.8 and hero.position.y>1:
		cage.free()
		gain(25)
	counter = 0
	previous = action

func defend(enemy: Fighter) -> void:
	if dodge>0 or strikes>0:
		gain(24)
	elif hero.guard and (hero.heading.dot(enemy.heading)<-.25 if mission else hero.face!=enemy.face) and guard_time<=.17:
		enemy.damage(0,hero.face,1)
		sound.play(2)
		gain(38)
		counter = .78
	elif hero.guard and (hero.heading.dot(enemy.heading)<-.25 if mission else hero.face!=enemy.face) and stamina>=18:
		stamina -= 18
	else:
		hero.damage([0,12,16,14,10,21][enemy.kind],enemy.face,.32)
		sound.play(1)
		hurt = .32
		focus = maxf(0,focus-15)
		strikes = 0
		freeze = .062

func _physics_process(dt: float) -> void:
	if mode!="menu": world.advance(dt if mode=="play" else 0,cam.position.x)
	ui.queue_redraw()
	if mode=="menu":
		clock += dt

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
	var axis := 0 if mission else int(down(1))-int(down(0))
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
	if hero.stun>0:
		queued_hit=Callable()
		hit_delay=-1
		advance_left=0
	if hero.stun<=0 and (not mission or mission.ascent==0):
		if hit_delay>=0:
			hit_delay-=dt
			if hit_delay<0:
				queued_hit.call()
				queued_hit=Callable()
		if axis and hit_delay<0 and dodge<=0 and strikes==0:
			hero.face = axis
		var strength:=absf(stick_axis) if stick_id!=-2 else 1.0
		hero.velocity.x = axis*(1.6 if hero.guard or charge>0 else 5.1)*strength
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
		if advance_left>0:
			advance_left-=dt
			var distance:=10.0
			for foe in foes:
				if hero.close_to(foe,3.0):
					distance=minf(distance,absf(hero.position.x-foe.position.x))
			if distance>1.13:
				hero.velocity.x=hero.face*4.0
		if dodge>0:
			hero.velocity.x = hero.face*9.3
	hero.art.dodge=dodge>0 and hit_delay<0 and hero.art.action_left<=0
	hero.art.charging=charge>.12
	if mission:
		mission.control(dt)
	else:
		hero.tick(dt)
	if hero.art.action_left>0:
		trail.append(hero.art.tip.global_position)
		if trail.size()>6:
			trail.remove_at(0)
	else:
		trail.clear()
	if not mission:
		hero.position.x = clampf(hero.position.x,-2,11 if level==3 else target+1)
	for body in fallen.duplicate():
		body.art.animator.advance(dt)
		body.flash-=dt
		if body.flash<=0:
			fallen.erase(body)
			body.queue_free()
	var slot := not foes.any(func(other:Fighter)->bool: return other.wind>0)
	for f in foes.duplicate():
		var enemy: Fighter = f
		if enemy.hp<=0 or enemy.position.y< -3:
			foes.erase(enemy)
			enemy.art.play_clip("Death_A",.62,.045,true)
			enemy.flash=.66
			fallen.append(enemy)
			continue
		if (mission.enemy_turn(enemy,dt,slot) if mission else enemy.think(hero,dt,slot)):
			defend(enemy)
		if enemy.wind>0:
			slot = false
		enemy.tick(dt)
		if level==1:
			if enemy.kind==2:
				enemy.position.x=clampf(enemy.position.x,11.3,16.6)
			if enemy.kind==4:
				enemy.position.x=maxf(22.86,enemy.position.x)
		if level==3:
			enemy.position.x = clampf(enemy.position.x,-2,11)
	if mission:
		mission.finish_frame(dt)
		return
	cam.position.x = lerpf(cam.position.x,hero.position.x+(1.12 if hero.face==1 else -.7),dt*5)+hurt*.1*sin(clock*80)
	cam.position.y = lerpf(cam.position.y,2.53+maxf(0,hero.position.y)*.57,dt*5)
	if hero.hp<=0 or hero.position.y< -3:
		mode="lost"
	elif (level==3 and foes.is_empty()) or (hero.position.x>=target and ((level==1 and foes.is_empty()) or (level==2 and not is_instance_valid(cage)))):
		mode = "won" if save.finish(level) else "error"
		if level==3 and is_instance_valid(miller):
			for grille in miller.get_children().slice(1):
				grille.queue_free()
			cam.position.x=5.6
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
	if mode=="menu":
		draw_home(gold,ivory,dark)
		return
	if mode!="play":
		for i in 90:
			ui.draw_rect(Rect2(i*9,0,9.1,ui.size.y),Color(.016,.048,.072,.98*(1.0-smoothstep(.26,.92,i/90.0))))
		label(Vector2(78,123),tr("VALLEY"),17,gold)
		label(Vector2(72,213),tr({"lost":"FALLEN","paused":"PAUSED","won":"VICTORY","error":"ERROR_SAVE"}[mode]),56,ivory)
		label(Vector2(79,255),tr("SUBTITLE"),23,gold)
		ui.draw_arc(Vector2(387,247),9,0,TAU,22,gold,3,true)
		label(Vector2(406,254),str(save.coins),20,ivory)
		for i in 2:
			var r:=menu_rect(i)
			if pressed_row==i: r=r.grow(-4)
			var active: bool=i==0
			slash_panel(r,Color("bd321d") if active else Color("102432ea"))
			slash_panel(Rect2(r.position,Vector2(18,64)),gold)
			var title:String=tr("VALLEY" if i else {"paused":"RESUME","lost":"RETRY","won":"NEXT","error":"RETRY"}[mode])
			label(r.position+Vector2(73,41),title,20,ivory)
			glyph(r.position+Vector2(380,32),[-4,-7,3,0,-4,7],gold,2)
		if mode=="won" and mission:
			var results: Array[String] = mission.result_keys()
			label(Vector2(79,505),tr(results[0]),20,ivory if mission.detected else gold)
			label(Vector2(79,541),tr(results[1]),20,gold if mission.caught else ivory)
		label(Vector2(78,632),tr((["","CLUE","REN","HOME","VICTORY"][level]) if mode=="won" else "HINT"),16,ivory)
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
	if mission:
		slash_panel(Rect2(358,22,651,46),dark)
		label(Vector2(380,52),tr(mission.goal),18,ivory)
		if mission.spotted>0 and not mission.detected:
			ui.draw_rect(Rect2(483,72,360*mission.spotted,5),gold)
	elif level==1 and not world.open and hero.position.x>10:
		var lock_pos:=cam.unproject_position(Vector3(16.84,2.67,0))
		glyph(lock_pos+Vector2(0,sin(clock*6)*6),[-13,-10,0,2,13,-10],gold,5)
		slash_panel(Rect2(358,22,651,46),dark)
		label(Vector2(380,52),tr("ROPE"),18,gold)
	elif clock<3.7 or (level==1 and hero.position.x>25 and not foes.is_empty()):
		var text:=tr("FIRST" if clock>=3.7 else ["","RETURN","SECOND","REN"][level])
		slash_panel(Rect2(358,22,651,46),dark)
		label(Vector2(380,52),text,18,ivory)
	ui.draw_circle(Vector2(ui.size.x-53,53),30,dark)
	for offset in [-5,5]:
		ui.draw_line(Vector2(ui.size.x-53+offset,44),Vector2(ui.size.x-53+offset,62),ivory,4)
	for e in foes:
		if mission and ((e==mission.sentry and not mission.detected) or cam.is_position_behind(e.position) or e.position.distance_to(hero.position)>8 or e==mission.courier):
			continue
		var p:=cam.unproject_position(e.position+Vector3.UP*(2.51 if e.kind==5 else 2.04))
		p.y=maxf(117,p.y)
		slash_panel(Rect2(p.x-42,p.y,84,9),dark,3)
		slash_panel(Rect2(p.x-40,p.y+2,80.*e.hp/[100,40,55,32,36,170][e.kind],5),Color("ff6342"),2)
		if e.wind>0 or e.guard:
			ui.draw_circle(p+Vector2.UP*23,16,Color("a62a1a") if e.wind>0 else dark)
			label(p+Vector2(-4,-16),"!" if e.wind>0 else "◆",19,ivory)
	var pad:=Vector2(150,ui.size.y-117)
	var slide:=stick_axis if stick_id!=-2 else float(int(down(1))-int(down(0)))
	ui.draw_circle(pad,85,Color("05101c87"))
	for d in [-1,1]:
		ui.draw_arc(pad,81,d*PI/2-.99,d*PI/2+.99,30,Color("e3eaf8aa"),2,true)
		glyph(pad+Vector2(69*d,0),[-4*d,-10,4*d,0,-4*d,10],ivory,2)
	var thumb:=pad+Vector2(slide*55,0)
	if mission:
		thumb=pad+mission.stick*56
		glyph(pad+Vector2.UP*68,[-8,4,0,-4,8,4],ivory,2)
	ui.draw_circle(thumb,35,Color("122538dd"))
	ui.draw_arc(thumb,34,0,TAU,36,gold,2,true)
	ui.draw_circle(thumb,8,ivory)
	for i in range(2,8):
		var c:=centre(i)
		var prime:=i==3 or (i==7 and focus>=100)
		var r:=65 if i==3 else 44
		var col:=Color("b4ffff") if i==7 and focus>=100 else (gold if prime else ivory)
		ui.draw_circle(c,r,Color("bc4820e6") if down(i) else (Color("802921da") if prime else Color("091322bf")))
		ui.draw_arc(c,r-3,.08,TAU-.08,48,col,2 if prime else 1,true)
		if i==3:
			ui.draw_arc(c,r-10,-2.33,2.33,48,Color("ffca7d99"),1,true)
		if i==7 and focus>0:
			ui.draw_arc(c,r+2,-PI/2,-PI/2+TAU*focus*.01,40,Color("63eaf4"),4,true)
		button_icon(i,c,col)
		if clock<4.5:
			ui.draw_string(font,c+Vector2(-50,r+18),tr(LABELS[i]),HORIZONTAL_ALIGNMENT_CENTER,100,14,ivory)
		if i==4 and charge>0:
			ui.draw_arc(c,46,0,TAU*minf(1,charge/.48),36,gold,5,true)
	if counter>0:
		label(cam.unproject_position(hero.position+Vector3.UP*2.1),tr("COUNTER"),18,gold)
	if trail.size()>1:
		for j in range(1,trail.size()):
			var before:=cam.unproject_position(trail[j-1])
			var now:=cam.unproject_position(trail[j])
			ui.draw_line(before,now,Color(.52,.93,1,j*.13),j*2.0,true)
			ui.draw_line(before,now,Color(1,1,1,j*.17),j*.72,true)
	if impact_left>0:
		var at:=cam.unproject_position(impact)
		for i in 11:
			var v:=Vector2.RIGHT.rotated(i*2.4)
			var p:=at+v*(1-impact_left/.19)*(45+6*i)
			ui.draw_line(p,p+v*(12+i),Color(1,.82,.41,impact_left/.19),3,true)


func home_text(at:Vector2,width:float,value:String,px:int,col:Color)->void:
	while px>12 and font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width:
		px-=1
	ui.draw_string(font,at,value,HORIZONTAL_ALIGNMENT_CENTER,width,px,col)

func draw_home(gold:Color,ivory:Color,dark:Color)->void:
	var size:=ui.size
	var image_size:=TITLE_ART.get_size()
	var zoom:=maxf(size.x/image_size.x,size.y/image_size.y)*(1.+.025*exp(-clock*2))
	var span:=image_size*zoom
	var pos:=(size-span)*Vector2(.68,.19)
	ui.draw_texture_rect(TITLE_ART,Rect2(pos,span),false)
	for i in 48:
		var x:=i*14.
		ui.draw_rect(Rect2(x,0,14.2,size.y),Color(.012,.04,.076,.56*(1.-smoothstep(320,670,x))))
	for i in 20:
		var t:=fmod(clock*.054+i*.317,1.)
		var point:=Vector2(size.x*(.43+.54*fmod(.537*i,1.))+24*sin(5*t+i),size.y*(1.-t))
		ui.draw_line(point,point+Vector2(3,2),Color(1,.51,.19,sin(t*PI)*.73),1+i%2,true)
	var origin:=home_rect(0).position-Vector2(0,245)
	var title_size:=72
	while title_face.get_string_size("SHINOVARO",HORIZONTAL_ALIGNMENT_LEFT,-1,title_size).x>458: title_size-=1
	ui.draw_string(title_face,origin+Vector2(-2,151),"SHINOVARO",HORIZONTAL_ALIGNMENT_LEFT,-1,title_size,ivory)
	home_text(origin+Vector2(0,193),410,"N I N J A    W A R R I O R",18,gold)
	for x in [0,325]:
		ui.draw_line(origin+Vector2(x,186),origin+Vector2(x+85,186),gold,1.5)
	var play:=home_rect(0)
	var down_now:=pressed_row==0
	if down_now: play=play.grow(-5)
	slash_panel(play.grow(2),gold,19)
	slash_panel(play,Color("8c241a" if down_now else "bd311c"),18)
	var mid:=play.get_center()
	glyph(mid+Vector2(-146,0),[-6,-10,5,0,-6,10],ivory,3)
	glyph(mid+Vector2(146,0),[6,-10,-5,0,6,10],ivory,3)
	home_text(mid+Vector2(-115,12),230,tr("PLAY"),34,ivory)
	home_text(origin+Vector2(0,369),410,tr("OLD"),20,gold)
	for i in save.unlocked:
		var r:=home_rect(i+1)
		if pressed_row==i+1: r=r.grow(-3)
		slash_panel(r,Color("754027") if pressed_row==i+1 else Color("102839ed"),12)
		label(r.position+Vector2(29,35),"0%d"%(i+1),17,gold)
		home_text(r.position+Vector2(62,36),290,tr(TITLES[i+1]),20,ivory)
		glyph(r.end-Vector2(34,29),[-4,-7,3,0,-4,7],gold,2)
	var lang:=home_rect(4)
	slash_panel(lang,Color("754027") if pressed_row==4 else dark,12)
	home_text(lang.position+Vector2(0,38),lang.size.x,NAMES[language],21,gold)
	for d in [-1,1]:
		glyph(lang.get_center()+Vector2(92*d,0),[-4*d,-7,3*d,0,-4*d,7],gold,2)
	slash_panel(Rect2(size.x-179,32,136,50),dark)
	ui.draw_arc(Vector2(size.x-147,57),9,0,TAU,24,gold,3,true)
	home_text(Vector2(size.x-130,64),72,str(save.coins),20,ivory)
	if clock<.5: ui.draw_rect(Rect2(Vector2.ZERO,size),Color(.02,.04,.08,1.-smoothstep(0,.5,clock)))
