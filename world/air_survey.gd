extends RefCounted
## A near-ground survey, in local metres. The same bilinear samples drive
## the colour field, the animated arrows and the readings under the pointer.
const Air=preload("res://sim/air.gd")
const V=preload("res://world/valley.gd")
const P=preload("res://data/places.gd")
const D=preload("res://data/catalog.gd")
const Link=preload("res://data/connections.gd")
const SIZE=161
const STEP=2.5
const MID=80
const SPAN=STEP*SIZE
const COARSE=4

var elevations:=PackedFloat32Array()
var solid:=PackedFloat32Array()
var valley:=PackedFloat32Array()
var river:=PackedFloat32Array()
var heating:Image
var direction_fields:Dictionary={}
var current:Image
var heat_map:ImageTexture
var wind_map:ImageTexture
var site_key:String=""
var bearing:int=-1
var pressure:=0.
var ambient:=0.
var sun:=0.
var heat:=Vector3()
var works:=0.
var night:=0.
var district_scale:=Vector3.ONE
var scale:=Vector2(0.,1.)
var mode:=""
var fixed_range:=false

func ground(terrain)->void:
	# Read the same valley mesh as the camera. Ten metre slopes avoid
	# treating a kerb or a single triangle as a mountain pass.
	var side:=1+int((SIZE-1)/COARSE)
	var coarse:=Image.create(side,side,false,Image.FORMAT_RF)
	for j in side:
		for i in side:
			var height:float=terrain.ground_height(float(i*COARSE-MID)*STEP,float(j*COARSE-MID)*STEP)
			coarse.set_pixel(i,j,Color(height,0.,0.))
	elevations.resize(SIZE*SIZE)
	valley.resize(SIZE*SIZE)
	river.resize(SIZE*SIZE)
	for j in SIZE:
		var z:=float(j-MID)*STEP
		var course:=V.stream(z)
		var width:=V.width(z)
		for i in SIZE:
			var x:=float(i-MID)*STEP
			var index:=j*SIZE+i
			var p:=Vector2(i,j)/float(COARSE)
			elevations[index]=bilinear(coarse,p).r
			var bank:=absf(x-course)
			river[index]=1.-smoothstep(width-2.,width+21.,bank)
			valley[index]=1.-smoothstep(18.,123.,bank)

func structure(x:float,z:float,dx:float,dz:float,h:float,zone:int,heatness:float)->void:
	var u:=roundi(x/STEP)+MID
	var v:=roundi(z/STEP)+MID
	var pad_x:=ceili((dx+16.)/STEP)
	var pad_z:=ceili((dz+16.)/STEP)
	for j in range(maxi(0,v-pad_z),mini(SIZE,v+pad_z+1)):
		for i in range(maxi(0,u-pad_x),mini(SIZE,u+pad_x+1)):
			var p:=Vector2(absf((i-MID)*STEP-x)-dx,absf((j-MID)*STEP-z)-dz)
			var dist:=maxf(0.,maxf(p.x,p.y))
			if p.x>0. and p.y>0.:dist=p.length()
			var index:=SIZE*j+i
			solid[index]=maxf(solid[index],h*(1.-smoothstep(-1.,8.5,dist)))
			if heatness>0.:
				var col:=heating.get_pixel(i,j)
				var weight:=1.-smoothstep(0.,14.,dist)
				col[zone]=maxf(col[zone],heatness*weight)
				heating.set_pixel(i,j,col)

func obstacles(s:Dictionary,lesson:bool)->void:
	solid.resize(SIZE*SIZE)
	solid.fill(0.)
	heating=Image.create(SIZE,SIZE,false,Image.FORMAT_RGBAH)
	heating.fill(Color(0,0,0,0))
	for zone in 3:
		for pair in P.BLOCKS[D.ZONES[zone]]:
			structure(pair[0],pair[1],6.25,4.38,10.,zone,1. if not lesson or zone==0 else 0.)
	for key in ["north","signal","coal","mill","pump","grid","boiler","lab","house","hall","clinic","school","farm","store"]:
		var b=P.PLACES[key]
		var hot:=1. if key=="boiler" else (.9 if key in ["clinic","school","house"] and not lesson else 0.)
		structure(b[1],b[2],b[3]*.46,b[4]*.46,b[5],3 if key=="boiler" else 1,hot)
	if not lesson:
		for key in s.budget:
			var index:=int(key)
			var pos:=V.site(index)
			var kind:String=s.budget[key]
			var link:=Link.estimate(index,kind,s.demand_links.get(key,-1))
			structure(pos.x,pos.z,6.,5.,12. if kind=="plant" else 8.,link.zone,.94 if link.load>0 else 0.)
	if heat_map==null:heat_map=ImageTexture.create_from_image(heating)
	else:heat_map.update(heating)
	# No cached shelter shadow survives the building or rerouting of a site.
	direction_fields.clear()
	bearing=-1

