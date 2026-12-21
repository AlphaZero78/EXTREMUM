extends Node3D
## A self-contained set for the descent and first view of a crust city.
## Attach to a dedicated World3D before calling prepare(). The edit point is
## 8.000 s. Seeking re-evaluates both cameras and every material at that time.

const Pit=preload("res://world/depths/shaft.gd")
const Refuge=preload("res://world/depths/city.gd")
const CUT=8.
const DURATION=19.5
var cam=Camera3D.new()
var air=WorldEnvironment.new()
var pit=Pit.new()
var refuge=Refuge.new()
var prepared=false
var state=-1

func _grit()->Texture2D:
	var source=FastNoiseLite.new()
	source.seed=1754
	source.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	source.frequency=.032
	source.fractal_octaves=6
	const SIDE=384
	var a=source.get_seamless_image(SIDE,SIDE,false,false,.237)
	source.seed=119
	source.noise_type=FastNoiseLite.TYPE_PERLIN
	source.frequency=.109
	source.fractal_octaves=4
	var b=source.get_seamless_image(SIDE,SIDE,false,false,.237)
	source.seed=8723
	source.frequency=.318
	source.fractal_octaves=3
	var c=source.get_seamless_image(SIDE,SIDE,false,false,.237)
	var tile=Image.create(SIDE,SIDE,false,Image.FORMAT_RGBA8)
	for j in SIDE:
		for i in SIDE:
			tile.set_pixel(i,j,Color(a.get_pixel(i,j).r,b.get_pixel(i,j).r,c.get_pixel(i,j).r))
	tile.generate_mipmaps()
	return ImageTexture.create_from_image(tile)

func prepare()->void:
	if prepared:return
	var grit=_grit()
	name="The descent"
	add_child(cam)
	cam.name="Survey camera"
	cam.near=.123
	cam.far=1940.
	cam.current=true
	add_child(air)
	add_child(pit)
	pit.name="Inspection shaft"
	pit.construct(grit)
	add_child(refuge)
	refuge.name="Crust city"
	refuge.construct(grit)
	prepared=true
	frame(.0)

func frame(seconds:float)->void:
	if not prepared:return
	var t=clampf(seconds,.0,DURATION)
	var shot=0 if t<CUT else 1
	if state!=shot:
		state=shot
		pit.visible=state==0
		refuge.visible=state==1
		air.environment=pit.environment if state==0 else refuge.environment
		cam.near=.123 if state==0 else .264
	if state==0:pit.sample(t,cam)
	else:refuge.sample(t-CUT,cam)
