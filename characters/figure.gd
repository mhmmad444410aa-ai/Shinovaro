extends Node3D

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

const HERO=preload("res://assets/rigs/Rogue_Hooded.glb")
const GUARD=preload("res://assets/rigs/Knight.glb")
const BRUTE=preload("res://assets/rigs/Barbarian.glb")
var rig:Node3D
var animator:AnimationPlayer
var lift:=0.0
var role:=0
var hurt:=0.0
var dodge:=false
var charging:=false
var action_left:=0.0
var strike_index:=0
var scarf_root:Node3D
var weapon:Node3D
var tip:Marker3D
var look:=1
var menu:=false

func band(parent:Node3D,y:float,w:float,d:float,h:float,c:Color)->MeshInstance3D:
	return loft(parent,Vector3.UP*y,[Vector3(0,0,0),Vector3(0,w,d),Vector3(h,w,d),Vector3(h,0,0)],c,12)

func build(_tint:Color,reach:float,kind:=0)->void:
	role=kind
	var scene:PackedScene=HERO if role in [0,4] else (BRUTE if role in [3,5] else GUARD)
	rig=scene.instantiate()
	add_child(rig)
	rig.scale=Vector3(.69,1.02,.69)
	var skeleton:Skeleton3D=rig.find_child("Skeleton3D")
	animator=rig.find_child("AnimationPlayer")
	animator.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for name in ["Idle","Running_A","Jump_Idle","Blocking","2H_Melee_Idle"]:
		animator.get_animation(name).loop_mode=Animation.LOOP_LINEAR
	for mesh in rig.find_children("*","MeshInstance3D"):
		var item:MeshInstance3D=mesh
		var n:=str(item.name)
		if not ("_Body" in n or "_Head" in n or "_Arm" in n or "_Leg" in n):
			item.visible=(role==2 and n=="Round_Shield") or (role==5 and n in ["Barbarian_Hat","Barbarian_Cape"]) or (role==1 and n=="Knight_Helmet") or (role==4 and n=="Knife_Offhand")
		if "_Head" in n:
			var arrays:=item.mesh.surface_get_arrays(0)
			var verts:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
			for i in verts.size():
				verts[i]=Vector3(0,1.21,0)+(verts[i]-Vector3(0,1.21,0))*.59
			arrays[Mesh.ARRAY_VERTEX]=verts
			var replacement:=ArrayMesh.new()
			replacement.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
			replacement.surface_set_material(0,item.get_active_material(0))
			item.mesh=replacement
		if "_Helmet" in n or "_Hat" in n:
			item.scale*=.59
			item.position*=.59
		if role==0 and item.visible:
			var mat:=StandardMaterial3D.new()
			mat.albedo_color=Color("162237" if "_Body" in n else "0c1424")
			mat.roughness=.63
			mat.rim_enabled=true
			mat.rim=.29
			item.material_override=mat
		if item.visible and role in [1,2,3,5]:
			var mail:StandardMaterial3D=item.get_active_material(0).duplicate()
			mail.albedo_color=Color("64728c" if role in [1,2] else "985840")
			item.material_override=mail
	if role in [0,4]:
		var mask:=BoneAttachment3D.new()
		skeleton.add_child(mask)
		mask.bone_name="head"
		var c:=Color("132037") if role==0 else Color("432439")
		loft(mask,Vector3(0,0,.058),[Vector3(-.012,.17,.18),Vector3(.114,.265,.287),Vector3(.19,.298,.308),Vector3(.227,.279,.31)],c,16)
		for j in 3:
			band(mask,.086+j*.044,.262+j*.016,.27+j*.015,.009,Color("263044")).position.z=.074
		band(mask,.21,.244,.222,.068,Color("ab6743")).position.z=.131
		band(mask,.279,.335,.335,.062,c).position.z=.045
		band(mask,.341,.33,.321,.016,Color("9e783d")).position.z=.038
		for d in [-1,1]:
			var eye:=band(mask,.229,.077,.021,.026,Color("ffdc91"))
			eye.position+=Vector3(d*.109,0,.344)
			eye.rotation.z=d*.19
			eye.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		var chest:=skeleton.get_node("chest")
		for j in 4:
			band(chest,-.205+j*.082,.381+j*.013,.39,.08,Color("1c3044"))
			band(chest,-.206+j*.082,.387+j*.013,.396,.009,Color("aa7035"))
	weapon=skeleton.get_node("handslot_r")
	band(weapon,-.3,.035,.035,.47,ink)
	for i in 7:
		band(weapon,-.3+.053*i,.039,.039,.017,trim)
	band(weapon,.15,.137,.122,.038,trim)
	var length:=reach*.88
	var blade:=loft(weapon,Vector3.UP*.18,[Vector3(0,.034,.017),Vector3(length*.87,.028,.016),Vector3(length,0,0)],Color("ddffff"),4)
	blade.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	tip=Marker3D.new()
	weapon.add_child(tip)
	tip.position.y=length+.18
	if role in [0,4]:
		scarf_root=Node3D.new()
		skeleton.get_node("chest").add_child(scarf_root)
		scarf_root.position.y=.24
		var col:=Color("c91912") if role==0 else Color("d2ad68")
		for j in 3:
			band(scarf_root,-.062+j*.046,.371-j*.008,.36,.065,col).rotation.z=.09*j-.17
		for i in 2:
			var ribbon:=loft(scarf_root,Vector3(0,.045,-.18),[Vector3(0,.094,.062),Vector3(.57,.078,.072),Vector3(1.39-i*.37,0,.012)],col)
			ribbon.rotation.x=-1.76+i*.29
	pose(0,0,0,false)

func play_clip(key:String,seconds:=0.0,blend:=.07,reset:=false)->void:
	if not reset and animator.current_animation==key:
		return
	var rate:=animator.get_animation(key).length/seconds if seconds>0 else 1.0
	animator.play(key,blend,rate)
	if reset:
		animator.seek(0,true)

func swing(index:int,seconds:float)->void:
	strike_index=index
	action_left=seconds
	var key:String=["1H_Melee_Attack_Slice_Diagonal","1H_Melee_Attack_Slice_Horizontal","1H_Melee_Attack_Stab","2H_Melee_Attack_Chop","2H_Melee_Attack_Spin"][index]
	play_clip(key,seconds,.035,true)

func pose(dt:float,run:float,wind:float,guarding:bool)->void:
	clock+=dt
	animator.advance(dt)
	rig.rotation.y=look*(.58 if menu else 1.36)
	if scarf_root:
		scarf_root.rotation.x=.12*sin(clock*6)-.21*run
	action_left=maxf(0,action_left-dt)
	if hurt>0:
		action_left=0
		play_clip("Hit_A",.34)
	elif dodge:
		action_left=0
		play_clip("Dodge_Forward",.29)
	elif action_left>0:
		return
	elif wind>0 or charging:
		play_clip("2H_Melee_Idle")
	elif guarding:
		play_clip("Blocking")
	elif lift>.24:
		play_clip("Jump_Idle")
	elif run>.2:
		play_clip("Running_A",.52)
	else:
		play_clip("Idle")
