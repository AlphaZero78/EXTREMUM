extends RefCounted
## Visual state belongs to the valley, never to the settlement ledger.
## Jobs only advance when a person actually works a minute at the site.
const R=preload("res://camp/rules.gd")
const Kit=preload("res://camp/frostwork.gd")
const Layout=preload("res://camp/outline.gdshader")
var w
var town
var g
var s
var ghost_ink=ShaderMaterial.new()
var blocked_ink=ShaderMaterial.new()
var footprints=[]
var ghost_goal=Vector3.ZERO
var ghost_turn=.0
var ghost_color=Color("a6dcff")
var ghost_power=.0
var ghost_fixed=.0
var ghost_on=false
var ghost_aim=false
var grid=.0
var yard={}
var current={}
var retiring=[]
var selected={}
var initial=true
var clock=.0
var steam_load={}
var fire_baskets=[]
var wind_streaks
var mouth
var flurries=[]
const SPOUT=preload("res://world/groundwind.gdshader")
const FIRE=preload("res://world/hearth.gdshader")
var finishing={}
var cots={}
var rollups=[]

func prepare(valley):
	w=valley
	town=w.t
	g=w.g
	s=g.s
	ghost_ink.shader=Layout
	blocked_ink.shader=Layout
	blocked_ink.set_shader_parameter("ink",Color("ff775d"))

func release():
	w=null
	g=null
	town=null
	s=null
	yard.clear()
	retiring.clear()
	fire_baskets.clear()

func preview(plan:Dictionary):
	var key=plan.get("kind","")
	if key in ["road","pipe"]:key=""
	ghost_on=key!=""
	if not ghost_on:
		w.ghost_label=""
		return
	var plots=plan.get("works",[plan]).filter(func(p):return p.kind!="pipe")
	var one_blocked=plots.any(func(p):return p.get("blocked",false))
	ghost_color=Color("8dd2fa") if plan.why.is_empty() or one_blocked else Color("ff775d")
	ghost_goal=R.point(plan.pos)
	ghost_turn=plan.rot*PI*.5
	if key!=w.plan_form:
		for holder in footprints:
			holder.hide()
			holder.queue_free()
		footprints.clear()
		w.plan_form=key
		ghost_power=.0
	# Share the mesh, not the transform. Pipes are drawn as branches by
	# the map overlay. Each building turns about its own foundation.
	for i in plots.size():
		if i>=footprints.size():
			var holder=Node3D.new()
			w.ghosts.add_child(holder)
			holder.rotation.y=ghost_turn
			var model=w.decoration(w.proposal_shape(plan),Vector3.ZERO,ghost_ink,holder)
			w.match_size(model,key)
			model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			footprints.append(holder)
		var root=footprints[i]
		root.visible=true
		root.position=R.point(plots[i].pos)-ghost_goal
		root.get_child(0).material_override=blocked_ink if plots[i].get("blocked",false) else ghost_ink
		if town.quiet or w.ghost_label=="":root.rotation.y=ghost_turn
	for i in range(plots.size(),footprints.size()):footprints[i].hide()
	if w.ghost_label=="" or ghost_goal.distance_to(w.ghosts.position)>6.14 or town.quiet:
		w.ghosts.position=ghost_goal
	w.ghost_label=key

func guide(dt:float,jump:bool):
	var fixed=w.session!=null and w.session.ready
	var visible=ghost_on and ghost_aim
	var speed=1. if jump else 1.-exp(-dt*24.)
	grid=lerpf(grid,1. if w.aiming else .0,speed)
	town.ground_mat.set_shader_parameter("plot_grid",grid if grid>.006 else .0)
	ghost_power=move_toward(ghost_power,1. if visible else .0,dt*7.8 if not jump else 1.)
	w.ghosts.visible=ghost_power>.001
	if not w.ghosts.visible:return
	var f=1. if jump else 1.-exp(-dt*(48. if fixed else 35.))
	w.ghosts.position=w.ghosts.position.lerp(ghost_goal,f)
	for holder in footprints:
		if holder.visible:holder.rotation.y=lerp_angle(holder.rotation.y,ghost_turn,1. if jump else 1.-exp(-dt*16.5))
	var ink=ghost_ink.get_shader_parameter("ink")
	ghost_fixed=lerpf(ghost_fixed,1. if fixed else .0,speed)
	for shader in [ghost_ink,blocked_ink]:
		shader.set_shader_parameter("fixed",ghost_fixed)
		shader.set_shader_parameter("reveal",smoothstep(.0,1.,ghost_power))
		shader.set_shader_parameter("clock",clock)
		shader.set_shader_parameter("still",1. if town.quiet else .0)
	ghost_ink.set_shader_parameter("ink",ghost_color if ink==null else ink.lerp(ghost_color,speed))

