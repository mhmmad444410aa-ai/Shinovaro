extends Node3D

var arm: Node3D
var legs: Array[Node3D] = []
var scarf: Node3D
var clock := 0.0
var ink := Color("17253a")
var trim := Color("edb758")

# Tapered elliptical cross sections, in local bone coordinates.
static func loft(parent: Node3D, at: Vector3, rings: Array, color: Color, sides := 9) -> MeshInstance3D:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(rings.size()-1):
		for i in sides:
			for k in [0,1,2,2,1,3]:
				var r: Vector3 = rings[j+(k>>1)]
				var a: float = TAU*(i+(k&1))/sides
				surface.add_vertex(Vector3(r.y*cos(a),r.x,r.z*sin(a)))
	surface.generate_normals()
	var item := MeshInstance3D.new()
	item.mesh = surface.commit()
	var mat := StandardMaterial3D.new()
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = color
	item.material_override = mat
	parent.add_child(item)
	item.position = at
	return item

var hips := Node3D.new()
var chest := Node3D.new()
var elbows: Array[Node3D] = []
var knees: Array[Node3D] = []
var shoulders: Array[Node3D] = []
var tails: Array[Node3D] = []
var grip := Node3D.new()
var role := 0
var running := 0.0
var action := 0.0
var lift := 0.0

func joint(parent: Node3D, pos: Vector3, angle:=0.0) -> Node3D:
	var node := Node3D.new()
	parent.add_child(node)
	node.position=pos
	node.rotation.z=angle
	return node

func layer(parent: Node3D, y: float, h: float, width: float, depth: float, colour: Color, taper:=1.0) -> MeshInstance3D:
	return loft(parent,Vector3.UP*y,[Vector3(0,0,0),Vector3(0,width,depth),Vector3(h,width*taper,depth*taper),Vector3(h,0,0)],colour,12)

