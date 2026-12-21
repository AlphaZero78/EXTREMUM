extends Node3D
## The old town and this opening share the rail embankment, river, mountain
## terrain and daylight rig. No old road, populated block or pipe is imported.
const R=preload("res://camp/rules.gd")
const Kit=preload("res://camp/frostwork.gd")
const RailYard=preload("res://camp/rail_yard.gd")
const Waterline=preload("res://camp/waterline.gd")
const Walkers=preload("res://camp/walkers.gd")
const V=preload("res://world/valley.gd")
const CITY_KITS={"heater":"plot_plant","repair":"mill","mill":"mill","pump":"plot_water","glass":"plot_farm","ward":"plot_clinic","dorm":"plot_dorm","pit":"plot_pit","reuse":"plot_mill","lab":"plot_lab","office":"plot_embassy","plant":"plot_plant","yard":"plot_yard","geo":"plot_geo","exchanger":"plot_exchanger","foundry":"plot_foundry"}
var shuttle=false
var next_service=-1
var g
var t
var residents=Walkers.new()
var light_rig=preload("res://camp/lighting.gd").new()
var craft=preload("res://camp/field_motion.gd").new()
var grove=preload("res://camp/treeline.gd").new()
var shot_age=.0
var clearance=.0
var pan_start=Vector3.ZERO
var pan_distance=.0
var pan_clock=.0
var weather_stamp=-1
var stash={}
var remnants=[]
var covers={}
var camp_beds=[]
var bed_count=-1
var saved_lights=[]
var paths={}
var fittings={}
var forms={}
var bins={}
var materials={}
var lights=[]
var holders={}
var aiming=false
var map_stamp=-1
var active_time=-100
var day_time=-100
var elapsed=0.
var texture:ImageTexture
var before_prints:ImageTexture
var imprint_age=.0
var imprint_started=false
var chart:Image
var cache={}
var rotors={}
var wind=Vector2(-.86,.49)
var site_selected=""
var ghosts=Node3D.new()
var ghost_label=""
var plan_form=""
var last_update=-1
var last_heat_stamp=-1
var session
var face_fill:OmniLight3D
var platform_focus:CameraAttributesPractical
var normal_focus:CameraAttributes

func install(game,town):
	t=town
	g=game
	name="LastPlatform"
	t.clear_workplaces()
	t.sync_plots({})
	t.people.set_process(false)
	t.title_view=false
	t.worker_lens=false
	t.street_mode=false
	t.visible=true
	t.mark("")
	t.ghost(-1)
	t.reset_sight()
	t.cam.fov=38.
	for obj in t.get_children():
		if obj==self or not obj is Node3D:continue
		if obj==t.sun or obj==t.cam or obj==t.fog_bank or obj==t.snow_pack or obj==t.lit_sign or obj==t.train:continue
		if obj.name in ["ground","water","north","signal","river_works","rails","ClockHands"] or obj.has_meta("foliage"):continue
		stash[obj]=obj.visible
		obj.hide()
	saved_lights=t.lamps
	t.lamps=[]
	t.people.density=.66
	t.ground_mat.set_shader_parameter("resettling",true)
	t.ground_mat.set_shader_parameter("plot_grid",0.)
	t.ground_mat.set_shader_parameter("temperature_lens",0.)
	chart=Image.create(R.BOUNDS.size.x*4,R.BOUNDS.size.y*4,false,Image.FORMAT_RGBA8)
	chart.fill(Color(0.,0.,0.,1.))
	texture=ImageTexture.create_from_image(chart)
	before_prints=ImageTexture.create_from_image(chart)
	t.ground_mat.set_shader_parameter("footways",texture)
	t.ground_mat.set_shader_parameter("last_path",before_prints)
	for kind in ["hearth","work","outside","aged","lane","rail","site","unlit","decay"]:
		var m:ShaderMaterial=t._material(preload("res://world/worksite.gdshader")) if kind in ["unlit","site","decay"] else t.mat.city.duplicate()
		m.set_shader_parameter("grid",1. if kind in ["rail","hearth","work","lane","site"] else .0)
		m.set_shader_parameter("heat",1. if kind in ["hearth","work"] else .0)
		m.set_shader_parameter("focus_glow",.34 if kind=="focus" else .0)
		m.set_shader_parameter("patina",.92 if kind in ["aged","decay"] else .24)
		materials[kind]=m
	add_child(ghosts)
	craft.prepare(self)
	grove.install(self)
	var kit=Kit.new(714)
	kit.arrivals()
	decoration(kit.finish(),Vector3.ZERO,materials.rail)
	kit.baggage_lane()
	var apron=decoration(kit.finish(),Vector3.ZERO,materials.aged)
	apron.visibility_range_end=232.
	for sgn in [-1.,1.]:
		var sign1=label("行 李 托 运" if sgn<0 else "候 车 室",Vector3(22.8*sgn,2.356,-41.013),.294)
		sign1.modulate=Color("dac6a1")
		sign1.shaded=true
	decorate_field()
	ground_traces()
	if g.s.tour==0:
		t.set_train("passenger",true,true)
		t.train_status="depart"
		train_signal()
	else:t.set_train("",false)
	add_child(residents)
	residents.prepare(t,g)
	face_fill=OmniLight3D.new()
	add_child(face_fill)
	face_fill.position=Vector3(1.04,2.47,-34.85)
	face_fill.light_color=Color("f8e6d6")
	face_fill.omni_range=4.18
	face_fill.light_energy=1.027
	face_fill.visible=false
	normal_focus=t.cam.attributes
	platform_focus=CameraAttributesPractical.new()
	platform_focus.dof_blur_far_enabled=true
	platform_focus.dof_blur_far_distance=2.73
	platform_focus.dof_blur_far_transition=3.51
	platform_focus.dof_blur_amount=.033
	light_rig.install(self)
	craft.air()
	update_meshes()
	overview(true)
	if g.s.tour<R.TOUR.size():tour_at(g.s.tour,true)
	cycle(0.,0.,true)

