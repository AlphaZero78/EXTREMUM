extends ColorRect
## Overlay is drawn on the actual 3D valley before any placards or menus.
const R=preload("res://camp/rules.gd")
const LENS=preload("res://camp/weather.gdshader")
var grid=Image.create(R.BOUNDS.size.x,R.BOUNDS.size.y,false,Image.FORMAT_RGBA8)
var reference
var texture_map:ImageTexture
var thermal:ShaderMaterial
var bounds=R.BOUNDS
var last=[]
var g
var camera:Camera3D
var heat={}
var warming={}
var temp_view=true
var geology=.0
var coverage=.0
var blend=.0
var arrows=.0
var clock=.0
# Keep freezing and indoor warmth at fixed hues. Spread the local cold
# end over the blue band as the forecast falls below the usual range.
var marks=[-15.,-7.,0.,10.,21.]
func set_temperature_scale(ambient:float):
	var cold=minf(-15.,floorf((ambient-5.)/5.)*5.)
	marks=[cold,minf(-7.,cold+10.),0.,10.,21.]

func temperature_value(degrees:float)->float:
	for i in 4:
		if degrees<=marks[i+1]:
			return (i+clampf(inverse_lerp(marks[i],marks[i+1],degrees),0.,1.))*.25
	return 1.

const BANDS=[Vector2(.0,.246),Vector2(.146,.42),Vector2(.365,.571),Vector2(.526,.673),Vector2(.661,.89),Vector2(.881,1.)]
func palette(value:float)->Color:
	# Same ramp as the time-dependent overlay shader.
	var tint=colors[0]
	for i in BANDS.size():tint=tint.lerp(colors[i+1],smoothstep(BANDS[i].x,BANDS[i].y,value))
	return tint

var colors=[Color("181d47"),Color("2c5bb9"),Color("26add7"),Color("c5d1bb"),Color("f4ad4b"),Color("e95128"),Color("ffd185")]

func install(model,eye):
	g=model
	camera=eye
	name="ValleyWeather"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	grid.fill(Color.BLACK)
	texture_map=ImageTexture.create_from_image(grid)
	thermal=ShaderMaterial.new()
	thermal.shader=LENS
	thermal.set_shader_parameter("chart",texture_map)
	var bed=Image.create(bounds.size.x,bounds.size.y,false,Image.FORMAT_R8)
	bed.fill(Color.BLACK)
	for point in g.seams:
		var texel=point-bounds.position
		bed.set_pixel(texel.x,texel.y,Color(g.seams[point]/100.,0.,0.))
	thermal.set_shader_parameter("seam_map",ImageTexture.create_from_image(bed))
	material=thermal
	hide()

func mark_room(b:Dictionary):
	var dim=g.size_for(b.kind,b.rot)
	var center=Vector2i(b.pos)
	var active=b.warm or b.kind=="mill" and b.active or b.get("heat_sent",0)>0
	if not active:return
	var span=Vector2i(int(dim.x/2),int(dim.y/2))
	var inside=18. if b.kind in ["house","dorm","ward","station"] else 21. if b.kind in ["mill","heater","plant"] else 15.
	if b.get("heat_need",0)>0 and b.heat_sent<b.heat_need:
		inside=lerpf(g.air.outdoor(center,g.temperature),inside,float(b.heat_sent)/b.heat_need)
	var r=3 if b.kind in ["house","glass","ward"] else 5
	if b.kind=="station":span.y+=2
	for i in range(-span.x-r,span.x+r+1):
		for j in range(-span.y-r,span.y+r+1):
			var d=Vector2(maxi(0,absi(i)-span.x),maxi(0,absi(j)-span.y)).length()
			var pt=center+Vector2i(i,j)
			if d==0:
				heat[pt]=inside
			elif d<r:
				var falloff=pow(1.-d/float(r),2.)*(10. if b.kind=="heater" else 6.)
				warming[pt]=maxf(warming.get(pt,0.),falloff)

func reading(p:Vector2i)->float:
	if not temp_view:return g.air.vector(p).length()
	if p in heat:return heat[p]
	return g.air.outdoor(p,g.temperature)+warming.get(p,0.)

func refresh():
	set_temperature_scale(g.temperature)
	heat.clear()
	warming.clear()
	for b in g.s.buildings.values():mark_room(b)
	for cell in g.s.pipes:
		if cell in g.safe_doors:warming[cell]=maxf(warming.get(cell,0.),3.32)
	for y in range(bounds.position.y,bounds.end.y):
		for x in range(bounds.position.x,bounds.end.x):
			var pos=Vector2i(x,y)
			var air=g.air.vector(pos)
			var room=heat.get(pos,g.air.outdoor(pos,g.temperature)+warming.get(pos,0.))
			var shade=temperature_value(room)
			var c=Color(clampf(air.length()/20.,.0,1.),shade,clampf(.5+air.x/36.,.0,1.),clampf(.5+air.y/36.,.0,1.))
			grid.set_pixel(x-bounds.position.x,y-bounds.position.y,c)
	texture_map.update(grid)

func tick(mode:String,dt:=.25,reduced:=false):
	var enabled=mode in ["wind","temp","coal"]
	var travel=minf(1.,dt/(.085 if reduced else .356))
	if enabled:
		geology=(1. if mode=="coal" else .0) if coverage==.0 else move_toward(geology,1. if mode=="coal" else .0,travel*1.43)
		temp_view=mode!="wind"
		if coverage==0.:blend=.0 if temp_view else 1.
		else:blend=move_toward(blend,.0 if temp_view else 1.,1.192*travel)
	coverage=move_toward(coverage,1. if enabled else .0,travel*(1. if enabled else 1.392))
	arrows=smoothstep(.13,.831,coverage)*smoothstep(.091,.973,blend)
	visible=enabled or coverage>.001
	if not visible:return
	if not reduced:clock+=dt
	var stats=[g.air.epoch,g.revision,g.warm_count,snappedf(g.temperature,.1),g.sources.hash(),g.thermal_served]
	if temp_view and not geology:
		for b in g.s.buildings.values():stats.append([b.warm,b.active,b.get("heat_sent",0)])
	if last!=stats:
		refresh()
		last=stats
	thermal.set_shader_parameter("geology",smoothstep(.0,1.,geology))
	thermal.set_shader_parameter("wind_mix",smoothstep(.0,1.,blend))
	thermal.set_shader_parameter("coverage",coverage)
	thermal.set_shader_parameter("reduced",reduced)
	thermal.set_shader_parameter("eye",camera.global_position)
	thermal.set_shader_parameter("arrow_clock",clock if not reduced else .0)
	thermal.set_shader_parameter("gauge",clampf(camera.global_position.y*.54,31.9,49.3))
	thermal.set_shader_parameter("paper",size)
	thermal.set_shader_parameter("columns",camera.global_basis.x)
	thermal.set_shader_parameter("rows",-camera.global_basis.y)
	thermal.set_shader_parameter("ahead",-camera.global_basis.z)
	var origin=camera.project_ray_normal(Vector2.ZERO)
	thermal.set_shader_parameter("top_left",origin)
	thermal.set_shader_parameter("dx",camera.project_ray_normal(Vector2(size.x,0))-origin)
	thermal.set_shader_parameter("dy",camera.project_ray_normal(Vector2(0,size.y))-origin)
