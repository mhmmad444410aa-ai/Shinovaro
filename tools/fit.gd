extends SceneTree

func _initialize():
	# godot --headless --script tools/fit.gd -- /path/to/MakeHuman/base.obj
	var file=FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.READ)
	var positions:=PackedVector3Array()
	var active=false
	var surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var normal=PackedVector3Array()
	var faces=PackedInt32Array()
	while not file.eof_reached():
		var line=file.get_line().split(" ",false)
		if line.size()<2: continue
		match line[0]:
			"v":
				positions.append(Vector3(float(line[1]),float(line[2]),float(line[3]))*.1)
				normal.append(Vector3.ZERO)
			"g": active=line[1]=="body"
			"f":
				if not active: continue
				for k in range(2,line.size()-1):
					var a=int(line[1].get_slice("/",0))-1
					var b=int(line[k].get_slice("/",0))-1
					var c=int(line[k+1].get_slice("/",0))-1
					var n=(positions[b]-positions[a]).cross(positions[c]-positions[a])
					for i in [a,c,b]:
						normal[i]+=n
						faces.append(i)
	for i in faces:
		var v=positions[i]
		var x=absf(v.x)
		var side=3 if v.x>0 else 8
		var a=0
		var b=1
		var weight=smoothstep(.105,.265,v.y)
		if v.y>.57:
			a=1
			b=2
			weight=smoothstep(.58,.66,v.y)
		elif x>.154 and v.y>.07:
			a=1
			b=side
			weight=smoothstep(.15,.226,x)
			if x>.23:
				a=side
				b=side+1
				weight=smoothstep(-.049,.049,(x-.313)*.62+(.349-v.y)*.51+(v.z-.013)*.59)
		elif v.y<.045:
			a=0
			b=side+2
			weight=1.-smoothstep(-.07,.045,v.y)
			if v.y<-.2:
				a=side+2
				b=side+3
				weight=1.-smoothstep(-.435,-.315,v.y)
			if v.y<-.65:
				a=side+3
				b=side+4
				weight=1.-smoothstep(-.77,-.706,v.y)
		# Curl the open hand into the glove around the sword hilt.
		if a==side and b==side+1 and v.z>.155:
			var wrist=Vector3(signf(v.x)*.431,.245,.176)
			v=wrist+(v-wrist)*.17
		surface.set_bones(PackedInt32Array([a,b,0,0]))
		surface.set_weights(PackedFloat32Array([1.-weight,weight,0,0]))
		surface.set_normal(normal[i].normalized())
		surface.add_vertex(v)
	surface.index()
	print(ResourceSaver.save(surface.commit(),"res://characters/human.res",ResourceSaver.FLAG_COMPRESS))
	quit()