func release():
	if t==null:return
	t.ground_mat.set_shader_parameter("resettling",false)
	t.ground_mat.set_shader_parameter("plot_grid",0.)
	t.ground_mat.set_shader_parameter("temperature_lens",0.)
	t.ground_mat.set_shader_parameter("footways",null)
	t.ground_mat.set_shader_parameter("last_path",null)
	t.ground_mat.set_shader_parameter("passage",1.)
	grove.release()
	craft.release()
	light_rig.release()
	t.train_fog.material_override.set_shader_parameter("jet",.0)
	t.train_fog.material_override.set_shader_parameter("dawn",.0)
	t.cam.attributes=normal_focus
	t.lamps=saved_lights
	for obj in stash:
		if is_instance_valid(obj):obj.visible=stash[obj]
	t.people.set_process(true)
	t.set_train("",false)
	t.goal_yaw=0.
	t.goal_pitch=.8
	t.goal_zoom=156.
	t.cam.fov=38.
	hide()
	session=null
	t=null

func train_signal():
	t.train_signal.emit("whistle")

var tags={}
func label(message:String,point:Vector3,size:float)->Label3D:
	var tag=Label3D.new()
	tag.font=t.sign_font
	tag.font_size=84
	tag.text=message
	tag.double_sided=false
	tag.pixel_size=size/84.
	tag.outline_size=6
	tag.shaded=false
	tag.modulate=Color("f1deba")
	tag.position=point
	tag.visibility_range_end=112.
	add_child(tag)
	return tag

func decoration(mesh:Mesh,point:Vector3,mat:Material,parent:Node3D=null,angle:=0.)->MeshInstance3D:
	var unit=MeshInstance3D.new()
	unit.mesh=mesh
	unit.position=point
	unit.rotation.y=angle
	unit.material_override=mat
	if parent:parent.add_child(unit)
	else:add_child(unit)
	return unit

func site_light(node:Node3D,id:String,position:Vector3,radius:float,power:float):
	var candle=OmniLight3D.new()
	candle.light_color=Color("ffaf61")
	candle.omni_range=radius
	candle.omni_attenuation=1.43
	candle.position=position
	candle.light_energy=power*.55
	candle.light_specular=.49
	candle.light_size=.48
	candle.light_volumetric_fog_energy=.68
	candle.shadow_enabled=false
	node.add_child(candle)
	lights.append([candle,id,power])

func plume(node:Node3D,id:String,at:Vector3,strength:float):
	var paste=t._material(t.Vapor)
	paste.set_shader_parameter("breadth",.29+strength*.25)
	paste.set_shader_parameter("soot",.748 if id.begins_with("mill") else (.043 if id.begins_with("station") else .289))
	paste.set_shader_parameter("chimney_seed",float(id.hash()%2797)*.0041)
	paste.set_shader_parameter("span",26.)
	paste.set_shader_parameter("intensity",strength)
	var puff=t._particles(26,paste,53.,node)
	puff.position=at
	holders[id]=[puff,strength]

