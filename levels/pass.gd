extends RefCounted
const Fighter=preload("../characters/fighter.gd")
var g
var sentry:Fighter
var courier:Fighter
var captain:Fighter
var detected:=false
var spotted:=0.0
var ascent:=0.0
var climbed:=false
var caught:=false
var escaped:=false
var hidden:=false
var goal:="SHADOW"
var stick:=Vector2.ZERO
var facing:=Vector3.RIGHT
var launch:=Vector3.ZERO
var landed:=false
var duel:=false


func enter(game)->void:
	g=game
	g.hero.equip()
	sentry=g.spawn(1,9)
	courier=g.spawn(4,20)
	courier.position=Vector3(20,3.4,-1.85)
	captain=g.spawn(5,42)
	for enemy in g.foes:
		enemy.equip()
		enemy.aim(Vector3.LEFT)
	g.cam.projection=Camera3D.PROJECTION_PERSPECTIVE
	g.cam.fov=54
	g.cam.near=.06
	g.cam.far=95
	camera(1)

func camera(dt:float)->void:
	var p:Vector3=g.hero.position
	var z:=p.z*.78
	var focus:=p+Vector3.UP*1.1
	var eye:=Vector3(p.x-4.45,p.y+2.36,z+1.03)
	var aim:=Vector3(p.x+2.9,p.y+1.13,z+.12)
	var target:=nearest(4.2)
	duel=target!=null and g.hero.position.y<1.3 and ascent==0
	if duel:
		var v:=target.position-p
		v.y=0
		var centre:=focus+v*.4
		var side:=Vector3(-v.z,0,v.x).normalized()
		if side.z<0:
			side=-side
		eye=centre+Vector3(-3.42,1.22,0)+side*2.05
		aim=centre
	elif ascent>0:
		eye=Vector3(10.65,p.y+1.45,-1.16)
		aim=p+Vector3(.5,1.26,0)
	elif p.x>23 and p.x<32:
		eye.y+=1.27
		aim.y-=.66
	if p.x>28 and p.x<33:
		eye.y=maxf(eye.y,5.5-clampf((p.x-31)*1.9,0,3))
		if p.x<31:
			eye.x=maxf(eye.x,27.28)
	eye.z=clampf(eye.z,-3.1,3.04)
	var speed:=minf(1,dt*7)
	g.cam.position=g.cam.position.lerp(eye,speed)
	g.cam.look_at(aim)
	g.cam.fov=lerpf(g.cam.fov,48 if duel else (60 if climbed and not caught and not escaped else 54),speed)

func nearest(radius:float)->Fighter:
	var best:Fighter
	for e in g.foes:
		if e==courier or (e==sentry and not detected) or e.hp==0:
			continue
		var d:float=e.position.distance_to(g.hero.position)
		if d<radius:
			best=e
			radius=d
	return best

func control(dt:float)->void:
	var hero:Fighter=g.hero
	var v:=Vector2(float(g.held.has(1))-float(g.held.has(0)),float(g.held.has(9))-float(g.held.has(8)))
	if g.stick_id!=-2:
		v=stick
	v=v.limit_length()
	var wish:=Vector3(-v.y,0,v.x)
	var enemy:=nearest(3.2)
	hidden=hero.position.x>1.8 and hero.position.x<12.7 and hero.position.z< -2.23 and hero.position.y<.25 and not detected
	hero.suit.crouch=move_toward(hero.suit.crouch,1 if hidden else 0,dt*7)
	if (not climbed and hero.position.y>3.15 and hero.position.x>=15.4):
		climbed=true
	if ascent>0 or (not climbed and hero.position.x>=13.55 and absf(hero.position.z+2.7)<.76 and wish.x>.1):
		if ascent==0:
			launch=hero.position
			g.clear_keys()
			g.hit_delay=-1
			g.advance_left=0
			hero.art.action_left=0
			hero.stun=0
			hero.wind=0
		ascent=minf(1,ascent+dt*.7)
		hero.suit.climb=true
		hero.velocity=Vector3.ZERO
		hero.aim(Vector3.RIGHT)
		hero.position=launch.lerp(Vector3(14.33,3.46,-2.7),minf(1,ascent*1.27))
		hero.position.x+=smoothstep(.78,1.,ascent)*1.65
		hero.art.pose(dt,0,0,false)
		hero.suit.update_pose(dt)
		if ascent>=1:
			ascent=0
			hero.suit.climb=false
			climbed=true
			if not detected:
				g.gain(55)
		return
	if hero.stun<=0:
		if g.dodge>0:
			wish=facing*9.2
		else:
			if g.hit_delay<0:
				hero.aim(enemy.position-hero.position if enemy else wish)
			facing=wish.normalized() if wish.length()>.2 else hero.heading
			wish*=2.1 if hero.guard else (3.15 if hidden else 5.6)
			if g.advance_left>0 and enemy and hero.position.distance_to(enemy.position)>1.26:
				wish=hero.heading*4
		hero.velocity.x=wish.x
		hero.velocity.z=wish.z
	hero.tick(dt)
	hero.position.z=clampf(hero.position.z,-3.92 if hero.position.x<28 else -3.04,3.92 if hero.position.x<28 else 3.04)
	if climbed and hero.position.x>28 and hero.position.y<2.65:
		landed=true
	hero.position.x=clampf(hero.position.x,28.34 if landed else (15.55 if climbed else -1.0),50.)

