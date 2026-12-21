extends RefCounted

static func grain()->ImageTexture:
	var img:=Image.create(512,512,false,Image.FORMAT_L8)
	var seeds:=PackedByteArray()
	seeds.resize(512*512)
	var gen:=RandomNumberGenerator.new()
	gen.seed=12694
	for i in seeds.size():seeds[i]=gen.randi()&255
	img.set_data(512,512,false,Image.FORMAT_L8,seeds)
	return ImageTexture.create_from_image(img)

static func photo(name:String)->ImageTexture:
	var img:=Image.load_from_file("res://.work/optics/"+name)
	assert(img!=null and not img.is_empty(),"Run tools/film/atlas.ps1 first")
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

static func shader(name:String,args:Dictionary)->ShaderMaterial:
	var source:=Shader.new()
	source.code=FileAccess.get_file_as_string("res://tools/film/"+name+".gdshader")
	var mat:=ShaderMaterial.new()
	mat.shader=source
	for arg in args:mat.set_shader_parameter(arg,args[arg])
	return mat

static func set_camera(cam:Camera3D,eye:Vector3,look:Vector3,fov:float,twist:=.0):
	cam.position=eye
	cam.look_at(look,Vector3.UP)
	cam.rotate_object_local(Vector3.FORWARD,twist)
	cam.fov=fov
