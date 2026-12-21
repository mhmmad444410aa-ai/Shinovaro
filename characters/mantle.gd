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
var ink:=Color("10151e")
var indigo:=Color("202c40")
var steel:=Color("384658")
var red:=Color("9e2018")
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

func build(fig,kind:int)->void:
	actor=fig
	source=fig.rig.find_child("Skeleton3D")
	fig.rig.visible=false
	role=kind
	if kind:
		indigo=Color("62261f") if kind==5 else Color("514439")
		steel=Color("81362a") if kind==5 else Color("384453")
		red=Color("44251d")
	for i in source.get_bone_count():
		links[source.get_bone_name(i)]=i
	var waist:=joint("waist")
	shape(waist,indigo,[[-.16,.22,.165],[-.09,.203,.16],[.05,.16,.118],[.12,.149,.119]])
	for side in [-1,1]:
		var flap:=shape(waist,indigo,[[-.259,.118,.145],[-.089,.107,.133],[.031,.09,.124]],Vector3(side*.101,0,-.018))
		flap.rotation.z=side*.19
		flap.rotation.x=.19
	strap(waist,.015,.183,.147,.094,ink)
	for j in 3:
		strap(waist,.043+j*.016,.186,.151,.01,bronze).rotation.z=.045*j
	for s in [-1,1]:
		var pouch:=strap(waist,-.026,.064,.047,.106,leather,Vector3(s*.137,0,-.12))
		pouch.rotation.y=-s*.4
		strap(waist,.033,.068,.049,.012,bronze,pouch.position)
	var sheath:=Node3D.new()
	waist.add_child(sheath)
	sheath.position=Vector3(.19,.04,.12)
	sheath.rotation.x=-1.79
	strap(sheath,0,.023,.029,.97,ink)
	for y in [.01,.073,.93]:
		strap(sheath,y,.025,.031,.02,bronze)
	var body:=joint("body")
	shape(body,indigo,[[-.05,.16,.126],[.064,.152,.115],[.19,.201,.128],[.296,.217,.141],[.36,.16,.115],[.39,.083,.082]])
	for j in 4:
		strap(body,.048+j*.063,.17+j*.017,.125+j*.008,.025,ink).rotation.z=.13
	if kind:
		for i in 5:
			strap(body,.038+i*.061,.19+.012*i,.149,.054,steel)
	for j in 3:
		strap(body,.326+j*.032,.155-j*.012,.151-j*.012,.052,red).rotation.z=.11-j*.06
	for j in 2:
		var tail:=Node3D.new()
		body.add_child(tail)
		scarf.append(tail)
		tail.position=Vector3(.064,.39,-.13)
		shape(tail,red,[[0,.055,.027],[.139,.061,.019],[.29,.041,.013],[.49-j*.132,.028,.003]])
	var head:=joint("head")
	shape(head,ink,[[-.033,.071,.074],[.034,.094,.093],[.127,.107,.127],[.197,.089,.094],[.224,.035,.041],[.226,0,0]])
	strap(head,.079,.092,.116,.045,Color("a76b4a"),Vector3(0,0,.02))
	for s in [-1,1]:
		strap(head,.094,.026,.008,.008,ink,Vector3(s*.038,0,.129)).rotation.z=s*.14
	for j in 4:
		strap(head,.121+j*.016,.111-.003*j,.132-.004*j,.019,indigo).rotation.z=(j-2)*.047
	shape(head,indigo,[[-.018,.064,.067],[.069,.101,.115],[.085,.098,.121]],Vector3(0,0,.019))
	if kind:
		shape(head,steel,[[.093,.256,.248],[.212,.127,.119],[.244,.051,.051],[.25,0,0]])
		strap(head,.086,.257,.249,.013,bronze)
	for side in [".l",".r"]:
		var thigh:=joint("thigh"+side)
		shape(thigh,indigo,[[-.068,.089,.081],[.056,.112,.123],[.248,.113,.102],[.37,.086,.089],[.446,.075,.073]])
		for j in 3:
			strap(thigh,.285+.035*j,.111-.008*j,.102-.005*j,.027,indigo).rotation.z=.09
		var shin:=joint("shin"+side)
		shape(shin,ink,[[-.044,.083,.089],[.131,.08,.085],[.33,.053,.063],[.434,.046,.05]])
		for j in 7:
			strap(shin,.042+j*.042,.09-.0043*j,.094-.004*j,.035,steel if j in [0,6] else indigo).rotation.z=.079
		var shoe:=joint("shoe"+side)
		shape(shoe,ink,[[-.094,.06,.144],[-.067,.067,.15],[.003,.052,.112],[.039,.045,.068]],Vector3(0,0,.049))
		var upper:=joint("upper"+side)
		shape(upper,indigo,[[-.056,.067,.067],[.073,.086,.09],[.21,.079,.082],[.318,.066,.066]])
		if side==".l" or kind:
			for j in 3:
				strap(upper,-.034+j*.056,.108,.111,.049,steel)
				strap(upper,.012+j*.056,.109,.112,.008,bronze)
		var lower:=joint("lower"+side)
		shape(lower,leather,[[-.029,.058,.058],[.074,.065,.063],[.267,.043,.047],[.313,.038,.04]])
		for j in 5:
			strap(lower,.05+j*.043,.07-.004*j,.069-.004*j,.035,ink if j%2 else steel)
		strap(lower,.267,.049,.049,.015,bronze)
		strap(lower,.278,.045,.056,.109,ink)
	var blade:=joint("blade")
	strap(blade,-.23,.016,.017,.295,ink)
	strap(blade,.057,.052,.057,.016,bronze)
	shape(blade,Color("cbdbea"),[[.073,.026,.009],[.879,.021,.005],[.99,0,0]])
	blade_tip=Node3D.new()
	blade.add_child(blade_tip)
	blade_tip.position=Vector3.UP*.99
	fig.tip.free()
	fig.tip=Marker3D.new()
	blade_tip.add_child(fig.tip)
	update_pose(0)

func bone(key:String)->Transform3D:
	return source.get_bone_global_pose(links[key])

func segment(id:String,a:Vector3,b:Vector3)->void:
	joints[id].transform=Transform3D(Basis(Quaternion(Vector3.UP,(b-a).normalized())),a)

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
		var sh:=shoulder+torso.x*.205*sign_x
		var el:=sh+(bone("lowerarm"+side).origin-bone("upperarm"+side).origin).normalized()*.303
		var hand:=el+(bone("handslot"+side).origin-bone("lowerarm"+side).origin).normalized()*.344
		if climb:
			hand=sh+Vector3(0,.25+.21*cos(clock*8)*sign_x,.3)
			el=(hand+sh)*.5+Vector3(sign_x*.08,-.11,-.16)
		segment("upper"+side,sh,el)
		segment("lower"+side,el,hand)
		if side==".r":
			joints.blade.transform=Transform3D(bone("handslot.r").basis.orthonormalized(),hand)
			joints.blade.visible=not climb