func decorate_field():
	var kit=Kit.new(6012)
	for d in [-1.,1.]:
		for j in 2:
			kit.lantern_pole(Vector3((19.+7.*j)*d,0,-41.),4.45,d)
		for i in 12:
			var x=d*(30.+i*6.)
			kit.block(x,.624,-43.,.216,1.364,.167,Kit.ASHWOOD)
			for y in [.49,1.05]:kit.block(x,y,-43.,6.12,.112,.122,kit.tint(Kit.WOOD))
		for i in 9:
			var x=d*(21.+i*12.47)
			kit.drum(x,3.35,-65.,.16,6.81,Kit.WOOD)
			kit.block(x,6.23,-65.,.25,.23,2.52,Kit.RUST)
			for z in [-65.97,-64.,-65.]:
				kit.drum(x,6.48,z,.092,.32,Kit.CREAM)
				if i<8:kit.wire(Vector3(x,6.49,z),Vector3(x+d*12.47,6.49,z),.943,.021,Kit.INK)
	for i in 404:
		var p=Vector2(kit.rng.randf_range(-117,117),kit.rng.randf_range(-97.,87.))
		if absf(p.y+56)<6.:continue
		if absf(p.x)<110 and p.y> -69. and p.y<83. and absf(p.x-V.stream(p.y))>V.width(p.y)+3.:continue
		if absf(p.y)<5.4 or absf(p.y-39.)<4.4:continue
		var height=V.surface(p.x,p.y)
		var size=kit.rng.randf_range(.3,1.25)
		kit.block(p.x,height-.23,p.y,size,.63*size,size*1.6,kit.tint(Kit.STONE),Vector3(.22,kit.rng.randf_range(0,PI),.372))
	decoration(kit.finish(),Vector3.ZERO,materials.aged)
	var old=RailYard.new(1358)
	old.feeders(t.lib.terrain)
	decoration(old.finish(),Vector3.ZERO,materials.aged)
	old.sawtooth(Vector3(-46.2,.0,-81.76),-.073,7)
	old.stacks(Vector3(-64.71,.0,-85.78))
	decoration(old.finish(),Vector3.ZERO,materials.aged)
	old.sawtooth(Vector3(96.39,.0,-76.569),.139,5)
	old.stacks(Vector3(103.86,.0,-87.11))
	decoration(old.finish(),Vector3.ZERO,materials.aged)
	old.electrical_works(Vector3(-91.866,.0,-77.617))
	old.electrical_works(Vector3(26.419,.0,-82.124))
	decoration(old.finish(),Vector3.ZERO,materials.aged)
	old.freight()
	decoration(old.finish(),Vector3.ZERO,materials.aged)
	var bank=Waterline.new(8741)
	for side in [-1.,1.]:
		for j in 3:
			var z=-108.+j*72.
			bank.embankment(side,z,z+72.)
			decoration(bank.finish(),Vector3.ZERO,materials.aged)
	bank.old_wharf(18.14,-1.)
	bank.old_wharf(-31.2,1.)
	decoration(bank.finish(),Vector3.ZERO,materials.aged)
	for x in [-17.,-4.4,4.4,17.]:site_light(self,"light",Vector3(x,3.7,-39.5),9.51,2.177)
	var connection=Kit.new(3)
	connection.yard_valve(0.,0.,.823)
	decoration(connection.finish(),R.point(R.GATE),materials.work)
	for x in [-9.579,9.579]:plume(self,"station"+str(x),Vector3(x,10.28,-70.026),.53)
	for p in [Vector3(-16,0,-37),Vector3(15.8,0,-38.)]:
		var brazier=Kit.new(37)
		brazier.drum(0,.54,0,.49,1.1,Kit.INK)
		for h in [.22,.83,1.09]:brazier.ring(Vector3.ZERO,.52,h,.034,Kit.STEEL,14)
		brazier.drum(0,1.094,0,.443,.093,Kit.COAL,17)
		for i in 23:
			var theta=i*2.399
			var r=.367*sqrt(i/23.)
			brazier.block(r*cos(theta),1.173+.036*sin(i*7.11),r*sin(theta),.14,.136,.159,brazier.tint(Kit.FIRE if i%4==1 else Kit.COAL),Vector3(.27,theta,.167))
		for i in 4:
			var a=i*2.39
			brazier.tube(Vector3(.356*sin(a),1.172,.383*cos(a)),Vector3(-.278*sin(a),1.38,-.274*cos(a)),.065,Kit.TAR,8,.078)
		for j in 13:
			var a=j*TAU/13.
			var p1=Vector3(.485*sin(a),.511,.485*cos(a))
			brazier.tube(p1,p1*Vector3(1.036,1.,1.036),.04,Kit.FIRE,6)
		var fire=decoration(brazier.finish(),p,materials.hearth)
		site_light(fire,"station",Vector3(0,1.691,.0),6.6,3.13)
		lights.back()[0].set_meta("firelight",p.x*.314)
		craft.basket(fire,p.x)

func ground_traces():
	var rng=RandomNumberGenerator.new()
	rng.seed=73319
	var worn=materials.aged
	for id in range(12):
		var kit=Kit.new(155+id)
		kit.bed_place(id)
		var x=(1. if id%2 else -1.)*(5.83+(int(id/2)%3)*3.09)
		var z=-36.39+int(id/6)*1.36
		camp_beds.append(decoration(kit.finish(),Vector3(x,.0,z),materials.decay,null,PI if id%2 else 0.))
	for key in R.STOCKS:
		if R.STOCKS[key][5]=="":continue
		var kit=Kit.new(252+key.length())
		kit.piled_snow()
		covers[key]=decoration(kit.finish(),R.point(R.STOCKS[key][3]),worn)
	var keep_clear={}
	for p in R.STOCKS.values():keep_clear[p[3]]=true
	var lanes=[]
	for road in [[-34,-21,3,5.21],[-15,4,5,5.86],[-17,21,6,6.01],[30,18,4,5.94],[-37,35,3,5.37]]:
		for i in road[2]:
			var c=Vector2i(road[0]+roundi(road[3]*i),road[1]+rng.randi_range(-2,2))
			if c.y> -18:lanes.append(c)
	lanes.append_array([Vector2i(-18,-14),Vector2i(10,-2),Vector2i(-14,1),Vector2i(3,5),Vector2i(-27,-6)])
	for i in range(169):
		var plot=i<lanes.size()
		var c=lanes[i] if plot else Vector2i(rng.randi_range(-52,52),rng.randi_range(-17,39))
		if g.near_river(c) or (absi(c.x)<12 and c.y< -15) or keep_clear.has(c):continue
		var rim=g.cells(c,Vector2i(5,3) if plot else Vector2i(3,3))
		var legal=true
		for tile in rim:
			if tile in keep_clear or tile in g.owners or tile in g.doors or not g.ground(tile):
				legal=false;break
		if not legal:continue
		keep_clear[c]=true
		var kit=Kit.new(180+(i%17 if not plot else i))
		if plot:kit.home_trace(i)
		else:kit.windbreak(i)
		var p=R.point(c)
		var grave=decoration(kit.finish(),p,worn,null,rng.randf_range(-.127,.127) if plot else rng.randf()*PI)
		grave.visibility_range_end=198. if plot else 127.
		grave.visibility_range_end_margin=22.
		grave.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		remnants.append([rim,grave])

