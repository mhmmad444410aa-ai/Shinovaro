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

func build(tint: Color, reach: float) -> void:
	for side in [-1,1]:
		var leg := Node3D.new()
		add_child(leg)
		legs.append(leg)
		leg.position = Vector3(side*.13,.81,side*.115)
		leg.rotation.z = side*.22
		loft(leg,Vector3.ZERO,[Vector3(-.74,.08,.08),Vector3(-.41,.11,.11),Vector3(-.32,.155,.14),Vector3(0,.13,.13)],ink)
		loft(leg,Vector3(.05,-.78,0),[Vector3(0,.17,.105),Vector3(.11,.13,.1)],Color("0d1622"))
		for h in [-.58,-.49,-.4]:
			loft(leg,Vector3(0,h,0),[Vector3(0,.116,.116),Vector3(.035,.12,.12)],tint)
	loft(self,Vector3.ZERO,[Vector3(.65,.31,.31),Vector3(.95,.195,.2),Vector3(1.32,.26,.32),Vector3(1.43,.14,.14)],ink)
	for h in [.97,1.09,1.21]:
		loft(self,Vector3(0,h,0),[Vector3(0,.24,.29),Vector3(.09,.28,.33)],tint.darkened(.42))
	loft(self,Vector3.UP*.88,[Vector3(0,.249,.25),Vector3(.085,.24,.25)],trim)
	loft(self,Vector3.UP*1.37,[Vector3(0,.16,.16),Vector3(.22,.255,.235),Vector3(.39,.21,.21),Vector3(.47,.09,.1),Vector3(.48,0,0)],ink)
	loft(self,Vector3(.145,1.59,0),[Vector3(0,.12,.19),Vector3(.057,.118,.19)],trim)
	loft(self,Vector3.UP*1.34,[Vector3(0,.26,.29),Vector3(.14,.27,.26)],tint)
	scarf = loft(self,Vector3(-.16,1.42,0),[Vector3(0,.09,.06),Vector3(.4,.08,.04),Vector3(.88,.01,.012)],tint)
	arm = Node3D.new()
	add_child(arm)
	arm.position = Vector3(0,1.29,.3)
	loft(arm,Vector3.ZERO,[Vector3(-.54,.09,.08),Vector3(-.23,.105,.095),Vector3(0,.125,.1)],ink)
	loft(arm,Vector3.ZERO,[Vector3(-.13,.17,.15),Vector3(.08,.135,.14),Vector3(.12,0,0)],tint)
	loft(arm,Vector3(.08,-.5,0),[Vector3(-.05,.06,.078),Vector3(.06,.06,.078)],trim)
	loft(arm,Vector3(.13,-.5,0),[Vector3(0,.045,.025),Vector3(reach-.74,.035,.018),Vector3(reach-.57,0,0)],Color("ecffff"),4).rotation.z=-1.45

func pose(dt: float, run: float, strike: float, guarding: bool) -> void:
	clock += dt
	scarf.rotation.z = 1.85+.13*sin(clock*7)
	for i in 2:
		legs[i].rotation.z = (1 if i else -1)*(.24+.58*sin(clock*14)*run)
	arm.rotation.z = 1.43 if guarding else .52+.08*sin(clock*4)+strike*1.78
	rotation.z = -.09*run-.055*strike