func road_parts(j:Dictionary,base:Node3D):
	var kit=Kit.new(132)
	var net={}
	var schedule={}
	for i in j.path.size():
		var c=j.path[i]
		net[c]=true
		schedule[c]=clampf((i+.5)/float(maxi(j.path.size(),1)),.036,.963)
	var is_pipe=j.kind=="pipe"
	kit.field_paths(net,is_pipe,s.roads,schedule,s.pipes if is_pipe else s.roads)
	if kit.v.is_empty():return null
	return w.decoration(kit.finish(),Vector3.ZERO,w.materials.site,base)

func worksite(id:String,j:Dictionary):
	var site=Node3D.new()
	site.name="Construction_"+id
	w.add_child(site)
	var is_line=j.kind in ["road","pipe"]
	var frame=null
	var height=.0
	var model
	if is_line:
		model=road_parts(j,site)
	else:
		site.position=R.point(j.pos)
		site.rotation.y=j.rot*PI*.5
		var actual="mill" if j.kind=="repair" else j.kind
		var kit=Kit.new(75+j.labor)
		var dims=g.size_for(actual,0)
		kit.staging(dims,j.kind=="repair")
		frame=w.decoration(kit.finish(),Vector3.ZERO,w.materials.site,site)
		model=w.decoration(w.built_mesh(actual,absi(id.hash()%11)),Vector3.ZERO,w.materials.unlit,site)
		w.match_size(model,actual)
		height=model.mesh.get_aabb().end.y*model.scale.y+model.position.y
		w.fittings[id]=site
		if j.kind=="repair" and w.bins.has("ruin"):
			for light in w.lights:
				if light[1]=="ruin":light[0].visible=false
	var record={"base":site,"model":model,"frame":frame,"height":height,"kind":j.kind,"since":clock,"progress":float(j.done)/maxi(1,j.labor),"duration":.0,"still":false}
	yard[id]=record
	if not initial and j.done==0 and not is_line:burst(R.point(j.pos)+Vector3.UP*.54)
	return record

func stage_runtime(dt:float,jump:bool):
	for id in yard.keys():
		if id in s.projects:continue
		var rec=yard[id]
		if rec.kind=="repair" and "ruin" in w.forms:
			w.forms.ruin.set_instance_shader_parameter("restoring",Vector2.ZERO)
		var success=id in s.buildings or rec.kind in ["pipe","road"]
		# A finished job keeps the last visible roof while the scaffold comes down.
		# Its successor has the same rotation, footprint and variants.
		if rec.model and success:rec.model.hide()
		if rec.frame:burst(rec.base.position+Vector3.UP*.51)
		retire(rec.base,.374 if success else .287)
		yard.erase(id)
		w.fittings.erase(id)
	for id in s.projects:
		var j=s.projects[id]
		var rec=yard[id] if id in yard else worksite(id,j)
		var fraction=clampf(float(j.done)/maxi(1,j.labor),.0,1.)
		var first=rec.since==clock
		if rec.still and absf(fraction-rec.progress)<.0001 and not jump:continue
		var motion=1. if jump or first or not j.enabled or w.session==null or w.session.speed==0. else 1.-exp(-dt*24.)
		rec.progress=lerpf(rec.progress,fraction,motion)
		var u=rec.progress
		if rec.kind in ["pipe","road"]:
			if rec.model:rec.model.set_instance_shader_parameter("assembly_depth",u)
		else:
			var entry=1. if jump or initial else smoothstep(.0,.279,clock-rec.since)
			var frame_height=rec.frame.mesh.get_aabb().end.y
			rec.frame.set_instance_shader_parameter("assembly_y",entry*frame_height*(.29+.763*smoothstep(.0,.63,u))-.073)
			# Fit a roof and stack only after the lower floors have gone up.
			var phase=clampf((u-.047)/.929,.0,1.)
			var level=rec.height*pow(phase,1.41)+.031
			rec.model.visible=phase>.001
			if j.kind=="repair":
				var edge=rec.base.position.x-10.781+phase*25.572
				rec.model.set_instance_shader_parameter("restoring",Vector2(edge,1.))
				if "ruin" in w.forms:w.forms.ruin.set_instance_shader_parameter("restoring",Vector2(edge,-1.))
			else:
				rec.model.set_instance_shader_parameter("assembly_y",level)
				rec.model.set_instance_shader_parameter("raising",.486 if j.enabled and g.arrived(id)>0 else .0)
		rec.still=absf(fraction-u)<.0001 and clock-rec.since>.32

