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

var wheel: Node3D
var sky:=TextureRect.new()
var sparks:=MultiMeshInstance3D.new()
var clock:=0.0
var rng:=RandomNumberGenerator.new()

func platform(x: float, top: float, length: float) -> void:
	block(Vector3(x,top-.28,0),Vector3(length,.48,2.45),"100f1b",true)
	var n:=ceili(length/.39)
	for i in n:
		var dx:=x-length*.5+(i+.5)*length/n
		block(Vector3(dx,top-.085,0),Vector3(length/n-.012,.17,2.55+rng.randf_range(0,.16)),["303343","3d3c45","3e3942"][rng.randi_range(0,2)])
		if i%5==0:
			block(Vector3(dx,top-.58,1.22),Vector3(.19,1.12,.2),"221724")
			block(Vector3(dx,top-.54,1.18),Vector3(.14,1.46,.12),"2c1e24",false,.83)
			block(Vector3(dx,top+.33,-1.19),Vector3(.134,.9,.145),"391e23")
			block(Vector3(dx,top+.78,-1.19),Vector3(.181,.051,.19),"bf7031")
	for y in [.32,.63]:
		block(Vector3(x,top+y,-1.18),Vector3(length,.065,.075),"351d1f")
	for edge in [-1,1]:
		var end_x:float=x+edge*(length*.5-.59)
		for row in 7:
			var w:=1.32+.05*(row%2)
			for side in [-1,1]:
				block(Vector3(end_x+w*.25*side,top-.43-.29*row,1.08),Vector3(w*.49,.272,.39),["282937","333441","202534"][rng.randi_range(0,2)])
	for i in range(1,n,3):
		block(Vector3(x-length/2+i*length/n,top-.28,1.29),Vector3(.064,.27,.05),"252531")
	block(Vector3(x,top-.16,1.28),Vector3(length,.05,.06),"955035")

func lantern(x: float, y: float, z: float) -> void:
	var lamp:=Figure.loft(self,Vector3(x,y,z),[Vector3(-.25,.093,.093),Vector3(-.16,.174,.174),Vector3(.14,.174,.174),Vector3(.25,.093,.093)],Color("ff8632"),12)
	lamp.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	for j in range(-2,3):
		block(Vector3(x,y+.119*j,z),Vector3(.27 if abs(j)==2 else .36,.055 if abs(j)==2 else .014,.19 if abs(j)==2 else .05),"5e291a")
	block(Vector3(x,y+.48,z),Vector3(.016,.53,.016),"100f1b")
	block(Vector3(x,y-.34,z),Vector3(.034,.19,.05),"a61910")

func mill(x: float) -> void:
	var z:=-4.8
	block(Vector3(x,.15,z),Vector3(3.8,5.4,2.3),"321e21")
	for i in 12:
		var px:=x-1.62+i*.29
		block(Vector3(px,1.35,z+1.17),Vector3(.24,1.48,.08),"db7636")
	for i in 7:
		block(Vector3(x,.6+i*.246,z+1.23),Vector3(3.6,.04,.06),"301f25")
	for i in 3:
		block(Vector3(x-1.79+i*1.79,.5,z+1.32),Vector3(.17,5,.22),"21131e")
	for side in [-1,1]:
		for i in 10:
			var t:=i*.1
			block(Vector3(x+side*(t*2.55+.126),2.64+1.52*(1-t)*(1-t)+.53*t,z),Vector3(.36,.175,3.6),"141523",false,side*(-.72+t*.9))
		lantern(x+side*1.88,2.06,z+1.52)
	wheel=Node3D.new()
	add_child(wheel)
	wheel.position=Vector3(x-2.6,.42,z+2.1)
	for i in 28:
		var a:=TAU*i/28
		var r:=Vector3(cos(a),sin(a),0)
		for d in [-.26,.26]:
			var rim:=block(wheel.position+r*1.91+Vector3.BACK*d,Vector3(.168,.456,.1),"211a20",false,a)
			rim.reparent(wheel)
		var paddle:=block(wheel.position+r*1.78,Vector3(.44,.078,.66),"392025",false,a)
		paddle.reparent(wheel)
		if i%2==0:
			var spoke:=block(wheel.position+r*.94,Vector3(1.84,.094,.18),"271b24",false,a)
			spoke.reparent(wheel)

func bamboo(x: float,z: float) -> void:
	for j in 5:
		var angle:=rng.randf_range(-.27,.27)
		var root:=Vector3(x+j*.34,-1.2,z-j*.2)
		for i in 8:
			var p:=root+Vector3(-sin(angle),cos(angle),0)*i*1.04
			block(p,Vector3(.125,1.05,.125),"102429",false,angle)
			block(p+Vector3.UP*.37,Vector3(.166,.058,.16),"1f3732",false,angle)
			if i>=3:
				for k in 3:
					var a:=rng.randf_range(-1.32,1.32)
					var leaf:=Figure.loft(self,p,[Vector3(0,0,0),Vector3(.39,.075,.016),Vector3(.84,0,0)],Color("13282a"),4)
					leaf.rotation.z=a+1.62*(1 if i%2 else -1)

