extends "valley.gd"

var rain:=MultiMeshInstance3D.new()
var guide:=Node3D
var lights:Array[OmniLight3D]=[]
const WOOD=["523729","493029","51392d","493531","684633","533b32"]

func floor_span(a:float,b:float,h:float,w:float)->void:
	var slab:=block(Vector3((a+b)*.5,h-.25,0),Vector3(b-a,.46,w),"1e181a",true)
	var count:=ceili((b-a)/.31)
	for i in count:
		var x:=a+(i+.5)*(b-a)/count
		block(Vector3(x,h-.068,0),Vector3((b-a)/count-.009,.136,w+.08),WOOD[rng.randi_range(0,5)])
		for z in [-w*.46,w*.46]:
			block(Vector3(x,h,z),Vector3(.038,.005,.038),"191b1e")
	for side in [-1,1]:
		var z:float=side*w*.5
		for k in ceili((b-a)/1.85):
			var x:=a+1.85*k
			block(Vector3(x,h+.36,z),Vector3(.145,1.34,.145),"351f1b")
			block(Vector3(x,h+1.03,z),Vector3(.18,.085,.18),"886038")
			if k%4==0:
				beacon(Vector3(x,h+1.38,z))
		for y in [.36,.85]:
			block(Vector3((a+b)*.5,h+y,z),Vector3(b-a,.12,.095),"4a2921")

func beacon(p:Vector3)->void:
	var lamp:=Figure.loft(self,p,[Vector3(-.27,.105,.105),Vector3(-.21,.175,.175),Vector3(.2,.175,.175),Vector3(.27,.105,.105)],Color("ffb847"),12)
	lamp.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	for s in [-1,1]:
		block(p+Vector3.UP*.265*s,Vector3(.29,.053,.29),"241810")
	var glow:=OmniLight3D.new()
	glow.position=p+Vector3.UP*.07
	glow.light_color=Color("ff893d")
	glow.light_energy=3.4
	glow.omni_range=5.1
	glow.distance_fade_enabled=true
	glow.distance_fade_begin=9
	glow.distance_fade_length=6
	add_child(glow)
	lights.append(glow)

func inn(x:float,z:float,y:float)->void:
	var front:float=z-signf(z)*2.12
	block(Vector3(x,y+1,z),Vector3(6,5,4),"251e20")
	for i in 3:
		var dx:=x-2+i*2
		block(Vector3(dx,y+1.7,front),Vector3(1.54,1.64,.08),"e58b3f")
		for j in 8:
			block(Vector3(dx-.73+j*.207,y+1.7,front-signf(z)*.07),Vector3(.034,1.7,.035),"261814")
		for j in 4:
			block(Vector3(dx,y+1+j*.46,front-signf(z)*.09),Vector3(1.64,.052,.04),"281a18")
	for dx in [-3,-1,1,3]:
		block(Vector3(x+dx,y+1,front),Vector3(.18,5.5,.28),"3b1c13")
	for side in [-1,1]:
		for i in 8:
			var f:=i/8.
			var roof:=block(Vector3(x,y+3.23+1.62*pow(1-f,2),z+side*(.21+3.22*f)),Vector3(7.4,.145,.69),"182132")
			roof.rotation.x=side*(.76-f*.82)
		for j in 4:
			block(Vector3(x+side*3.35,y+3.26+.096*j,z),Vector3(.116,.12,6.5-j*.4),"251e20")
	beacon(Vector3(x+1,y+2.43,front-signf(z)*.59))

