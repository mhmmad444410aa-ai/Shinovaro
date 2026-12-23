extends Skeleton3D
# Bind the fitted MakeHuman mesh to the same moving points as the armour.
const HUMAN = preload("res://characters/human.res")
var targets:Array[Node3D]=[]

func bind_segment(parts:Dictionary,key:String,start:Vector3,axis:=Vector3.UP,length:=1.0)->void:
	var i:=get_bone_count()
	add_bone(key.replace(".","_"))
	targets.append(parts[key])
	var basis:=Basis.IDENTITY
	if axis.y<0:
		var right:=axis.cross(Vector3.BACK).normalized()
		basis=Basis(right,axis.normalized(),right.cross(axis.normalized()))
	var fit:=.96
	if key in ["body","waist"]: fit=1.52
	if key.begins_with("upper"): fit=1.25
	if key=="head": fit=1.36
	if key.begins_with("shoe"): fit=1.54
	set_bone_rest(i,Transform3D(basis.scaled_local(Vector3(fit,axis.length()/length,fit)),start))

func dress(parts:Dictionary)->void:
	bind_segment(parts,"waist",Vector3(0,.073,.014))
	bind_segment(parts,"body",Vector3(0,.217,.015),Vector3.UP*.308,.336)
	bind_segment(parts,"head",Vector3(0,.634,.028))
	for side in [".l",".r"]:
		var s:=1. if side==".l" else -1.
		bind_segment(parts,"upper"+side,Vector3(s*.168,.525,.015),Vector3(s*.145,-.176,-.002),.303)
		bind_segment(parts,"lower"+side,Vector3(s*.313,.349,.013),Vector3(s*.118,-.104,.163),.307)
		bind_segment(parts,"thigh"+side,Vector3(s*.11,.049,.012),Vector3(s*.048,-.418,.02),.428)
		bind_segment(parts,"shin"+side,Vector3(s*.158,-.369,.032),Vector3(s*.062,-.376,-.033),.42)
		bind_segment(parts,"shoe"+side,Vector3(s*.22,-.745,-.001))
	var model:=MeshInstance3D.new()
	model.mesh=HUMAN
	var cloth:=StandardMaterial3D.new()
	cloth.albedo_color=Color("121825")
	cloth.roughness=.84
	model.material_override=cloth
	model.custom_aabb=AABB(Vector3(-1.5,-1,-1.5),Vector3(3,4,3))
	model.skeleton=NodePath("..")
	var binding:=Skin.new()
	for i in get_bone_count():
		binding.add_bind(i,get_bone_rest(i).affine_inverse())
	model.skin=binding
	add_child(model)

func follow()->void:
	for i in targets.size():
		set_bone_pose(i,targets[i].transform)