func set_visual(node:Node3D,key:String,value:Variant):
	if node is MeshInstance3D and node.material_override is ShaderMaterial:
		node.set_instance_shader_parameter(key,value)
	for item in node.get_children():
		if item is MeshInstance3D:set_visual(item,key,value)

func salvage_surface(node:Node3D):
	if node is MeshInstance3D:node.material_override=w.materials.decay
	for part in node.get_children():
		if part is MeshInstance3D:salvage_surface(part)

func retire(node:Node3D,duration:=.246):
	if initial or town.quiet:
		node.hide()
		node.queue_free()
		return
	var h=.0
	if node is MeshInstance3D:h=node.mesh.get_aabb().end.y*node.scale.y+node.position.y
	for child in node.get_children():
		if child is MeshInstance3D:h=maxf(h,child.mesh.get_aabb().end.y*child.scale.y+child.position.y)
		if child is OmniLight3D or child is MultiMeshInstance3D:child.hide()
	if h<.097:
		node.hide();node.queue_free()
		return
	salvage_surface(node)
	retiring.append([node,clock,duration,h+.287])
	set_visual(node,"powered",.0)
	set_visual(node,"selected",.0)

func clear_occupied(node:Node3D):
	# Static traces are decorative and have no input geometry.
	if not node.visible or node.has_meta("lifting"):return
	if town.quiet or initial:
		node.hide()
		return
	node.set_meta("lifting",true)
	salvage_surface(node)
	retiring.append([node,clock,.237,maxf(.491,node.mesh.get_aabb().end.y+.113),true])

func take_down(jump:bool):
	for j in range(retiring.size()-1,-1,-1):
		var data=retiring[j]
		var obj=data[0]
		if is_instance_valid(obj):
			var f=1. if jump else smoothstep(.0,1.,(clock-data[1])/data[2])
			if f<1.:
				set_visual(obj,"assembly_y",data[3]*(1.-f)-f*.192)
				set_visual(obj,"dismantling",f)
				continue
			obj.hide()
			if data.size()==4:obj.queue_free()
		retiring.remove_at(j)

func absent(id:String):
	if not w.bins.has(id):return
	var node=w.bins[id]
	burst(node.position+Vector3.UP*.34)
	for i in range(w.lights.size()-1,-1,-1):
		var l=w.lights[i]
		if l[1]==id:w.lights.remove_at(i)
	if id=="ruin" and "ruin" not in s.buildings and g.live_id("mill")!="":
		var p=g.s.buildings.get(g.live_id("mill"),{})
		if p.size() and R.point(p.pos).distance_to(node.position)<2.:
			# The restored building already replaced these faces from left to right.
			node.hide()
			node.queue_free()
		else:retire(node,.552)
	else:retire(node,.476)
	current.erase(id)
	selected.erase(id)
	steam_load.erase(id)

func appearance(id:String):
	if id in s.stockpiles:
		w.forms[id].material_override=w.materials.aged
	elif id in s.buildings:
		var kind=s.buildings[id].kind
		var mat=w.materials.decay if kind=="ruin" else w.materials.work
		var mesh=w.forms[id]
		mesh.material_override=mat
		for child in mesh.get_children():
			if child is MeshInstance3D:child.material_override=mat
		# A new mesh defaults to powered. Seed its actual value *before*
		# the first tick, even if the target stays zero for the whole day.
		current[id]=1. if initial and fire_at(id) else .0
		set_visual(mesh,"powered",current[id])
		if not initial and kind!="ruin":
			finishing[id]=clock

func fire_at(id:String)->bool:
	var rec=s.buildings.get("station" if id.begins_with("station") else id,{})
	if rec.get("kind","")=="warehouse":return true
	if not rec.is_empty():return rec.warm if rec.kind in ["house","dorm"] else rec.active or rec.warm
	if id in s.stockpiles:return g.people_for(id)>0
	return id=="light"