func build(_level:int)->void:
	rng.seed=311
	sparks.free()
	var layer:=CanvasLayer.new()
	layer.layer=-1
	add_child(layer)
	layer.add_child(sky)
	sky.texture=preload("res://assets/pass.png")
	sky.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	sky.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var env:=WorldEnvironment.new()
	var e:=Environment.new()
	e.background_mode=Environment.BG_CANVAS
	e.background_canvas_max_layer=-1
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("98b5d6")
	e.ambient_light_energy=.65
	e.fog_enabled=true
	e.fog_light_color=Color("395375")
	e.fog_density=.022
	e.fog_sky_affect=0
	env.environment=e
	add_child(env)
	var moon:=DirectionalLight3D.new()
	moon.rotation_degrees=Vector3(-42,-61,0)
	moon.light_color=Color("a3cfff")
	moon.light_energy=1.18
	moon.shadow_enabled=true
	moon.directional_shadow_max_distance=29
	add_child(moon)
	var bounce:=DirectionalLight3D.new()
	bounce.light_color=Color("ffb678")
	bounce.light_energy=.55
	bounce.rotation_degrees=Vector3(-22,114,0)
	add_child(bounce)
	floor_span(-6,15,0,9)
	floor_span(15,28,3.35,8.8)
	floor_span(28,52,0,7)
	for x in [1,8,16,23,35,48]:
		inn(x,-8,0 if x<15 else -1)
	for x in [5,22,45]:
		inn(x,9,-1.1)
	mill(10)
	wheel.position=Vector3(9,1.58,-4.98)
	wheel.scale*=1.45
	for i in 22:
		var z:float=-4.3+i*.41
		block(Vector3(15.5,1.41,z),Vector3(1,3.4,.395),"3b2925" if i%2 else "352523")
	block(Vector3(15.54,1.45,0),Vector3(1,3.42,8.9),"221b1a",true)
	for z in [-3.18,-2.22]:
		block(Vector3(14.78,1.95,z),Vector3(.108,4,.105),"b48046")
	for i in 13:
		block(Vector3(14.73,.19+i*.276,-2.7),Vector3(.15,.083,1.04),"c08c50")
	beacon(Vector3(14.35,3.91,-3.63))
	for i in 480:
		var x:=rng.randf_range(2,12.45)
		var z:=rng.randf_range(-4.18,-2.15)
		var h:=rng.randf_range(.65,1.28)
		var stalk:=block(Vector3(x,h*.45,z),Vector3(.021,h,.023),"727247",false,rng.randf_range(-.35,.35))
		stalk.rotation.x=rng.randf_range(-.32,.32)
		if i%4==0:
			block(stalk.position+stalk.basis.y*h*.5,Vector3(.047,.22,.045),"917548",false,stalk.rotation.z)
	for x in [18,26,47]:
		var h:=3.35 if x<27 else 0.
		for d in [-1,1]:
			block(Vector3(x,h+2,3.34*d),Vector3(.27,4.65,.27),"692819")
			beacon(Vector3(x,h+3,2.68*d))
		block(Vector3(x,h+3.74,0),Vector3(.34,.21,8.4),"4a211b")
		block(Vector3(x,h+4.18,0),Vector3(.69,.19,9.4),"151c28")
	for i in 17:
		var x:=rng.randf_range(0,54)
		var z:=rng.randf_range(11,26)
		var h:=rng.randf_range(3,16)
		Figure.loft(self,Vector3(x,-10,z),[Vector3(0,6,7),Vector3(h,3,3),Vector3(h+4,.1,.1)],Color("152b38"),7)
	block(Vector3(20,-4,0),Vector3(92,.1,73),"244559")
	batch()
	for child in get_children():
		if child is MeshInstance3D and child.mesh is ArrayMesh:
			var finish:=ShaderMaterial.new()
			finish.shader=preload("res://shaders/night.gdshader")
			child.material_override=finish
	add_child(rain)
	var drops:=MultiMesh.new()
	drops.transform_format=MultiMesh.TRANSFORM_3D
	var strip:=BoxMesh.new()
	strip.size=Vector3(.002,.092,.002)
	var m:=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color=Color("8cabc257")
	strip.material=m
	drops.mesh=strip
	drops.instance_count=720
	for i in drops.instance_count:
		drops.set_instance_transform(i,Transform3D(Basis(Vector3.BACK,.14),Vector3(rng.randf_range(-6,14),rng.randf_range(-1,15),rng.randf_range(-7,7))))
	rain.multimesh=drops

func advance(dt:float,x:float)->void:
	clock+=dt
	var size:=get_viewport().get_visible_rect().size
	sky.size=Vector2(maxf(size.x*1.2,size.y*2.5),size.y)
	sky.position=Vector2(-(sky.size.x-size.x)*(.08+.015*x),0)
	wheel.rotation.z=clock*.48
	rain.position=Vector3(x+fmod(clock*1.2,1),-fmod(clock*9,8),0)
