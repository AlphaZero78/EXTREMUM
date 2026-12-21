extends RefCounted
## Offline skin conversion. The input format retains the 16 control joints
## for every garment. Convert each two-anchor sleeve to a short sequence of
## rigid frames. Only the two nearest samples are needed by a vertex.
const Rig=preload("res://world/people/armature.gd")

static func convert(data:Array)->bool:
	var positions:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var indices:PackedInt32Array=data[Mesh.ARRAY_BONES]
	var weights:PackedFloat32Array=data[Mesh.ARRAY_WEIGHTS]
	for row in positions.size():
		var base=row*4
		var hand=-1
		var arm=-1
		var lower=-1
		var chest=-1
		var other=-1
		var root=0
		for k in range(base,base+4):
			var id=indices[k]
			if weights[k]<=.000001:
				other=k
				continue
			match id:
				1:chest=k
				10,13:arm=k;root=id
				11,14:lower=k;root=id-1
				12,15:hand=k;root=id-2
		if root==0:continue
		var helper=Rig.BASE if root==10 else Rig.BASE+Rig.PER_SIDE
		var a=-1
		var b=-1
		var first=-1
		var final=-1
		var middle=-1
		if arm>=0 and lower>=0:
			a=arm;b=lower;first=root;final=helper+9;middle=helper+3
		elif lower>=0 and hand>=0:
			a=lower;b=hand;first=root+1;final=root+2;middle=helper+6
		elif chest>=0 and arm>=0:
			a=chest;b=arm;first=1;final=root;middle=helper
		if a>=0:
			var mass=weights[a]+weights[b]
			var portion=weights[b]/mass*4.
			var left=clampi(floori(portion),0,3)
			var w=clampf(portion-left,0.,1.)
			indices[a]=first if left==0 else middle+left-1
			indices[b]=final if left==3 else middle+left
			weights[a]=mass*(1.-w)
			weights[b]=mass*w
		elif lower>=0 and other>=0:
			# Keep the fabric at the elbow on the bend frame. Only the distal
			# part of the forearm adopts the full turn of the wrist. A common
			# sleeve cut (y) keeps rings, cuff trim and fasteners in register.
			var f=(1.-smoothstep(.897,.993,positions[row].y))*2.
			var mass=weights[lower]
			indices[lower]=helper+10 if f>=1. else helper+9
			indices[other]=root+1 if f>=1. else helper+10
			var w=f-1. if f>=1. else f
			weights[lower]=mass*(1.-w)
			weights[other]=mass*w
		# Avoid unsigned quantization of an out-of-range skin coefficient.
		var total=.0
		for i in range(base,base+4):
			if indices[i]<0 or indices[i]>=Rig.COUNT or not is_finite(weights[i]) or weights[i]<-.000001 or weights[i]>1.000001:
				push_error("Invalid sleeve mapping at vertex %d, bone %d, fraction %.6f"%[row,indices[i],weights[i]])
				return false
			total+=weights[i]
		if absf(total-1.)>.00002:
			push_error("Non-unit skin mass at vertex %d"%row)
			return false
	data[Mesh.ARRAY_BONES]=indices
	data[Mesh.ARRAY_WEIGHTS]=weights
	return true