func build(level: int) -> void:
	rng.seed=452
	var layer:=CanvasLayer.new()
	layer.layer=-1
	add_child(layer)
	layer.add_child(sky)
	sky.texture=preload("res://assets/pass.png") if level!=2 else preload("res://assets/dusk.png")
	sky.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	sky.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_CANVAS
	env.environment.background_canvas_max_layer=-1
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("b0ccff")
	env.environment.ambient_light_energy=.87
	add_child(env)
	var light:=DirectionalLight3D.new()
	light.rotation_degrees=Vector3(-39,38,0)
	light.light_color=Color("ffd5a0")
	light.light_energy=1.07
	light.shadow_enabled=true
	var rim:=DirectionalLight3D.new()
	rim.rotation_degrees=Vector3(-25,-156,0)
	rim.light_color=Color("84cfff")
	rim.light_energy=1.42
	add_child(rim)
	add_child(light)
	match level:
		0:
			platform(0,0,9)
			lantern(1.7,1.53,-1.6)
			block(Vector3(1.7,2.7,-1.6),Vector3(.024,1.47,.024),"101928")
			bamboo(2.25,-3)
		1:
			platform(2.5,0,13)
			platform(14,1,6)
			platform(26,0,7.1)
			drawbridge()
			mill(16)
			bamboo(-2,-3)
			bamboo(20,-4)
		2:
			platform(2,0,10)
			platform(10,1.1,3)
			platform(15,2,4)
			platform(23,0,9)
			bamboo(6,-5)
			bamboo(20,-4)
		3:
			platform(5,0,17)
			bamboo(-3,-5)
			bamboo(10,-4)
	if level>0:
		for x in ([1,27] if level==1 else ([1,21] if level==2 else [1,9])):
			for side in [-1,1]:
				block(Vector3(x+side*1.42,1.44,-2.7),Vector3(.21,4,.28),"502021")
				lantern(x+side*1.01,2.19,-2.5)
			for j in 2:
				block(Vector3(x,2.91+j*.43,-2.7),Vector3(4.5+j,.154,.41),"30191b")
	add_child(sparks)
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	var fleck:=QuadMesh.new()
	fleck.size=Vector2(.058,.018)
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color("ffce6e")
	fleck.material=mat
	mm.mesh=fleck
	mm.instance_count=62
	sparks.multimesh=mm
	batch()

# Merge static geometry once to avoid per-plank and per-leaf draw calls.
func batch() -> void:
	var builder:=SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	for node in get_children():
		if node is MeshInstance3D and node.get_child_count()==0 and node!=sparks:
			var mesh: Mesh=node.mesh
			var arrays:=mesh.surface_get_arrays(0)
			var verts: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
			var normals: PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
			var indices: PackedInt32Array=arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX]!=null else PackedInt32Array()
			var col: Color=node.material_override.albedo_color
			for i in (indices.size() if indices.size() else verts.size()):
				var idx:=indices[i] if indices.size() else i
				builder.set_color(col)
				builder.set_normal(node.basis*normals[idx])
				builder.add_vertex(node.transform*verts[idx])
			node.free()
	var merged:=MeshInstance3D.new()
	merged.mesh=builder.commit()
	var material:=StandardMaterial3D.new()
	material.vertex_color_use_as_albedo=true
	material.cull_mode=BaseMaterial3D.CULL_DISABLED
	merged.material_override=material
	add_child(merged)

func advance(dt: float, camera_x: float) -> void:
	clock+=dt
	if open and lowering<1:
		lowering=minf(1,lowering+dt*1.82)
		span.rotation.z=lerpf(PI*.5,-.18,lowering*lowering)
		if lowering>=1:
			barrier.collision_layer=0
			floor_body.collision_layer=1
	if wheel and not open:
		wheel.rotation.z=clock*.32
	var view:=get_viewport().get_visible_rect().size
	sky.size=Vector2(maxf(view.x*1.27,view.y*2.5),view.y)
	sky.position.x=-(sky.size.x-view.x)*clampf(.16+camera_x*.027,0,1)
	for i in 62:
		var x:=fposmod(i*4.37-clock*(.48+i%4*.17),14)-7
		var y:=fposmod(i*2.87-clock*.37+.27*sin(i+clock),6)-1
		sparks.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.BACK,clock*1.7+i),Vector3(camera_x+x,y,1.4)))

var span:Node3D
var binding:Node3D
var open:=false
var lowering:=0.0
var barrier:StaticBody3D
var floor_body:StaticBody3D

func drawbridge()->void:
	span=Node3D.new()
	add_child(span)
	span.position=Vector3(17,.96,0)
	for i in 15:
		var board:=block(span.position+Vector3(.19+.37*i,-.072,0),Vector3(.352,.135,2.43),"5a3d34")
		board.reparent(span)
	for z in [-.95,.95]:
		var beam:=block(span.position+Vector3(2.775,-.23,z),Vector3(5.55,.23,.158),"2a2026")
		beam.reparent(span)
	span.rotation.z=PI/2
	var wall:=block(Vector3(17,3.55,0),Vector3(.19,5.5,2),"161b1f",true)
	wall.visible=false
	barrier=wall.get_child(0)
	var deck_mesh:=block(Vector3(19.74,.375,0),Vector3(5.58,.18,2.32),"1e2024",true,-.18)
	deck_mesh.visible=false
	floor_body=deck_mesh.get_child(0)
	floor_body.collision_layer=0
	binding=Node3D.new()
	add_child(binding)
	for j in 4:
		var rope:=block(Vector3(16.91,1.73+j*.081,0),Vector3(.73,.062,2.62),"ffac32")
		rope.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		rope.reparent(binding)
	var lamp:=OmniLight3D.new()
	binding.add_child(lamp)
	lamp.position=Vector3(16.26,1.92,.6)
	lamp.light_color=Color("ff8c23")
	lamp.omni_range=3
	lamp.light_energy=2

func sever()->void:
	if open or not binding:
		return
	open=true
	binding.queue_free()