func atmosphere(dt:float,jump:bool):
	var lit=smoothstep(.013,.75,town.dusk)
	var fast=1. if jump else 1.-exp(-dt*15.)
	var focus1=w.site_selected
	if focus1=="" and w.session and not w.session.locked():focus1=w.session.pointed
	for id in w.forms.keys()+["station"]:
		var active=1. if fire_at(id) else .0
		var prior=current.get(id,active)
		var lamp=active if jump else lerpf(prior,active,1.-exp(-dt*(5.7 if active>prior else 4.12)))
		if absf(lamp-active)<.003:lamp=active
		var changed=not current.has(id) or lamp!=prior or jump
		current[id]=lamp
		if id=="station":
			if changed:
				town.mat.north.set_shader_parameter("grid",.064+.936*lamp)
				town.mat.north.set_shader_parameter("heat",.076+.924*lamp)
			continue
		if not w.forms.has(id):continue
		var target=.226 if id==focus1 and w.site_selected!="" else .107 if focus1==id else .0
		var old=selected.get(id,.0)
		var value=lerpf(old,target,fast)
		if absf(target-value)<.001:value=target
		if value!=old or jump:
			selected[id]=value
			set_visual(w.forms[id],"selected",value)
		if changed and id in s.buildings:set_visual(w.forms[id],"powered",lamp)
	for id in finishing.keys():
		if not w.forms.has(id):
			finishing.erase(id)
			continue
		var f=1. if jump else smoothstep(.0,.51,clock-finishing[id])
		set_visual(w.forms[id],"dismantling",(1.-f)*.812)
		if f>=1.:finishing.erase(id)
	for light in w.lights:
		if not is_instance_valid(light[0]):continue
		var id=light[1]
		var level=current.get(id,1. if id=="light" else .0)
		if light[0].has_meta("firelight"):
			var phase=clock+light[0].get_meta("firelight")
			var flicker=(.11*sin(11.41*phase)+.071*sin(16.313*phase)+.056*cos(6.419*phase)) if not jump else .0
			light[0].light_energy=level*light[2]*(.42+lit*.75)*(1.+flicker)
		else:light[0].light_energy=level*light[2]*(.057+lit*1.19)
		light[0].visible=light[0].light_energy>.116
	for id in w.holders:
		var info=w.holders[id]
		var mesh=info[0]
		if not is_instance_valid(mesh):continue
		var key="station" if id.begins_with("station") else id
		var load_target=current.get(key,.0)
		var prev=steam_load.get(id,load_target if initial else .0)
		var movement=1. if jump else 1.-exp(-dt*(1.13 if load_target>prev else .83))
		steam_load[id]=lerpf(prev,load_target,movement)
		mesh.visible=steam_load[id]>.007
		if mesh.visible:
			var ink=mesh.material_override
			ink.set_shader_parameter("intensity",info[1]*steam_load[id])
			ink.set_shader_parameter("age",.136+.876*steam_load[id])
			ink.set_shader_parameter("night",town.dusk)
			ink.set_shader_parameter("dawn",w.light_rig.rim)
			ink.set_shader_parameter("heading",w.wind)
			ink.set_shader_parameter("wind",.55+town.tempest*.813)

func tick(dt:float,instant:bool):
	clock+=dt
	var jump=instant or town.quiet or initial
	guide(dt,jump)
	stage_runtime(dt,jump)
	take_down(jump)
	atmosphere(dt,jump)
	bundle(dt,jump)
	air_tick(dt)
	initial=false
func basket(node:MeshInstance3D,phase:float):
	var ink=town._material(FIRE)
	ink.set_shader_parameter("offset",phase)
	var fire=town._particles(55,ink,5.,node)
	fire.position=Vector3(.0,1.213,.0)
	fire_baskets.append([node,fire])

func air():
	var jet=town._material(SPOUT)
	wind_streaks=town._particles(123,jet,161.,w)
	var breath=town._material(SPOUT)
	breath.set_shader_parameter("kind",1)
	mouth=town._particles(11,breath,1.12,w)
	mouth.position=w.residents.PLATFORM+Vector3(-.028,1.485,.083)

