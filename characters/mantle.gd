extends Node3D
# Use the source skeleton's joint directions with new limb lengths.
var source:Skeleton3D
var joints:Dictionary={}
var links:Dictionary={}
var actor
var clock:=0.0
var role:=0
var scarf:Array[Node3D]=[]
var crouch:=0.0
var climb:=false
var blade_tip:Node3D
var human:=preload("skin.gd").new()
var ink:=Color("10151e")

var steel:=Color("384658")

var leather:=Color("38282a")
var bronze:=Color("b3884e")

func joint(id:String)->Node3D:
	var n:=Node3D.new()
	add_child(n)
	joints[id]=n
	return n

func shape(node:Node3D,colour:Color,profile:Array,offset:=Vector3.ZERO)->MeshInstance3D:
	var rings:=[]
	for r in profile:
		rings.append(Vector3(r[0],r[1],r[2]))
	var part:MeshInstance3D=actor.loft(node,offset,rings,colour,16)
	part.material_override.roughness=.73
	if colour==steel or colour==bronze:
		part.material_override.metallic=.55
		part.material_override.roughness=.36
	return part

func strap(node:Node3D,y:float,w:float,d:float,h:float,col:Color,offset:=Vector3.ZERO)->MeshInstance3D:
	return shape(node,col,[[y,0,0],[y,w,d],[y+h,w*.99,d*.99],[y+h,0,0]],offset)

var fabric:ShaderMaterial

# Separate front and back UV islands. Keep the side seams inside the cloth.
func tailor(parent:Node3D,rings:Array,side:=0,offset:=0.)->void:
	# Close both ends so bent knees and elbows never reveal hollow cuffs.
	for end in [0,-1]:
		var cap:Array=rings[end].duplicate()
		if cap[1]==0: continue
		cap[1]=0
		cap[2]=0
		cap[4]=0
		if end==0: rings.push_front(cap)
		else: rings.append(cap)
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for face in [-1,1]:
		for j in rings.size()-1:
			for i in 16:
				for corner in ([0,2,1,2,3,1] if face==1 else [0,1,2,2,1,3]):
					var row:Array=rings[j+(corner>>1)]
					var angle:float=PI*((i+(corner&1))/16.-.5)
					var x:=sin(angle)
					var z:float=face*cos(angle)
					var u:float=(315 if face==1 else 939)+face*(x*row[4]+(side*row[5] if side else 0))
					st.set_uv(Vector2(u,row[3])/1254.)
					var r0:Array=rings[j]
					var r1:Array=rings[j+1]
					var delta:float=r1[0]-r0[0]
					var slope:float=(r0[1]-r1[1])*x*x+(r0[2]-r1[2])*z*z
					st.set_normal(Vector3(x*delta,slope,z*delta).normalized())
					st.add_vertex(Vector3(row[1]*x,row[0],row[2]*z+offset))
	st.index()
	var mesh:=MeshInstance3D.new()
	mesh.mesh=st.commit()
	mesh.material_override=fabric
	parent.add_child(mesh)

# Sculpted shoulder lames with turned edges; one indexed surface per arm.
func shoulder_plates(parent:Node3D,d:int)->void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count:=4 if role in [3,5] else 3
	for plate in count:
		for j in 3:
			for i in 14:
				for k in [0,1,2,2,1,3]:
					var row:int=j+(k>>1)
					var a:=lerpf(-1.29,1.29,(i+(k&1))/14.)
					var radius:float=[.095,.113,.116,.108][row]+.005*plate
					var h:float=[-.058,.002,.008,.012][row]+plate*.051
					var point:=Vector3(-d*cos(a)*radius,h+.024*(1.-cos(a)),sin(a)*radius)
					var col:=Color("963024") if role in [3,5] else Color("223348")
					if j==1 or i in [0,13]: col=Color("ba8646")
					st.set_color(col)
					st.set_normal(Vector3(-d*cos(a),-.25,sin(a)).normalized())
					st.add_vertex(point)
	add_metal(st,parent,.49)

