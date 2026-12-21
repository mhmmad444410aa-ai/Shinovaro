extends Node3D
const Figure = preload("../characters/figure.gd")
var materials := {}
func block(at: Vector3, size: Vector3, colour: String, solid:=false, tilt:=0.0) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	if not materials.has(colour):
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(colour)
		materials[colour] = material
	item.material_override = materials[colour]
	add_child(item)
	item.position = at
	item.rotation.z = tilt
	if solid:
		var body := StaticBody3D.new()
		item.add_child(body)
		var shape := CollisionShape3D.new()
		body.add_child(shape)
		shape.shape = BoxShape3D.new()
		shape.shape.size = size
	return item

func platform(x: float, top: float, length: float) -> void:
	block(Vector3(x,top-.26,0),Vector3(length,.52,3),"493334",true)
	block(Vector3(x,top-.09,0),Vector3(length,.14,3.08),"c08b54")
	for edge in [-1,1]:
		block(Vector3(x+edge*(length*.5-.45),top-2,0),Vector3(.43,3.5,2.2),"322630")

func build(level: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 842+level
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("ffdeaa")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("ccdcee")
	env.environment.ambient_light_energy = .67
	env.environment.fog_enabled = true
	env.environment.fog_density = .013
	env.environment.fog_light_color = Color("8abcb0")
	add_child(env)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48,-42,0)
	light.light_color = Color("ffdfac")
	light.light_energy = 1.42
	light.shadow_enabled = true
	add_child(light)
	for i in 17:
		Figure.loft(self,Vector3(i*3-10,-5,-22),[Vector3(0,8,5),Vector3(rng.randf_range(7,15),1,1),Vector3(16,0,0)],Color("497b7d"),6)
	for i in 52:
		var x := rng.randf_range(-9,39)
		var z := rng.randf_range(-14,-5)
		var col := "32665c" if z> -9 else "609280"
		block(Vector3(x,3,z),Vector3(.13,17,.14),col,false,rng.randf_range(-.14,.14))
		for j in 3:
			block(Vector3(x,rng.randf_range(1,7),z),Vector3(1.35,.15,.29),col,false,rng.randf_range(-.8,.8))
	for x in [0,9,18,27]:
		if level==3 or (level==0 and x==0):
			continue
		if level==2 and x==9:
			continue
		for j in 5:
			block(Vector3(x, .23+j*.59,-2.91),Vector3(5.2,.062,.09),"503433")
		for j in [-1,1]:
			block(Vector3(x+j*2.4,1.4,-2.8),Vector3(.21,3.3,.2),"412431")
		block(Vector3(x,1,-4),Vector3(5,4,2),"803629")
		for side in [-1,1]:
			block(Vector3(x+side*1.58,3.45,-4),Vector3(3.7,.29,3.6),"1a333c",false,-side*.34)
			block(Vector3(x+side*2,2,-2.65),Vector3(.35,.73,.36),"ff963b")
		for j in 8:
			block(Vector3(x-1.7+j*.49,1,-2.94),Vector3(.34,1.9,.12),"c69256")
	block(Vector3(12,-2.85,0),Vector3(65,.1,18),"31848c")
	for j in (0 if level==2 else 14):
		var x := j*2.65-5
		block(Vector3(x,.35,-1.3),Vector3(.13,1,.14),"462f30")
		block(Vector3(x,.87,-1.3),Vector3(.19,.12,.2),"c58741")
		block(Vector3(x+1.32,.62,-1.3),Vector3(2.65,.1,.13),"643734")
	if level==2:
		platform(2,0,10)
		platform(10,1.1,3)
		platform(15,2,4)
		platform(23,0,9)
	elif level==3:
		platform(5,0,17)
		for x in [0,10]:
			block(Vector3(x,2,-1.9),Vector3(.25,5,.28),"932d21")
			block(Vector3(x+.57,3.4,-1.9),Vector3(1,2,.1),"b93321")
	else:
		platform(10,0,28)