func burst(at:Vector3):
	if initial or town.quiet or town.quality==0 or flurries.size()>9:return
	if town.cam.position.distance_to(at)>161.:return
	var mist=town._material(SPOUT)
	mist.set_shader_parameter("kind",2)
	mist.set_shader_parameter("phase",at.x+.35*at.z)
	var puff=town._particles(17,mist,5.,w)
	puff.position=at
	flurries.append([puff,clock])

func advect(item:MultiMeshInstance3D,amount:float):
	var ink=item.material_override
	ink.set_shader_parameter("storm",town.tempest)
	ink.set_shader_parameter("dawn",w.light_rig.rim)
	ink.set_shader_parameter("dusk",town.dusk)
	ink.set_shader_parameter("clock",clock)
	ink.set_shader_parameter("axis",w.wind)
	ink.set_shader_parameter("density",amount)

func air_tick(_dt:float):
	var reduced=town.quiet
	var low=town.load_step>=2 or town.quality==0
	var burn=current.get("station",.0)
	for pair in fire_baskets:
		pair[0].set_instance_shader_parameter("powered",burn)
		var fire=pair[1]
		fire.visible=burn>.072
		if fire.visible:
			fire.multimesh.visible_instance_count=16 if low or reduced else (35 if town.quality==1 else 55)
			var mat=fire.material_override
			mat.set_shader_parameter("clock",clock*(.34 if reduced else 1.))
			mat.set_shader_parameter("burn",burn)
			mat.set_shader_parameter("wind",w.wind*(.19+.59*town.tempest))
	wind_streaks.visible=not reduced and not low and town.snow>.217
	if wind_streaks.visible:
		wind_streaks.multimesh.visible_instance_count=123 if town.quality==2 else 68
		advect(wind_streaks,.618+.461*town.tempest)
	mouth.visible=not reduced and s.tour==1 and g.temperature<4.
	if mouth.visible:advect(mouth,.36)
	for i in range(flurries.size()-1,-1,-1):
		var p=flurries[i]
		var u=(clock-p[1])/.871
		if u>=1. or reduced:
			p[0].hide();p[0].queue_free()
			flurries.remove_at(i)
			continue
		advect(p[0],.971*sin(PI*u))
func cot(index:int,wanted:bool):
	var obj=w.camp_beds[index]
	if initial or town.quiet:
		obj.visible=wanted
		obj.set_instance_shader_parameter("assembly_y",999.)
		return
	if obj.visible==wanted and not cots.has(index):return
	var target=1. if wanted else .0
	var start=cots[index].level if cots.has(index) else (1. if obj.visible else .0)
	cots[index]={"level":start,"to":target,"at":clock+(index%4)*.056}

func links_at(kind:String,cell:Vector2i)->Dictionary:
	var network=s.pipes if kind=="pipe" else s.roads
	var area={}
	if not cell in network:return area
	var owner=network[cell]
	for point in network:
		if network[point]==owner:area[point]=true
	return area

func lift(kind:String,area:Dictionary):
	if area.is_empty() or town.quiet:return
	var kit=Kit.new(132)
	var schedule={}
	for cell in area:schedule[cell]=clampf((schedule.size()+.5)/float(area.size()),.036,.963)
	kit.field_paths(area,kind=="pipe",s.roads,schedule)
	if not kit.v.size():return
	var model=w.decoration(kit.finish(),Vector3.ZERO,w.materials.decay)
	model.set_instance_shader_parameter("dismantling",.761)
	rollups.append([model,clock])
	burst(R.point(area.keys().front())+Vector3.UP*.291)

func bundle(dt:float,jump:bool):
	for i in cots.keys():
		var tag=cots[i]
		if not jump and clock<tag.at:continue
		var obj=w.camp_beds[i]
		tag.level=tag.to if jump else move_toward(tag.level,tag.to,dt*2.163)
		obj.visible=tag.level>.001
		obj.set_instance_shader_parameter("assembly_y",tag.level*.99-.039)
		if tag.level==tag.to:cots.erase(i)
	for j in range(rollups.size()-1,-1,-1):
		var record=rollups[j]
		var k=1. if jump else smoothstep(.0,.436,clock-record[1])
		record[0].set_instance_shader_parameter("assembly_depth",1.-k)
		if k>=1.:
			record[0].hide()
			record[0].queue_free()
			rollups.remove_at(j)