func reconcile_ground():
	grove.reconcile()
	for item in remnants:
		var taken=false
		for c in item[0]:
			if c in g.owners or c in g.doors or c in g.s.pipes or c in g.s.roads or c in g.jobs_on_line:
				taken=true;break
		if taken:craft.clear_occupied(item[1])
	for key in covers:covers[key].visible=not key in g.s.stockpiles
	var n=clampi(ceili((g.s.population-g.beds)/3.),0,12)
	if n!=bed_count:
		bed_count=n
		for i in camp_beds.size():craft.cot(i,i<n)

func built_mesh(kind:String,seed_n:int)->Mesh:
	var key=kind
	if kind=="house":key+="_"+str(seed_n%3)
	if cache.has(key):return cache[key]
	var kit=Kit.new(166+seed_n*9)
	match kind:
		"house":kit.siding(seed_n)
		"warehouse":kit.freight_shed()
		"ruin":kit.wreck()
		"station":kit.yard_marker()
		_:
			var asset=CITY_KITS[kind]
			cache[key]=t.lib.get_part(asset)
			return cache[key]
	cache[key]=kit.finish()
	return cache[key]

func match_size(model:MeshInstance3D,kind:String):
	if kind in ["ruin","house","station","warehouse"]:return
	var bounds=model.mesh.get_aabb()
	var size=g.size_for(kind,0)
	var value=minf(float(size.x*2-.42)/bounds.size.x,float(size.y*2-.41)/bounds.size.z)
	model.scale=Vector3.ONE*value
	model.position=Vector3(-bounds.get_center().x*value,.035,-bounds.get_center().z*value)
	if kind!="mill":model.position.y=.024

func pile_mesh(id:String,amount:int)->Mesh:
	var layers=clampi(amount,0,3)
	var tag=id+str(layers)
	if tag in cache:return cache[tag]
	var kit=Kit.new(2027+absi(id.hash()%672))
	var key=R.STOCKS[id][1]
	match key:
		"timber":
			if id=="beams":kit.shed(layers)
			else:kit.timber_stack(layers)
		"iron":
			if id=="iron2":kit.lorry(layers)
			else:kit.steel_scrap(layers)
		"water":kit.water_well()
		"coal":
			if id=="coal2":kit.cryopit(layers)
			else:kit.coal_bin(layers)
		"food":kit.piled_food(layers,id=="wagon")
		_:
			for i in 5:
				kit.box_crate(Vector3(1.173*(i%2)-.6,int(i/2)*.74,.0),Vector3(1.16,.72,1.26))
	cache[tag]=kit.finish()
	return cache[tag]

func install_structure(id:String,b:Dictionary):
	var base=Node3D.new()
	add_child(base)
	base.position=R.point(b.pos)
	base.rotation.y=b.rot*PI/2.
	var model=decoration(built_mesh(b.kind,absi(id.hash()%11)),Vector3.ZERO,materials.aged,base)
	match_size(model,b.kind)
	var height=model.mesh.get_aabb().end.y*model.scale.y
	var width=R.SPECS[b.kind][2].x
	var depth=R.SPECS[b.kind][2].y
	if b.kind=="warehouse":
		var sign_board=label("北 站 仓 储",Vector3(.0,3.86,3.057),.303)
		if sign_board:sign_board.reparent(base,false)
	elif b.kind not in ["house","ruin"]:
		var junction=Kit.new(83)
		junction.yard_valve(1.18,depth-.62,.761)
		decoration(junction.finish(),Vector3.ZERO,materials.lane,base)
		var asset=CITY_KITS[b.kind]
		var high=t.lib.get_close(asset)
		if high:
			var detail=decoration(high,Vector3.ZERO,materials.work,model)
			detail.visibility_range_end=85.
			detail.visibility_range_end_margin=5.
			detail.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if b.kind=="mill":
		var yard=Kit.new(381)
		yard.bench()
		decoration(yard.finish(),Vector3.ZERO,materials.lane,base)
		var wheel=Kit.new(333)
		wheel.spindle()
		rotors[id]=decoration(wheel.finish(),Vector3(-3.66,1.564,6.03),materials.lane,base)
	if b.kind=="house":
		plume(base,id,Vector3(-3.23,5.89,-.608),.51)
	elif b.kind in ["heater","mill","plant","dorm","geo","foundry","reuse","pit","exchanger"]:
		plume(base,id,Vector3(-width*.56,maxf(5.6,height*.72),-depth*.45),.93)
	site_light(base,id,Vector3(.0,2.3,depth+.49),6.74,2.23)
	bins[id]=base
	forms[id]=model
	craft.appearance(id)

