extends CharacterBody3D

const Figure = preload("figure.gd")
var art := Figure.new()
var kind: int
var hp: int
var face := 1
var reach: float
var wind := 0.0
var recovery := 0.0
var stun := 0.0
var flash := 0.0
var guard := false
var phase := false
var step := 0

func setup(role: int, x: float, y: float) -> void:
	kind = role
	hp = [100,40,55,32,36,170][role]
	reach = [1.95,1.65,1.76,2.5,1.45,2.4][role]
	position = Vector3(x,y,0)
	collision_layer = 2
	collision_mask = 1
	var box := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.height = 1.8
	shape.radius = .32
	box.shape = shape
	box.position.y = .9
	add_child(box)
	add_child(art)
	art.build(Color(["ec4936","967869","427daa","b37c30","784d97","ac2830"][role]),reach,role)
	if role == 5:
		art.scale *= 1.24
	face = 1 if role == 0 else -1

func close_to(other: CharacterBody3D, distance: float) -> bool:
	if spatial:
		var delta_pos:=other.position-position
		var flat:=Vector3(delta_pos.x,0,delta_pos.z)
		return absf(delta_pos.y)<1.42 and flat.length()<distance+.25 and heading.dot(flat.normalized())>.18
	var dx := (other.position.x-position.x)*face
	return dx >= -.31 and dx <= distance+.31 and absf(position.y-other.position.y)<1.46

func tick(dt: float) -> void:
	stun = maxf(0,stun-dt)
	recovery = maxf(0,recovery-dt)
	flash = maxf(0,flash-dt)
	velocity.y -= 24*dt
	move_and_slide()
	if not spatial:
		position.z = 0
	art.look=face
	art.hurt=stun
	art.lift = move_toward(art.lift,0.0 if is_on_floor() else 1.0,dt*8)
	art.pose(dt,minf(1,Vector2(velocity.x,velocity.z).length()/4),wind,guard)
	art.position.x = sin(stun*60)*.07
	art.rotation.z = .25*minf(1,stun*10)
	if spatial:
		art.rotation.y=lerp_angle(art.rotation.y,atan2(heading.x,heading.z),minf(1,dt*17))
	elif suit:
		art.rotation.y=face*1.36
	if suit:
		suit.update_pose(dt)

func damage(amount: int, direction: int, duration: float) -> void:
	hp = maxi(0,hp-amount)
	velocity.x = direction*3.2
	stun = duration
	wind = 0
	guard = false

func think(hero: CharacterBody3D, dt: float, slot: bool) -> bool:
	var dx: float = hero.position.x-position.x
	var gap := absf(dx)
	phase = kind == 5 and hp <= 85
	if stun > 0:
		velocity.x = move_toward(velocity.x,0,dt*12)
		return false
	velocity.x = 0
	if wind > 0:
		if kind==5 and step%2==0 and wind<.17:
			velocity.x = face*4.5
		var contact:=.114 if phase else .152
		if wind>contact and wind-dt<=contact:
			art.swing(4 if phase else 0,.38)
		wind = maxf(0,wind-dt)
		if wind == 0:
			flash = .23
			recovery = .42 if phase else 1.02
			return close_to(hero,reach)
		return false
	face = 1 if dx>=0 else -1
	guard = kind == 2 and recovery <= 0
	if gap>7 or absf(hero.position.y-position.y)>2.6:
		return false
	if recovery>0:
		if kind==4 and gap<2:
			velocity.x = -face*2.3
	elif gap>reach-.2:
		velocity.x = face*([0,1.85,1.2,1.5,3.7,2.25][kind] if slot or gap>3.6 else 0)
	elif slot:
		step += 1
		guard = false
		wind = .39 if phase else [.0,.56,.72,.69,.41,.78][kind]
	return false

var suit:Node3D
var spatial:=false
var heading:=Vector3.RIGHT

func equip(in_space:=true)->void:
	spatial=in_space
	suit=preload("mantle.gd").new()
	art.add_child(suit)
	suit.build(art,kind)

func aim(direction:Vector3)->void:
	direction.y=0
	if direction.length_squared()>.002:
		heading=direction.normalized()
		face=1 if heading.x>=0 else -1