func add_metal(st:SurfaceTool,parent:Node3D,rough:float)->void:
	st.index()
	var model:=MeshInstance3D.new()
	model.mesh=st.commit()
	var mat:=StandardMaterial3D.new()
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.metallic=.53
	mat.roughness=rough
	model.material_override=mat
	parent.add_child(model)

func katana(parent:Node3D)->void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for d in [-1,1]:
		for j in 3:
			for i in 20:
				for k in [0,1,2,2,1,3]:
					var u:float=(i+(k&1))/20.
					var edge:int=j+(k>>1)
					var taper:=1.-.23*u-.77*smoothstep(.92,1.,u)
					var x:float=[-.018,-.009,.012,.018][edge]
					var z:float=[0.,.005,.006,.004][edge]
					st.set_color([Color("e1f1ff"),Color("8299ae"),Color("d9e4ed")][j])
					st.set_normal(Vector3([-.6,0.,.37][j],-.11*u,d).normalized())
					st.add_vertex(Vector3(x*taper+.054*u*u,.073+.917*u,z*d*taper))
	add_metal(st,parent,.24)

func build(fig,kind:int)->void:
	actor=fig
	source=fig.rig.find_child("Skeleton3D")
	fig.rig.visible=false
	role=kind
	steel=Color(["244473","44505b","22646a","59433d","644176","972d27"][kind])
	bronze=Color("e8ae52")
	for i in source.get_bone_count():
		links[source.get_bone_name(i)]=i
	var waist:=joint("waist")
	var body:=joint("body")
	var head:=joint("head")
	var samurai:=kind not in [0,4]
	fabric=ShaderMaterial.new()
	fabric.shader=preload("res://shaders/garment.gdshader")
	fabric.set_shader_parameter("cloth",preload("res://assets/guard.png") if samurai else preload("res://assets/scout.png"))
	fabric.set_shader_parameter("dye",Color(["fffafa","99c2df","7fa6bc","d69c81","dbc1ff","ffefca"][kind]))
	fabric.set_shader_parameter("armour",samurai)
	# Height, half-width, depth, atlas row, sample radius, lateral offset.
	tailor(body,[
		[-.093,.159,.126,518,101],[.008,.17,.136,458,96],
		[.084,.175,.137,411,101],[.086,.18,.143,402,102],
		[.147,.188,.149,362,106],[.151,.193,.153,355,106],
		[.217,.214,.156,314,108],[.22,.218,.16,306,109],
		[.281,.228,.148,260,110],[.326,.211,.125,222,102],
		[.364,.124,.105,202,70],[.38,.066,.075,190,52]])
	tailor(waist,[[-.188,.253,.18,665 if not samurai else 735,137],[-.179,.252,.187,656,131],
		[-.08,.234,.178,586,122],[.03,.201,.15,520,107],[.038,.208,.16,514,106],
		[.095,.195,.154,476,98],[.112,.175,.14,468,94]])
	tailor(head,[[-.023,.058,.074,181,37],[.014,.084,.106,156,47],
		[.052,.097,.133,125,51],[.091,.101,.132,94,53],[.119,.105,.124,74,54],
		[.166,.107,.117,50,48],[.198,.088,.099,32,39],[.224,.052,.067,20,24],[.237,0,0,16,1]])
	tailor(body,[[.309,.139,.153,233,63],[.335,.15,.151,216,68],
		[.38,.144,.145,190,59],[.411,.105,.109,161,48]])
	if kind in [1,2]:
		shape(head,steel,[[.127,.222,.222],[.174,.132,.135],[.254,0,0]])
		strap(head,.119,.223,.223,.009,bronze)
	if kind in [3,5]:
		for i in 3:
			var y:=.135+i*.029
			strap(head,y,.124-i*.006,.142-i*.005,.007,Color("582621"))
		for d in [-1,1]:
			var horn:=shape(head,bronze,[[0,.019,.011],[.065,.027,.009],[.112,.014,.007],[.18,0,0]],Vector3(.059*d,.154,.098))
			horn.rotation.z=-d*.91
	if kind==4:
		strap(body,.04,.115,.066,.235,leather,Vector3(0,0,-.181))
		strap(body,.21,.118,.069,.021,bronze,Vector3(0,0,-.181))
	for j in 2:
		var tail:=Node3D.new()
		body.add_child(tail)
		scarf.append(tail)
		tail.position=Vector3(.064,.379,-.13)
		tail.visible=not samurai
		shape(tail,Color("9c1b16") if kind==0 else Color("e7a134"),[[0,.045,.018],[.139,.052,.012],[.29,.042,.008],[.49-j*.132,.02,.003]])
	for side in [".l",".r"]:
		var sign_x:=1 if side==".l" else -1
		tailor(joint("thigh"+side),[[-.057,.097,.107,636,60,74],[.093,.109,.116,695,60,75],
			[.209,.102,.116,781,56,86],[.283,.106,.112,822,54,91],[.358,.09,.104,868,51,100],
			[.39,.088,.095,901,47,102],[.456,.081,.087,923,39,104],[.484,.056,.062,941,27,113],[.504,.019,.023,954,17,114]],sign_x)
		tailor(joint("shin"+side),[[-.081,.018,.019,880,13,105],[-.065,.061,.061,891,29,108],[-.032,.081,.082,902,32,109],[.03,.082,.091,935,38,111],
			[.103,.078,.087,973,36,116],[.162,.071,.082,1010,32,119],
			[.265,.059,.066,1075,25,125],[.388,.046,.057,1140,22,132],[.45,.046,.051,1168,19,133]],sign_x)
		tailor(joint("shoe"+side),[[-.094,.068,.161,1226,29,146],[-.068,.073,.169,1210,28,145],
			[-.026,.07,.141,1192,24,139],[.018,.063,.108,1160,19,132],[.059,.05,.063,1134,18,131]],sign_x,.057)
		tailor(joint("upper"+side),[[-.088,.013,.012,221,9,107],[-.075,.055,.058,229,19,114],[-.044,.09,.089,245,25,120],[-.012,.102,.105,260,31,128],
			[.036,.094,.102,281,31,132],[.106,.088,.095,313,32,145],
			[.172,.08,.086,356,32,158],[.228,.081,.085,391,33,170],
			[.289,.067,.076,420,30,178],[.331,.062,.062,438,29,185],[.355,.046,.046,444,20,190],[.367,.018,.018,451,9,194]],sign_x)
		tailor(joint("lower"+side),[[-.046,.054,.063,401,27,171],[.042,.073,.075,456,31,200],
			[.106,.068,.071,495,29,210],[.171,.059,.063,526,24,227],[.23,.049,.053,566,20,238],
			[.284,.045,.047,597,17,246],[.299,.044,.043,603,17,246]],sign_x)
		if kind!=4 and (kind!=0 or sign_x==1):
			shoulder_plates(joints["upper"+side],sign_x)
		var palm:Node3D=joints["lower"+side]
		var glove:=Color("211f22")
		shape(palm,glove,[[.265,.04,.04],[.311,.055,.046],[.358,.05,.043],[.381,.026,.029],[.385,0,0]])
		for finger in 4:
			var knuckle:=shape(palm,Color("282536"),[[-.034,.008,.011],[0,.013,.018],[.032,.009,.011]],Vector3((finger-1.5)*.022,.348,.028))
			knuckle.rotation.x=.48
		shape(palm,glove,[[0,.019,.017],[.041,.021,.018],[.067,.01,.014]],Vector3(sign_x*.043,.307,.009)).rotation.z=sign_x*.66
	var sheath:=Node3D.new()
	waist.add_child(sheath)
	sheath.position=Vector3(.195,.04,.12)
	sheath.rotation.x=-1.79
	strap(sheath,0,.019,.024,.97,ink)
	for y in [.01,.073,.93]:
		strap(sheath,y,.021,.026,.016,bronze)
	var blade:=joint("blade")
	strap(blade,-.23,.016,.017,.295,ink)
	strap(blade,.057,.052,.057,.016,Color("91612c"))
	for j in 6: strap(blade,-.213+j*.026,.018,.019,.008,leather)
	katana(blade)
	blade_tip=Node3D.new()
	blade.add_child(blade_tip)
	blade_tip.position=Vector3.UP*.99
	fig.tip.free()
	fig.tip=Marker3D.new()
	blade_tip.add_child(fig.tip)
	add_child(human)
	human.dress(joints)
	update_pose(0)

