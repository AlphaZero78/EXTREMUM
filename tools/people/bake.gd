extends SceneTree
const ArmWeights=preload("res://tools/people/arm_weights.gd")
## Godot 4, --headless --path . --script res://tools/people/bake.gd
## Writes skinned engine-native mesh assets, no scene tree needed at runtime.
const DEST="res://world/people/"
func _initialize() -> void:
	var coach="--coach" in OS.get_cmdline_user_args()
	var source="coach_cast.hfm" if coach else "cast.hfm"
	var blob=FileAccess.open("res://tools/people/"+source,FileAccess.READ)
	if not blob or blob.get_buffer(4).get_string_from_ascii()!="HFM1":
		push_error("Run tailor.py first.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST))
	var bones=blob.get_buffer(blob.get_32()*12).to_vector3_array()
	var skin=Skin.new()
	for j in bones.size():skin.add_bind(j,Transform3D(Basis.IDENTITY,-bones[j]))
	skin.set_meta("joint_origins",bones)
	var error=OK
	if ResourceLoader.exists(DEST+"uniform.res"):
		var existing=load(DEST+"uniform.res")
		if existing.get_meta("joint_origins")!=bones:
			push_error("Different skeleton. Check BONES before baking.")
			quit(1)
			return
	else:
		error=ResourceSaver.save(skin,DEST+"uniform.res",ResourceSaver.FLAG_COMPRESS)
		if error!=OK:push_error("Cannot bake rig");quit(1);return
	var count=0
	while not blob.eof_reached():
		var n=blob.get_16()
		if n==0:break
		var key=blob.get_buffer(n).get_string_from_ascii()
		if coach!=key.begins_with("coach_"):
			push_error("Wrong target for "+key)
			quit(1)
			return
		var size=blob.get_32()
		var elements=blob.get_32()
		var surfaces=[]
		surfaces.resize(Mesh.ARRAY_MAX)
		surfaces[Mesh.ARRAY_VERTEX]=blob.get_buffer(12*size).to_vector3_array()
		surfaces[Mesh.ARRAY_NORMAL]=blob.get_buffer(12*size).to_vector3_array()
		surfaces[Mesh.ARRAY_COLOR]=blob.get_buffer(16*size).to_color_array()
		surfaces[Mesh.ARRAY_TEX_UV]=blob.get_buffer(8*size).to_vector2_array()
		surfaces[Mesh.ARRAY_BONES]=blob.get_buffer(16*size).to_int32_array()
		surfaces[Mesh.ARRAY_WEIGHTS]=blob.get_buffer(16*size).to_float32_array()
		surfaces[Mesh.ARRAY_INDEX]=blob.get_buffer(4*elements).to_int32_array()
		if not key.ends_with("_2") and not ArmWeights.convert(surfaces):
			push_error("Arm weighting failed for "+key)
			quit(1)
			return
		var mesh=ArrayMesh.new()
		mesh.resource_name=key
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,surfaces)
		if mesh.get_surface_count()!=1:
			push_error("Invalid surface "+key)
			quit(1)
			return
		mesh.set_meta("triangle_count",elements/3)
		mesh.set_meta("articulated",not key.ends_with("_2"))
		error=ResourceSaver.save(mesh,DEST+key+".res",ResourceSaver.FLAG_COMPRESS)
		if error!=OK:push_error("Cannot bake "+key);quit(1);return
		count+=1
	print("Skinned ",count," meshes, ",bones.size()," joint bind poses.")
	quit()
