extends SceneTree
## Isolated model review. This does not instantiate any game, town, resident
## or archive. It leaves window glass out to check the actual apertures.
const Yard=preload("res://world/fittings.gd")
const Saloon=preload("res://world/industrial/saloon.gd")
const Materials=preload("res://world/foundry.gdshader")
var scene=Node3D.new()
var cam=Camera3D.new()
var errors=[]
var material=ShaderMaterial.new()
var signalled={}
func _initialize():
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	call_deferred("main")

func setup():
	root.add_child(scene)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("63859e")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("7696b4")
	env.ambient_light_energy=.54
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_white=5.
	env.tonemap_exposure=.99
	env.glow_enabled=true
	env.glow_strength=.91
	env.glow_intensity=.593
	env.glow_bloom=.035
	env.glow_hdr_threshold=1.24
	env.glow_blend_mode=Environment.GLOW_BLEND_MODE_SCREEN
	env.ssao_enabled=true
	var sky=WorldEnvironment.new()
	sky.environment=env
	scene.add_child(sky)
	root.msaa_3d=Viewport.MSAA_2X
	root.screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA
	cam.near=.018
	cam.far=134.
	scene.add_child(cam)
	var noise=FastNoiseLite.new()
	noise.seed=7101
	noise.frequency=.044
	var texture=noise.get_seamless_image(384,384,false,false,.23)
	texture.convert(Image.FORMAT_RGBA8)
	texture.generate_mipmaps()
	material.shader=Materials
	material.set_shader_parameter("grit",ImageTexture.create_from_image(texture))
	material.set_shader_parameter("dark",.618)
	material.set_shader_parameter("patina",.318)
	material.set_shader_parameter("snow",0.)
	material.set_shader_parameter("grid",1.)
	for x in [-4.804,-2.402,0.,2.402,4.804]:
		var light=OmniLight3D.new()
		scene.add_child(light)
		light.position=Vector3(x,4.06,0.)
		light.light_color=Color("ffc37e")
		light.omni_range=3.61
		light.light_energy=1.35
		light.light_specular=.116
		light.omni_attenuation=1.08
		light.light_size=.278
		light.shadow_enabled=absf(x)<3.
	var sun=DirectionalLight3D.new()
	scene.add_child(sun)
	sun.look_at(Vector3(.26,-.65,-1.),Vector3.UP)
	sun.light_color=Color("cde3f6")
	sun.light_energy=1.046
	sun.directional_shadow_max_distance=35.
	sun.shadow_enabled=true

func layer(fine:bool):
	var k=Yard.new(465)
	Saloon.new(k).build(fine)
	var mesh=MeshInstance3D.new()
	mesh.mesh=k.finish()
	mesh.material_override=material
	scene.add_child(mesh)
	print("SALOON ",("detail" if fine else "base"),"  tri=",int(mesh.mesh.surface_get_array_index_len(0)/3.),"  aabb=",mesh.mesh.get_aabb())
	var arrays=mesh.mesh.surface_get_arrays(0)
	var verts=arrays[Mesh.ARRAY_VERTEX]
	var indices=arrays[Mesh.ARRAY_INDEX]
	var uv=arrays[Mesh.ARRAY_TEX_UV2]
	var marked=0
	var nearest=999.
	for i in verts.size():
		var p=verts[i]
		if uv[i].x==216.:marked+=1
		if absf(p.x)<5.65 and p.y>1.854 and p.y<3.84:nearest=minf(nearest,absf(p.z))
	if nearest<.50:errors.append("aisle "+str(nearest))
	if marked==0:errors.append("interior marker")
	print("interior vertices ",marked,"   aisle free to |z|=",nearest)
	# Test the actual tessellated cabin for accidental caps and opaque panes.
	for i in range(0,indices.size(),3):
		var a=verts[indices[i]]
		var b=verts[indices[i+1]]
		var c=verts[indices[i+2]]
		if maxf(a.y,maxf(b.y,c.y))<2.81 or minf(a.y,minf(b.y,c.y))>3.64:continue
		for seat in 8:
			var x=(seat-3.5)*1.201
			if maxf(a.x,maxf(b.x,c.x))<x or minf(a.x,minf(b.x,c.x))>x:continue
			for s in [-1.,1.]:
				for y in [2.859,3.31,3.588]:
					var point=Geometry3D.segment_intersects_triangle(Vector3(x,y,s*1.271),Vector3(x,y,s*1.668),a,b,c)
					if point!=null:signalled[str([s,seat,y])]=true

func shot(label:String,eye:Vector3,toward:Vector3,fov:float):
	cam.position=eye
	cam.look_at(toward,Vector3.UP)
	cam.fov=fov
	for j in 6:await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	if pic.save_png("res://evidence/industrial_saloon_"+label+".png")!=OK:errors.append(label)

func main():
	setup()
	layer(false)
	layer(true)
	if not signalled.is_empty():errors.append(signalled)
	await shot("aisle",Vector3(5.469,3.257,-.051),Vector3(-2.31,3.13,.082),59.)
	await shot("tea",Vector3(.311,3.225,-.443),Vector3(1.216,2.923,1.118),57.)
	await shot("racks",Vector3(-1.914,3.889,.371),Vector3(.006,4.04,-1.013),39.)
	await shot("door",Vector3(3.148,3.279,.237),Vector3(6.11,3.194,.037),52.)
	await shot("window",Vector3(2.644,3.09,4.17),Vector3(.772,3.076,.634),34.)
	await shot("lights",Vector3(-4.636,3.172,.074),Vector3(.95,4.096,-.398),43.)
	await shot("map",Vector3(4.926,3.317,-.623),Vector3(5.926,3.191,-.9),59.)
	await shot("coach",Vector3(8.7,3.724,10.26),Vector3(1.24,2.53,0.),37.)
	print("SALOON clear rays ",48-signalled.size()," / 48   faults ",errors)
	quit(0 if errors.is_empty() else 1)