func proposal_shape(plan:Dictionary)->Mesh:
	if plan.kind in ["road","pipe"]:return null
	return built_mesh("mill" if plan.kind=="repair" else plan.kind,1)

func replace_route(tag:String,net:Dictionary):
	if tag in paths:
		paths[tag].hide()
		paths[tag].queue_free()
		paths.erase(tag)
	if not net.size():return
	var kit=Kit.new(132)
	kit.field_paths(net,tag=="pipe",g.s.roads)
	paths[tag]=decoration(kit.finish(),Vector3.ZERO,materials.outside)

func update_meshes():
	var s=g.s
	for id in bins.keys():
		if id in s.buildings or (id in s.stockpiles and s.stockpiles[id].amount>0):continue
		craft.absent(id)
		bins.erase(id);forms.erase(id);holders.erase(id);rotors.erase(id)
	for id in s.stockpiles:
		var p=s.stockpiles[id]
		if p.amount<=0:continue
		var stage=ceili(p.amount*3./p.start)
		if id not in bins:
			var pile=decoration(pile_mesh(id,stage),R.point(p.pos),materials.aged)
			bins[id]=pile
			forms[id]=pile
			craft.appearance(id)
			site_light(pile,id,Vector3(.3,3.2,1.1),5.1,.88)
		elif bins[id].get_meta("stage",-1)!=stage:bins[id].mesh=pile_mesh(id,stage)
		bins[id].set_meta("stage",stage)
	for id in s.buildings:
		if id=="station" or id in bins:continue
		install_structure(id,s.buildings[id])
	if map_stamp!=g.revision:
		reconcile_ground()
		replace_route("pipe",s.pipes)
		replace_route("road",s.roads)
		map_stamp=g.revision
		update_prints()

func stamp(pt:Vector2i,rad:int,opacity:float,channel:int):
	var centre=(pt-R.BOUNDS.position)*4+Vector2i(2,2)
	for i in range(-rad,rad+1):
		var x=i+centre.x
		if x<0 or x>=chart.get_width():continue
		for j in range(-rad,rad+1):
			var y=j+centre.y
			if y<0 or y>=chart.get_height():continue
			var delta=(i*i+j*j)/float(rad*rad)
			if delta>1.:continue
			var old=chart.get_pixel(x,y)
			old[channel]=maxf(old[channel],(1.-smoothstep(.0,1.,delta))*opacity)
			chart.set_pixel(x,y,old)

func update_prints():
	chart.fill(Color(0,0,0,1))
	var s=g.s
	for c in s.tracks:
		var pt=(c-R.BOUNDS.position*4)+Vector2i(2,2)
		var dark=clampf(.145+s.tracks[c]*.045,.12,.861)
		for k in range(-2,3):
			for j in range(-2,3):
				var offset=pt+Vector2i(k,j)
				if offset.x<0 or offset.y<0 or offset.x>=chart.get_width() or offset.y>=chart.get_height():continue
				var v=chart.get_pixelv(offset)
				v.r=maxf(v.r,dark*exp(-.538*(j*j+k*k)))
				if j==0 and k==0:v.a=minf(v.a,1.-dark*.69)
				chart.set_pixelv(offset,v)
	for c in s.pipes:stamp(c,6,.75 if c in g.safe_doors else .19,2)
	for p in s.stockpiles.values():stamp(p.pos,14,.866 if p.amount else .59,1)
	for p in s.buildings.values():
		stamp(p.pos,24 if p.kind in ["mill","ruin","station"] else 13,.88,1)
		if p.warm or p.active:stamp(p.pos,34 if p.kind in ["station","heater"] else 21,1.,2)
	for x in range(-11,12):stamp(Vector2i(x,-20),10,.99,1)
	for p in s.projects.values():stamp(p.pos,9,.81,1)
	var prior=before_prints
	before_prints=texture
	texture=prior
	texture.update(chart)
	t.ground_mat.set_shader_parameter("last_path",before_prints)
	t.ground_mat.set_shader_parameter("footways",texture)
	imprint_age=.0 if imprint_started else 1.
	imprint_started=true
	last_heat_stamp=s.time

func sync_art(force:=false):
	var s=g.s
	if map_stamp!=g.revision or force or int(g.s.time/10)!=int(active_time/10):
		update_meshes()
	active_time=s.time
	if (force and s.time!=last_heat_stamp) or abs(s.time-last_heat_stamp)>=12:update_prints()

func project(pos:Vector3)->Vector2:
	if t.cam.is_position_behind(pos):return Vector2(-9999,-9999)
	return t.cam.unproject_position(pos)

