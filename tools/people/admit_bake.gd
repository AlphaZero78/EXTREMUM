extends SceneTree
const ArmWeights=preload("res://tools/people/arm_weights.gd")
## Import the three admission roles and their tabletop props. Do not modify
## the shared skeleton or the exterior cast when regenerating indoor clothing.
const DEST="res://world/people/"
const UNIFORM=preload("res://world/people/uniform.res")

func _fail(reason:String) -> void:
	push_error(reason)
	quit(1)

func _masks(key:String,arrays:Array) -> PackedVector2Array:
	var xyz:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var dye:PackedColorArray=arrays[Mesh.ARRAY_COLOR]
	var bind:PackedInt32Array=arrays[Mesh.ARRAY_BONES]
	var data=PackedVector2Array()
	data.resize(xyz.size())
	var child=key.begins_with("admit_child_")
	for i in xyz.size():
		var p=xyz[i]
		var fibre=floori(dye[i].a*16.)
		var feature=dye[i].a*16.-fibre
		if bind[4*i]==12 and not child and fibre==1:
			# An opposed pair of fingers opens around the edge of the pass.
			var length=smoothstep(.048,.126,.843-p.y)
			if feature<.24:data[i]=Vector2(length,-1.)
			elif feature>.66:data[i]=Vector2(-.32*length,-1.)
			continue
	return data

func _initialize() -> void:
	var blob=FileAccess.open("res://tools/people/admit_cast.tmp",FileAccess.READ)
	if not blob or blob.get_buffer(4).get_string_from_ascii()!="HFM1":
		_fail("Run tools/people/admit_stage.py first.")
		return
	var bones=blob.get_buffer(blob.get_32()*12).to_vector3_array()
	if bones!=UNIFORM.get_meta("joint_origins"):
		_fail("Bind pose has changed.")
		return
	var count=0
	while not blob.eof_reached():
		var n=blob.get_16()
		if n==0:break
		var key=blob.get_buffer(n).get_string_from_ascii()
		if not key.begins_with("admit_") or not key.is_valid_identifier():
			_fail("Unexpected target "+key)
			return
		var size=blob.get_32()
		var elements=blob.get_32()
		var arrays=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=blob.get_buffer(12*size).to_vector3_array()
		arrays[Mesh.ARRAY_NORMAL]=blob.get_buffer(12*size).to_vector3_array()
		arrays[Mesh.ARRAY_COLOR]=blob.get_buffer(16*size).to_color_array()
		arrays[Mesh.ARRAY_TEX_UV]=blob.get_buffer(8*size).to_vector2_array()
		var joints=blob.get_buffer(16*size).to_int32_array()
		var weights=blob.get_buffer(16*size).to_float32_array()
		arrays[Mesh.ARRAY_INDEX]=blob.get_buffer(4*elements).to_int32_array()
		if key not in ["admit_ticket","admit_desk"]:
			arrays[Mesh.ARRAY_BONES]=joints
			arrays[Mesh.ARRAY_WEIGHTS]=weights
			if not key.ends_with("_2"):
				arrays[Mesh.ARRAY_TEX_UV2]=_masks(key,arrays)
				if not ArmWeights.convert(arrays):
					_fail("Arm weighting failed for "+key)
					return
		var mesh=ArrayMesh.new()
		mesh.resource_name=key
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		if mesh.get_surface_count()!=1:
			_fail("Invalid surface "+key)
			return
		mesh.set_meta("triangle_count",elements/3)
		mesh.set_meta("articulated",key.ends_with("_0") or key.ends_with("_1"))
		var err=ResourceSaver.save(mesh,DEST+key+".res",ResourceSaver.FLAG_COMPRESS)
		if err!=OK:
			_fail("Cannot save "+key)
			return
		count+=1
	print("ADMIT BAKE ",count," resources, ",bones.size()," shared joints")
	quit()
