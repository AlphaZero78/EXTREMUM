extends SceneTree
## Bake reusable authored meshes for an offline desktop export. The editor
## continues to use the active generators. No player state is required.
const Kit=preload("res://world/library.gd")
const D=preload("res://data/catalog.gd")
const OUT=Kit.CACHE
var files=0
var total=0
var triangles=0
var broken=[]
var items={}
func _initialize():
	call_deferred("cook")

func write_part(name:String,mesh:ArrayMesh) -> void:
	if mesh==null or mesh.get_surface_count()!=1:
		broken.append(name+": invalid surfaces")
		return
	var ext=mesh.get_aabb()
	if not ext.position.is_finite() or not ext.size.is_finite():
		broken.append(name+": invalid geometry")
		return
	var path=OUT+name+".res"
	var res=ResourceSaver.save(mesh,path,ResourceSaver.FLAG_COMPRESS)
	if res!=OK:
		broken.append(name+": cannot write "+error_string(res))
		return
	var file=FileAccess.open(path,FileAccess.READ)
	if file==null:
		broken.append(name+": missing file")
		return
	var bytes=file.get_length()
	file.close()
	var tris=mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3
	var chk=ResourceLoader.load(path,"ArrayMesh",ResourceLoader.CACHE_MODE_IGNORE)
	if not chk or not chk.get_aabb().is_equal_approx(ext) or chk.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()!=tris*3:
		broken.append(name+": verify")
		return
	if name=="ground":
		for tile in chk.get_meta("sectors",[]):
			if tile==null or tile.get_surface_count()!=1 or not tile.get_aabb().size.is_finite():
				broken.append("ground: unreadable tile")
				return
			tris+=tile.surface_get_array_index_len(0)/3
		if tris!=chk.get_meta("grid_triangles",0):
			broken.append("ground: missing triangles")
			return
	files+=1
	triangles+=tris
	total+=bytes
	items[name]=[tris,bytes]
	print("mesh ",name," tri ",tris," packed ",bytes)

func cook():
	var main=Kit.new()
	var args=OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var keys=["ground","water","river_works","rails","pipes","covered","domes","shell","lifter","hoist","registry","cables","westfield","blade","anemometer","rime","edges","reserve","north","signal","boiler","pump","grid","mill","coal","store","house","hall","school","clinic","lab","farm","bypass","engine","passenger","cargo","heat","truck","building","frame","provisional","oldbelt"]
	keys.append_array(["farm_sprout","farm_ripe","farm_stubble","farm_wheel","store_low","store_mid","store_high"])
	keys.append_array(Kit.STREET_KEYS)
	keys.append_array(["interior","saloon","admission"])
	for i in 6:keys.append("residence"+str(i))
	for i in 3:
		for j in 3:keys.append("tree%d_%d"%[i,j])
	for id in D.PLANTS:keys.append("plot_"+id)
	for key in keys:
		if not args.is_empty() and key not in args:continue
		write_part(key,main.build(key))
		var detail=main.get_close(key)
		if detail:write_part("detail_"+key,detail)
	print("PACKED files ",files,"  triangles ",triangles,"  bytes ",total,"  invalid ",broken)
	if args.is_empty() and broken.is_empty():
		var index=FileAccess.open("res://.work/logs/world-meshes.json",FileAccess.WRITE)
		index.store_string(JSON.stringify(items,"\t"))
		index.close()
	quit(0 if broken.is_empty() else 1)
