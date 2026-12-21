extends SceneTree
## Prepare ONLY the cranial UV island of each CC0 MakeHuman system map.
## The original atlases remain outside the game and its exported resources.
const DEST="res://world/people/heads/"
const CACHE="res://.work/heads7/"
const SOURCES=["young_asian_female","middleage_asian_male","young_asian_male","middleage_asian_female","old_asian_male","young_caucasian_female2"]
func _initialize():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST))
	for i in SOURCES.size():
		var path=ProjectSettings.globalize_path(CACHE+SOURCES[i]+".png")
		var source=Image.load_from_file(path)
		if source==null or source.get_size()!=Vector2i(2048,2048):
			push_error("Bad source atlas "+SOURCES[i])
			quit(1)
			return
		var tile=source.get_region(Rect2i(1280,336,768,1440))
		tile.convert(Image.FORMAT_RGB8)
		# Only the builder uses this RGB lookup to trace the eyebrow arches.
		var samples=FileAccess.open(CACHE+"arch"+str(i)+".bin",FileAccess.WRITE)
		samples.store_buffer(tile.get_data())
		samples.close()
		tile.generate_mipmaps()
		var map=ImageTexture.create_from_image(tile)
		map.resource_name="Cranial pigment "+str(i)
		if ResourceSaver.save(map,DEST+"pigment_"+str(i)+".res",ResourceSaver.FLAG_COMPRESS)!=OK:
			push_error("Could not save face material")
			quit(1)
			return
	print("Cranial maps ",SOURCES.size())
	quit()