func bone(key:String)->Transform3D:
	return source.get_bone_global_pose(links[key])

func segment(id:String,a:Vector3,b:Vector3)->void:
	var axis:=(b-a).normalized()
	var right:=axis.cross(Vector3.BACK)
	if right.length_squared()<.001: right=Vector3.LEFT
	right=right.normalized()
	joints[id].transform=Transform3D(Basis(right,axis,right.cross(axis)),a)

func update_pose(dt:float)->void:
	clock+=dt
	var hp:=bone("hips")
	var top:=bone("head")
	var waist:=Vector3(hp.origin.x*.54,.944+(hp.origin.y-.405)*.82-crouch*.22,hp.origin.z*.52)
	var up:=(top.origin-hp.origin).normalized()
	var shoulder:=waist+up*.48
	var torso:=bone("chest").basis.orthonormalized()
	joints.waist.transform=Transform3D(hp.basis.orthonormalized(),waist)
	joints.body.transform=Transform3D(torso,waist+up*.144)
	joints.head.transform=Transform3D(top.basis.orthonormalized(),waist+up*.566)
	for j in 2:
		scarf[j].rotation=Vector3(-2.47+j*.5+sin(clock*6+j)*.14,(-.28 if j else .21),0)
	for side in [".l",".r"]:
		var sign_x:=1.0 if side==".l" else -1.0
		var hip:=waist+hp.basis.x*.103*sign_x
		var a:=bone("upperleg"+side).origin
		var b:=bone("lowerleg"+side).origin
		var c:=bone("foot"+side).origin
		var knee:=hip+(b-a).normalized()*.428
		var foot:=knee+(c-b).normalized()*.42
		if climb:
			foot=hip+Vector3(0,-.57+.22*cos(clock*8)*sign_x,.26)
			knee=(hip+foot)*.5+Vector3.BACK*.26
		elif foot.y<.093 or crouch>.1:
			foot.y=.094
			knee=(hip+foot)*.5+Vector3.BACK*sqrt(maxf(0,.18-hip.distance_squared_to(foot)*.25))
		segment("thigh"+side,hip,knee)
		segment("shin"+side,knee,foot)
		joints["shoe"+side].position=foot
		var sh:=shoulder+torso.x*.198*sign_x
		var el:=sh+(bone("lowerarm"+side).origin-bone("upperarm"+side).origin).normalized()*.303
		var hand:=el+(bone("handslot"+side).origin-bone("lowerarm"+side).origin).normalized()*.344
		if actor.animator.current_animation=="Idle" and not climb:
			var breathe:=sin(clock*2.45)*.009
			el=sh+torso*Vector3(sign_x*.078,-.29+breathe,-.028)
			hand=el+torso*(Vector3(-.014,-.183,.281) if side==".r" else Vector3(.033,-.303,.156))
		if climb:
			hand=sh+Vector3(0,.25+.21*cos(clock*8)*sign_x,.3)
			el=(hand+sh)*.5+Vector3(sign_x*.08,-.11,-.16)
		segment("upper"+side,sh,el)
		segment("lower"+side,el,hand)
		if side==".r":
			joints.blade.transform=Transform3D(bone("handslot.r").basis.orthonormalized(),hand)
			if actor.animator.current_animation=="Idle" and not climb:
				joints.blade.basis=torso*Basis(Vector3.RIGHT,1.55)*Basis(Vector3.FORWARD,-.93)
			joints.blade.visible=not climb
	human.follow()