func build(tint: Color, reach: float, kind:=0) -> void:
	role=kind
	ink=Color("0b101c")
	var cloth:=Color("222d42") if role==0 else Color("40333b")
	var steel:=Color("394756")
	var gold:=Color("d79039")
	if role==0:
		tint=Color("ff2915")
	add_child(hips)
	hips.position.y=.88
	hips.add_child(chest)
	for side in [-1,1]:
		var thigh:=joint(hips,Vector3(side*.075,0,side*.095))
		legs.append(thigh)
		loft(thigh,Vector3.ZERO,[Vector3(-.47,.071,.073),Vector3(-.39,.135,.134),Vector3(-.18,.15,.139),Vector3(.04,.13,.115)],cloth)
		layer(thigh,-.35,.038,.145,.14,ink)
		var shin:=joint(thigh,Vector3.DOWN*.414)
		knees.append(shin)
		layer(shin,-.397,.39,.057,.064,ink,1.76)
		for i in 5:
			layer(shin,-.35+.055*i,.037,.073+i*.007,.079+i*.007,steel,1.08).rotation.z=.14
		layer(shin,-.09,.12,.114,.107,ink,.93)
		layer(shin,-.06,.014,.117,.109,gold)
		var foot:=joint(shin,Vector3(.047,-.395,0))
		layer(foot,-.038,.093,.155,.083,ink,.68)
		layer(foot,-.044,.015,.155,.082,steel)
	loft(chest,Vector3.ZERO,[Vector3(-.158,.22,.26),Vector3(.105,.125,.156),Vector3(.414,.175,.237),Vector3(.513,.12,.166),Vector3(.56,.07,.07)],cloth)
	for i in 4:
		layer(chest,.115+i*.072,.064,.157+i*.011,.175+i*.015,ink,1.04)
		layer(chest,.116+i*.072,.012,.159+i*.011,.177+i*.015,steel)
	layer(chest,-.018,.115,.18,.231,ink,.92)
	layer(chest,.029,.036,.185,.235,tint)
	layer(chest,.015,.061,.056,.062,gold).position.x=.174
	var head:=joint(chest,Vector3(.047,.519,0),-.1)
	loft(head,Vector3.ZERO,[Vector3(-.036,.08,.094),Vector3(.096,.15,.133),Vector3(.218,.149,.133),Vector3(.283,.113,.109),Vector3(.314,.045,.047),Vector3(.316,0,0)],ink,14)
	layer(head,.103,.053,.088,.11,Color("a8623f"),.92).position.x=.083
	layer(head,.124,.015,.059,.084,Color("ffe991")).position.x=.116
	layer(head,.045,.065,.124,.126,ink).position.x=.043
	layer(head,.163,.043,.171,.145,cloth,.96)
	layer(head,.195,.009,.168,.144,gold)
	if role in [1,3,5]:
		var rim:=.42 if role==5 else .337
		layer(head,.175,.145,rim,rim,Color("302129"),.16)
		layer(head,.17,.019,rim,rim,gold)
		if role==5:
			for side in [-1,1]:
				layer(head,.18,.37,.05,.045,gold,.02).position.z=side*.14
	else:
		layer(head,.237,.076,.067,.073,ink).position.x=-.132
		layer(head,.286,.021,.071,.076,gold).position.x=-.132
	for i in 3:
		layer(chest,.452+i*.043,.062,.196-i*.008,.213-i*.012,tint).rotation.z=.1-i*.11
	for j in 2:
		var link:=joint(chest,Vector3(-.145,.535,j*.05))
		tails.append(link)
		for i in (8 if j==0 else 5):
			link=joint(link,Vector3.LEFT*(.164 if i else 0))
			var ribbon:=layer(link,0,.173,.076-.007*i,.021,tint if j==0 else tint.darkened(.23),.9)
			ribbon.rotation.z=PI*.5
	for side in [-1,1]:
		var upper:=joint(chest,Vector3(0,.402,.226*side))
		shoulders.append(upper)
		layer(upper,-.304,.335,.065,.067,ink,1.39)
		for i in 3:
			layer(upper,-.148+.065*i,.066,.132-i*.007,.128-i*.006,steel,.84)
			layer(upper,-.146+.065*i,.013,.134-i*.007,.13-i*.006,gold if i==0 else ink)
		var fore:=joint(upper,Vector3.DOWN*.293)
		elbows.append(fore)
		layer(fore,-.282,.29,.063,.061,cloth,1.35)
		for i in 4:
			layer(fore,-.241+i*.052,.029,.074+i*.005,.074+i*.005,ink if i else gold)
		layer(fore,-.338,.114,.068,.062,ink)
	elbows[1].add_child(grip)
	grip.position.y=-.277
	layer(grip,-.26,.365,.028,.028,Color("4f231d"))
	for i in 5:
		layer(grip,-.25+i*.055,.012,.032,.032,gold)
	layer(grip,.098,.028,.106,.098,gold)
	var length:=reach-.52
	for i in 6:
		var blade:=layer(grip,.127+length*i/6,length/6+.002,.028,.013,Color("defbff"),.05 if i==5 else 1.0)
		blade.position.x=-.0025*i*i
		blade.rotation.z=.03*i
		blade.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var sheath:=joint(hips,Vector3(0,.055,-.154),1.92)
	layer(sheath,-.18,1.47,.042,.04,ink)
	layer(sheath,1.22,.065,.046,.046,gold)

func pose(dt: float, run: float, strike: float, guarding: bool) -> void:
	clock+=dt
	running=move_toward(running,run,dt*9)
	action=move_toward(action,strike,dt*18)
	var walk:=sin(clock*14)
	var breath:=sin(clock*3)
	hips.position.y=.816+.009*breath-.042*running*absf(walk)-.048*action
	chest.rotation.z=-.12-.39*running-.24*action+.017*breath
	for i in 2:
		var d:=1 if i==0 else -1
		var sweep: float=walk*d
		legs[i].rotation.z=.34+d*.44+running*(sweep*.73-d*.48)+lift*(.6+d*.34)
		knees[i].rotation.z=-.73-running*maxf(0,-sweep)*.79-lift*.72
		knees[i].get_child(-1).rotation.z=-legs[i].rotation.z-knees[i].rotation.z
		var chain:=tails[i]
		chain.rotation.z=-.055+i*.155
		for j in (8 if i==0 else 5):
			chain=chain.get_child(-1)
			chain.rotation.z=.14*sin(clock*6-j*.89+i)+(.025 if j<3 else -.018)
	shoulders[0].rotation.z=.55+running*(.76*walk)+.51*action
	elbows[0].rotation.z=.89
	shoulders[1].rotation.z=.88 if guarding else -.51-.14*running+action*2.29
	elbows[1].rotation.z=.81 if guarding else 1.04-.98*action+.04*breath
	grip.rotation.z=(-1.91 if guarding else -1.81+action*.51)-running*.48
