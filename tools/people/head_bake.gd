extends SceneTree
## Native paired surfaces. Skinned using the same bind pose as the outerwear.
const HEAD="res://world/people/heads/"
const FACE=preload("res://world/people/countenance.gdshader")
const HAIR=preload("res://world/people/groom.gdshader")
var hair=ShaderMaterial.new()
var pigments={}
var summary=[]

func surface(file:FileAccess,mesh:ArrayMesh,is_face:bool,shader:Material)->int:
	var count=file.get_32()
	var faces=file.get_32()
	var a=[]
	a.resize(Mesh.ARRAY_MAX)
	var flags=0
	a[Mesh.ARRAY_VERTEX]=file.get_buffer(12*count).to_vector3_array()
	a[Mesh.ARRAY_NORMAL]=file.get_buffer(12*count).to_vector3_array()
	a[Mesh.ARRAY_COLOR]=file.get_buffer(16*count).to_color_array()
	a[Mesh.ARRAY_TEX_UV]=file.get_buffer(8*count).to_vector2_array()
	a[Mesh.ARRAY_TEX_UV2]=file.get_buffer(8*count).to_vector2_array()
	if is_face:
		a[Mesh.ARRAY_CUSTOM0]=file.get_buffer(16*count).to_float32_array()
		a[Mesh.ARRAY_CUSTOM1]=file.get_buffer(4*count)
		flags=Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		flags|=Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
	else:
		a[Mesh.ARRAY_CUSTOM0]=file.get_buffer(4*count)
		flags=Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
	a[Mesh.ARRAY_BONES]=file.get_buffer(16*count).to_int32_array()
	a[Mesh.ARRAY_WEIGHTS]=file.get_buffer(16*count).to_float32_array()
	a[Mesh.ARRAY_INDEX]=file.get_buffer(12*faces).to_int32_array()
	var idx=mesh.get_surface_count()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],{},flags)
	if mesh.get_surface_count()!=idx+1:return -1
	mesh.surface_set_material(idx,shader)
	mesh.surface_set_name(idx,"Face" if is_face else "Groom")
	return faces

func _initialize():
	var baked="res://.work/field13/heads.bin" if "--station" in OS.get_cmdline_user_args() else "res://.work/heads7/heads.bin"
	var data=FileAccess.open(baked,FileAccess.READ)
	if not data or data.get_buffer(4).get_string_from_ascii()!="HFD3":
		push_error("Run head_sculpt.py before baking.")
		quit(1)
		return
	hair.shader=HAIR
	while not data.eof_reached():
		var size=data.get_16()
		if size==0:break
		var label=data.get_buffer(size).get_string_from_ascii()
		var fabric=data.get_32()
		var pigment=Vector3(data.get_float(),data.get_float(),data.get_float())
		var seniority=data.get_float()
		var iris=data.get_float()
		var brow=Vector4(data.get_float(),data.get_float(),data.get_float(),data.get_float())
		var brow_end=data.get_float()
		var mouth_height=data.get_float()
		var breath_origin=Vector3(0.,data.get_float(),data.get_float())
		if not pigments.has(fabric):pigments[fabric]=load(HEAD+"pigment_"+str(fabric)+".res")
		if not pigments[fabric] or pigments[fabric].get_size().x<768:
			push_error("Missing cranial colour tile. Run skin_tiles.gd.")
			quit(1)
			return
		var material=ShaderMaterial.new()
		material.shader=FACE
		material.set_shader_parameter("dermis",pigments[fabric])
		material.set_shader_parameter("cheek_ref",pigment)
		material.set_shader_parameter("age",seniority)
		material.set_shader_parameter("hazel",iris)
		material.set_shader_parameter("arch",brow)
		material.set_shader_parameter("brow_end",brow_end)
		material.set_shader_parameter("mouth_height",mouth_height)
		var mesh=ArrayMesh.new()
		mesh.resource_name=label
		var count=surface(data,mesh,true,material)
		var locks=surface(data,mesh,false,hair)
		if count<0 or locks<0 or mesh.get_surface_count()!=2:
			push_error("Invalid portrait "+label)
			quit(1)
			return
		mesh.set_meta("breath_origin",breath_origin)
		mesh.set_meta("triangle_count",count+locks)
		mesh.set_meta("skin_triangles",count)
		mesh.set_meta("hair_triangles",locks)
		var err=ResourceSaver.save(mesh,HEAD+label+".res",ResourceSaver.FLAG_COMPRESS)
		if err!=OK:
			push_error("Could not save portrait "+label)
			quit(1)
			return
		summary.append([label,count,locks])
	print("Baked ",summary.size()," skinned portraits and ",pigments.size()," shared UV maps.")
	if summary.is_empty():quit(1)
	else:quit()