func field(angle:int)->Image:
	if direction_fields.has(angle):return direction_fields[angle]
	var wind:=Image.create(SIZE,SIZE,false,Image.FORMAT_RGBAH)
	var forward:=Air.downwind(angle)
	var flank:=Vector2(-forward.y,forward.x)
	var steps:Vector2i=Air.STEPS[angle]
	var up:int=steps.x+SIZE*steps.y
	var cross_step:int=steps.x*SIZE-steps.y
	var k:=1./Vector2(steps).length()
	for j in SIZE:
		for i in SIZE:
			var id:=SIZE*j+i
			var centre:=SIZE*clampi(j,11,SIZE-12)+clampi(i,11,SIZE-12)
			var behind:=centre-up*3
			var hill:=elevations[centre]
			var shadow:=clampf((elevations[centre-up*10]-hill)*k/13.,0.,1.)
			var ridge:=clampf((hill-elevations[centre-up*8])*k/19.,0.,.6)
			var slope:=clampf((elevations[centre-cross_step*4]-elevations[centre+cross_step*4])*k/20.,-.64,.64)
			# A nearby obstacle splits the flow. A taller upstream obstacle
			# slows the wake further down the street, even past its footprint.
			var block:float=solid[centre]
			var wake:=clampf(maxf(maxf(solid[behind],.66*solid[centre-up*6]),.47*solid[centre-up*9])*.088,0.,1.)
			var ahead:=centre+up*2
			var divert:float=(solid[ahead-cross_step*2]-solid[ahead+cross_step*2])*.037+(solid[centre-cross_step*2]-solid[centre+cross_step*2])*.028
			var side:=clampf(divert,-.75,.75)
			var canyon:float=valley[id]*.21+river[id]*.38
			var bend:float=clampf(slope+side+canyon*flank.y*(1. if forward.y>=0. else -1.),-1.2,1.2)
			var channel:float=.99+canyon*.51+ridge*.59-shadow*.4+absf(side)*.44
			var velocity:=clampf(channel*(1.-wake*.47)*(1.-minf(.37,block*.029)),.19,1.72)
			var speed:Vector2=(forward+bend*flank).normalized()*velocity
			# Mean anomaly and nocturnal cold drainage are held separately.
			var cold:float=-minf(3.,maxf(0.,elevations[id])*.064)-river[id]*2.12+(1.-velocity)*2.17+shadow*.24
			wind.set_pixel(i,j,Color(speed.x,speed.y,cold,valley[id]*.97+river[id]*.54))
	direction_fields[angle]=wind
	return wind

func update(view,terrain)->bool:
	var s:Dictionary=view.s
	var q:Dictionary=view.host.lens.sample(view)
	var lesson:bool=view.lesson
	var key:="winter" if lesson else "town/"+str(hash(s.budget))+"/"+str(hash(s.demand_links))
	if elevations.is_empty():ground(terrain)
	if key!=site_key:
		site_key=key
		obstacles(s,lesson)
	var changed:bool=bearing!=q.weather.wind
	if changed:
		bearing=q.weather.wind
		current=field(bearing)
		if wind_map==null:wind_map=ImageTexture.create_from_image(current)
		else:wind_map.update(current)
	mode=view.layer
	ambient=q.weather.temp
	pressure=Air.speed(q.weather.storm)
	heat=Air.delivered(q.hot,lesson)
	works=minf(1.,float(q.hot.burn)*.35)
	night=1. if q.calendar.night else .0
	sun=(1.-night)*(1.-float(q.weather.storm))*.84
	district_scale=Vector3.ONE
	if not lesson:
		for z in 3:district_scale[z]=Air.exposure(bearing,z,view.game.bonus("wall"+str(z)))
	scale=Air.scale_for(mode,ambient,pressure)
	if fixed_range and mode=="temp":scale=Vector2(-54.,18.)
	elif fixed_range and mode=="wind":scale=Vector2(0.,40.)
	elif not view.host.lens.preview.is_empty() and mode!="heat":
		# Anchor all cards to one scale. Recentring at each timestamp
		# would leave the temperature colours unchanged in a cold snap.
		var lowest:float=view.estimate.weather.temp
		var highest:=lowest
		var peak:=Air.speed(view.estimate.weather.storm)
		for row in view.host.forecasts:
			for card in row.shifts:
				if card.at<s.turn:continue
				lowest=minf(lowest,card.weather.temp)
				highest=maxf(highest,card.weather.temp)
				peak=maxf(peak,Air.speed(card.weather.storm))
		if mode=="temp":
			var low=floorf((lowest-4.)*.5)*2.
			var span=maxf(12.,4.*ceilf((highest+5.-low)/4.))
			scale=Vector2(low,low+span)
		else:scale=Air.scale_for(mode,ambient,peak)
	return changed

static func bilinear(img:Image,p:Vector2)->Color:
	var x:=clampf(p.x,0.,img.get_width()-1.)
	var y:=clampf(p.y,0.,img.get_height()-1.)
	var i:=floori(x)
	var j:=floori(y)
	var i1:=mini(img.get_width()-1,i+1)
	var j1:=mini(img.get_height()-1,j+1)
	return img.get_pixel(i,j).lerp(img.get_pixel(i1,j),x-i).lerp(img.get_pixel(i,j1).lerp(img.get_pixel(i1,j1),x-i),y-j)

func reading(point:Vector2)->Dictionary:
	var uv:=point/STEP+Vector2(MID,MID)
	var wind:=bilinear(current,uv)
	var houses:=bilinear(heating,uv)
	var zones:=Vector3(houses.r,houses.g,houses.b)
	var raw:=Vector2(wind.r,wind.g)*(1.+zones.dot(district_scale-Vector3.ONE))
	var warmth:=zones.dot(heat)+houses.a*works*1.8
	var air:float=ambient+wind.b-night*wind.a+sun*(1.-wind.a*.98)+warmth*2.19
	return {"air":air,"flow":raw*pressure,"speed":raw.length()*pressure,"houses":zones,"indoor":heat,"plant":houses.a}