func cell(spot:Vector2)->Vector2i:
	return g.as_point(t.ground_point(spot))

func stage_mark(id:String)->Vector3:
	if id in g.s.buildings:return R.point(g.s.buildings[id].pos)
	if id in g.s.projects:return R.point(g.s.projects[id].pos)
	if id in R.STOCKS:return R.point(R.STOCKS[id][3])
	return R.point(R.GATE)

func identify(at:Vector2)->String:
	var o=t.cam.project_ray_origin(at)
	var dir=t.cam.project_ray_normal(at)
	var closest=2000.
	var result=""
	for id in bins.keys()+fittings.keys()+["station"]:
		var b=g.s.buildings.get(id,g.s.projects.get(id,{}))
		var dim=Vector3(5.8,3.7,5.9)
		if id=="station":dim=Vector3(47.,8.5,13.)
		elif not b.is_empty():
			var size=g.size_for(b.kind,b.rot)
			dim=Vector3(size.x*1.88,4.87 if b.kind=="house" else 7.1,size.y*1.88)
		var home=stage_mark(id)
		var shape=AABB(home-Vector3(dim.x*.5,0,dim.z*.5),dim)
		var hit=shape.intersects_ray(o,dir)
		if hit!=null and hit.distance_to(o)<closest:
			result=id
			closest=hit.distance_to(o)
	if result!="":return result
	var c=cell(at)
	if c in g.doors and g.doors[c]!="exit":return g.doors[c]
	if c in g.owners:return g.owners[c]
	if c in g.s.pipes:return "pipe@"+str(c.x)+","+str(c.y)
	if c in g.s.roads:return "road@"+str(c.x)+","+str(c.y)
	if c in g.jobs_on_line:
		for key in g.s.projects:
			if c in g.s.projects[key].path:return key
	return ""

func preview(plan:Dictionary):
	craft.preview(plan)

func orbit_camera(d:Vector2):
	t.goal_yaw-=d.x*.006
	t.goal_pitch=clampf(t.goal_pitch+d.y*.005,.177 if t.goal_zoom<45. else .283,1.47)

func zoom(point:Vector2,scale1:float):
	var prev=t.goal_zoom
	t.goal_zoom=clampf(prev*scale1,9.25,294.)
	if t.goal_zoom<prev:
		var p=t.ground_point(point)
		# Clamp near-horizontal rays on low, wide views, or one detent
		# at the top of the frame could send the player across the valley.
		var move=(p-t.goal_target).limit_length(minf(72.,prev*.927))
		t.goal_target+=move*clampf(1.-t.goal_zoom/prev,.0,1.)
		if t.goal_zoom<42.:
			var angle=lerpf(.258,.735,smoothstep(9.25,42.,t.goal_zoom))
			t.goal_pitch=minf(t.goal_pitch,angle)
			t.goal_target.y=maxf(t.goal_target.y,(1.-smoothstep(9.,29.,t.goal_zoom))*1.341)
	elif t.goal_zoom>prev:
		t.goal_target.y*=.824
		t.goal_pitch=maxf(t.goal_pitch,.183+.526*smoothstep(11.,85.,t.goal_zoom))

func centre(world_point:Vector3,distance:=79.,instant:=false):
	pan_start=t.target
	pan_distance=pan_start.distance_to(world_point)
	pan_clock=.0
	t.goal_target=world_point
	t.goal_zoom=distance
	t.goal_pitch=.886 if distance>=60. else .687
	if instant:camera(.0,true)

func focus(id:String,dist:=67.):
	centre(stage_mark(id)+Vector3(0,1.6,0),dist)

func overview(instant:=false):
	t.goal_yaw=.053
	centre(Vector3(-3.,1.,-23.),105.,instant)

func tour_at(index:int,instant:=false):
	shot_age=.0
	var params=R.TOUR[index]
	var pos:Vector2=params[2]
	t.goal_target=Vector3(pos.x,3.2 if index<2 else 1.91,pos.y)
	t.goal_zoom=params[3]
	t.goal_yaw=params[4]
	t.goal_pitch=params[5]
	if index==0:
		t.goal_target=Vector3(10.27,7.112,-52.84)
		t.goal_zoom=49.6
		t.goal_yaw=.756
		t.goal_pitch=.063
	elif index==1:
		t.goal_target=residents.PLATFORM+Vector3(.197,1.362,0.)
		t.goal_zoom=2.39
		t.goal_pitch=.093
		t.goal_yaw=-.239
	if instant:camera(0.,true)