func enemy_turn(e:Fighter,dt:float,slot:bool)->bool:
	var hero:Fighter=g.hero
	var delta_pos:=hero.position-e.position
	var d:=delta_pos.length()
	if e==courier:
		e.aim(Vector3.RIGHT)
		if climbed and not escaped:
			e.velocity.x=3.3
			e.velocity.z=move_toward(e.velocity.z,1 if e.position.z<0 else 0,dt*6)
			if d<1.45:
				caught=true
				e.hp=0
				g.gain(45)
				g.sound.play(3)
				captain.hp=139
			elif e.position.x>=37:
				escaped=true
				e.hp=0
				captain.reach=2.95
		return false
	if e==sentry:
		if not detected and not climbed:
			var sees:=not hidden and d<6.8 and e.heading.dot(delta_pos.normalized())>.42
			spotted=clampf(spotted+dt*(1.65 if sees else -2.1),0,1)
			detected=spotted>=1 or d<1.5 or e.hp<40
		if not detected or ascent>0 or climbed:
			e.velocity.x=0
			e.velocity.z=0
			return false
	if e==captain and (not landed or d>8):
		return false
	if e==captain:
		e.position.x=clampf(e.position.x,30,49.5)
		e.position.z=clampf(e.position.z,-2.95,2.95)
	if e.stun>0:
		e.velocity.x=move_toward(e.velocity.x,0,dt*14)
		e.velocity.z=0
		return false
	if e.wind>0:
		e.guard=e==captain and e.wind>.25
		var hit:=e.think(hero,dt,slot)
		var drift:=absf(e.velocity.x)
		e.velocity.x=e.heading.x*drift
		e.velocity.z=e.heading.z*drift
		return hit
	e.guard=false
	e.aim(delta_pos)
	var speed:=0.0
	if e.recovery<=0:
		if d>e.reach-.38:
			speed=2.72 if e==captain else 2.18
		elif slot:
			e.step+=1
			e.phase=e==captain and e.hp<=80
			e.wind=.51 if e.phase else .76
	elif d<1.08:
		speed=-1.1
	e.velocity.x=e.heading.x*speed
	e.velocity.z=e.heading.z*speed
	return false

func result_keys() -> Array[String]:
	return ["SENTRY_ALERT" if detected else "SENTRY_CLEAR",
		"COURIER_STOP" if caught else "COURIER_FLED"]

func finish_frame(dt:float)->void:
	camera(dt)
	var h:Fighter=g.hero
	if h.hp<=0 or h.position.y< -3:
		g.mode="lost"
	elif not g.foes.has(captain):
		g.mode="won" if g.save.finish(1) else "error"
		if g.mode=="won":
			g.prefs.set_value("mission","silent",not detected)
			g.prefs.set_value("mission","courier",caught)
			if g.save.path=="user://progress.json":
				g.prefs.save("user://settings.cfg")
	if not climbed:
		goal="RUNG" if h.position.x>10 else ("SEEN" if detected else "SHADOW")
	else:
		goal="HUNT" if not caught and not escaped else ("WEAK" if caught else "ALARM")
	if g.mode!="play":
		g.clear_keys()