func camera(dt:float,instant:=false):
	t.goal_target.x=clampf(t.goal_target.x,-104.,104.)
	t.goal_target.z=clampf(t.goal_target.z,-61.,81.)
	var tour=g.s.tour<R.TOUR.size()
	shot_age+=dt
	if tour and not t.quiet:
		var ease=smoothstep(.0,1.,1.-exp(-.161*shot_age))
		match g.s.tour:
			0:
				t.goal_target=Vector3(10.27+13.41*ease,7.112-2.425*ease,-52.84-.21*ease)
				t.goal_zoom=49.6-9.68*ease
				t.goal_yaw=.756-.414*ease
				t.goal_pitch=.063+.092*ease
			1:
				t.goal_zoom=2.39-.176*ease
				t.goal_yaw=-.239+.087*ease
			2,3,4,5,6:
				var params=R.TOUR[g.s.tour]
				t.goal_yaw=params[4]+(.041 if g.s.tour%2 else -.051)*ease
				t.goal_zoom=params[3]*(1.-.065*ease)
	if face_fill.visible!=(g.s.tour==1):
		face_fill.visible=g.s.tour==1
		t.cam.attributes=platform_focus if face_fill.visible else normal_focus
	var travel_time=smoothstep(29.,154.,pan_distance)
	var f=1.0 if (instant or t.quiet) else 1.-exp(-(3.17 if tour else lerpf(8.86,5.171,travel_time) if pan_clock<.86 else 8.86)*dt)
	var wide=43.54-4.78*smoothstep(.0,10.42,shot_age) if g.s.tour==0 and not t.quiet else 38.
	t.cam.fov=lerpf(t.cam.fov,wide,f)
	t.target=t.target.lerp(t.goal_target,f)
	t.zoom=lerpf(t.zoom,t.goal_zoom,f)
	t.yaw=lerp_angle(t.yaw,t.goal_yaw,f)
	t.pitch=lerpf(t.pitch,t.goal_pitch,f)
	var look=Vector3(sin(t.yaw)*cos(t.pitch),sin(t.pitch),cos(t.yaw)*cos(t.pitch))
	pan_clock+=dt
	var lift=.0
	if not tour and not instant and not t.quiet and pan_clock<.918:
		var pull=clampf(t.target.distance_to(pan_start)/maxf(.1,pan_distance),.0,1.)
		lift=sin(pull*PI)*travel_time*minf(t.zoom*.146,16.9)
	var eye=t.target+look*(t.zoom+lift)
	eye.y=maxf(eye.y,t.lib.terrain.y_at(eye.x,eye.z)+(1.89 if tour else 2.27))
	if not tour and eye.y<24.:
		var safe=eye.y
		for b in g.s.buildings.values():
			var dims=g.size_for(b.kind,b.rot)
			var top=15.21 if b.kind in ["mill","ruin","heater"] else 10.126 if b.kind=="station" else 6.39
			safe=maxf(safe,roof(eye,R.point(b.pos),Vector2(dims),top))
		safe=maxf(safe,roof(eye,Vector3(.0,.0,-66.),Vector2(17.,6.),17.81))
		safe=maxf(safe,roof(eye,Vector3(V.stream(-56.),.0,-56.),Vector2(21.,5.7),9.149))
		for p in g.s.stockpiles.values():
			if p.amount>0:safe=maxf(safe,roof(eye,R.point(p.pos),Vector2(2.936,2.391),4.717))
		var target_lift=safe-eye.y
		clearance=target_lift if instant or t.quiet else maxf(target_lift,lerpf(clearance,target_lift,1.-exp(-8.6*dt)))
		eye.y+=clearance
	else:clearance=.0
	light_rig.lens()
	t.cam.position=eye
	t.cam.look_at(t.target,Vector3.UP)
	t.snow_pack.position=t.cam.position-t.cam.global_basis.z*minf(61.,t.zoom*.67)

func roof(eye:Vector3,base:Vector3,span:Vector2,height:float)->float:
	var gap=maxf(absf(eye.x-base.x)-span.x,absf(eye.z-base.z)-span.y)
	if gap>5.37 or eye.y>=height:return eye.y
	return lerpf(height,eye.y,smoothstep(.416,5.37,gap))

# At two days per second, full-brightness sunrise on every simulated morning
# would pulse twice per second. Blend toward an overcast exposure while the
# clock is racing, then settle on the actual sun angle whenever it slows.
var compressed_light=.0
func sky_hour()->float:
	var clock_hour=(g.s.time%1440+(session.left if session else 0.))/60.
	var cloud_hour=15.3+1.34*cos(float(g.s.time-R.OPEN)*TAU/(R.DAILY*29.))
	return lerpf(clock_hour,cloud_hour,compressed_light)

func apply_weather(_force:bool):
	var time_hour=(g.s.time%1440)/60.
	var hour=sky_hour()
	var light=smoothstep(4.6,8.81,time_hour)*(1.-smoothstep(16.64,20.6,time_hour))
	var night=(1.-light)*.957
	var morning=smoothstep(5.,6.2,time_hour)*(1.-smoothstep(6.6,9.24,time_hour))
	var sky_filter=.447+.112*cos(float(g.s.time-R.OPEN)*TAU/(R.DAILY*29.))+.105*int(g.seal())
	night=lerpf(maxf(0.,night-morning*.333),sky_filter,compressed_light)
	var front=smoothstep(14.,19.5,hour)*(1.-smoothstep(20.5,23.,hour))
	var extra=.226 if g.day()%5 in [3,4] else .0
	t.dusk=night
	t.snow=clampf(.33+(.0 if g.temperature>3 else .235*smoothstep(.0,12.,3.-g.temperature))+.12*front+extra*.25,.28,.88)
	t.tempest=minf(.81,.122+front*.37+extra+smoothstep(.1,.81,night)*.116)
	if g.c.shift>=12:
		var snow_front=D_LONG.weather(g.c.shift,g.c.seed)
		t.snow=lerpf(t.snow,snow_front.snow,.63)
		t.tempest=lerpf(t.tempest,snow_front.storm,.74)
		if g.seal():
			t.tempest=clampf(snow_front.storm,.68,.967)
			t.snow=1.
	wind=g.air.base
	var warm=g.s.buildings.station.active
	t.current_weather={"snow":t.snow,"storm":t.tempest,"night":t.dusk,"wind":.56+t.tempest,"heat":float(warm),"grid":warm,"station":true,"mill":g.s.buildings.values().any(func(p):return p.kind=="mill" and p.active)}
	t._light()
	t.extras.drifts.hide()
	t.people.conditions(t.current_weather)
	t.ground_mat.set_shader_parameter("snow",t.snow*1.214+.035)
	var power=craft.current.get("station",1. if warm else .0)
	t.mat.north.set_shader_parameter("grid",.064+.936*power)
	t.mat.north.set_shader_parameter("heat",.076+.924*power)
	t.mat.city.set_shader_parameter("grid",.12)
	t.lit_sign.modulate=Color("ffedc7")*1.3
	for m in [t.flecks,t.canopy_mat]+materials.values():
		m.set_shader_parameter("heading",wind)
		m.set_shader_parameter("wind",minf(1.2,.395+t.tempest*.88))
	for m in materials.values():
		m.set_shader_parameter("dark",night)
		m.set_shader_parameter("snow",t.snow*.924)
	t.train_fog.material_override.set_shader_parameter("heading",wind)
	t.train_fog.material_override.set_shader_parameter("intensity",.814)
	t.train_fog.material_override.set_shader_parameter("jet",1.)
	t.train_fog.material_override.set_shader_parameter("wind",.55 + t.tempest)
	light_rig.climate(hour,night,wind)
	grove.light(wind)
	t.train_fog.material_override.set_shader_parameter("dawn",light_rig.rim)
	day_time=g.s.time

const D_LONG=preload("res://data/catalog.gd")
func signal_service(what:String):
	if g.seal() or g.s.tour<R.TOUR.size() or t.train.visible:return
	if what=="freight" and next_service>elapsed:return
	next_service=elapsed+28.0
	shuttle=true
	t.set_train("cargo" if what=="freight" else "passenger",true,false)

func cycle(dt:float,rate:float,instant:=false):
	elapsed+=dt
	t.elapsed+=dt
	var minute=g.s.time%720+(session.left if session else .0)
	t.extras.hand0.rotation.z=-TAU*minute/60.
	t.extras.hand1.rotation.z=-TAU*minute/720.
	camera(dt,instant)
	var fast=rate*(20. if g.c.long_mode else 1.)
	var filtered=smoothstep(78.,198.,fast)
	compressed_light=filtered if instant else lerpf(compressed_light,filtered,1.-exp(-dt*6.8))
	if instant or absf(compressed_light-filtered)>.001 or absi(g.s.time-day_time)>=2 or map_stamp!=g.revision or weather_stamp!=t.quality+t.load_step*10:
		apply_weather(instant)
		weather_stamp=t.quality+t.load_step*10
	if t.train.visible:
		if g.s.tour==0 or g.s.tour==1:t._move_train(dt*.775)
		elif shuttle:
			if g.seal():t.set_train("",false);shuttle=false
			elif rate>0.:t._move_train(dt*clampf(sqrt(rate),1.,3.2))
		else:t.set_train("",false)
	if instant or map_stamp!=g.revision or g.s.time!=active_time or last_update!=site_selected.hash():
		sync_art(instant)
		last_update=site_selected.hash()
	if rate>0. and not instant:
		light_rig.orbit(sky_hour())
	imprint_age=1. if instant or t.quiet else minf(1.,imprint_age+dt*minf(11.,maxf(2.4,rate*.557)))
	t.ground_mat.set_shader_parameter("passage",smoothstep(.0,1.,imprint_age))
	var stove=minf(t.target.distance_to(Vector3(-16.,1.,-37.)),t.target.distance_to(Vector3(15.8,1.,-38.)))
	var carriage=clampf((t.target.x-t.train.position.x+102.)/24.,.0,1.) if t.train.visible else .0
	t.proximity={"river":clampf(1.-absf(t.target.x-V.stream(t.target.z))/69.,0.,1.),"town":.62,"stove":1.-smoothstep(.0,49.,stove),"works":clampf(1.-t.target.distance_to(stage_mark(g.live_id("mill")))/78.,0.,1.),"train":carriage}
	craft.tick(dt,instant)
	for id in rotors:
		if id in g.s.buildings and g.s.buildings[id].active and rate>0.:
			rotors[id].rotate_x(dt*6.453*minf(2.,sqrt(rate)))
	residents.fraction=clampf(session.left,0.,.999999) if session else .0
	residents.animate(dt,rate,instant)
