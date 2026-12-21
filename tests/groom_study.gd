extends SceneTree
## Isolated turntable for tools/people/groom_study.py. No cast or save writes.
const GROOM = preload("res://world/people/groom.gdshader")
const VIEWS = [Vector2(-6, 2), Vector2(59, 4), Vector2(-91, 12), Vector2(-157, 19)]
const ROWS = 3
const TILE = 448
const SPACING = .355
var view: SubViewport
var hair := ShaderMaterial.new()
var skin := StandardMaterial3D.new()

func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	call_deferred("study")

func read_surface(file: FileAccess, count: int, triangles: int, groom: bool) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = file.get_buffer(count * 12).to_vector3_array()
	arrays[Mesh.ARRAY_NORMAL] = file.get_buffer(count * 12).to_vector3_array()
	if groom:
		arrays[Mesh.ARRAY_COLOR] = file.get_buffer(count * 16).to_color_array()
		arrays[Mesh.ARRAY_TEX_UV] = file.get_buffer(count * 8).to_vector2_array()
		arrays[Mesh.ARRAY_TEX_UV2] = file.get_buffer(count * 8).to_vector2_array()
	arrays[Mesh.ARRAY_INDEX] = file.get_buffer(triangles * 12).to_int32_array()
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, hair if groom else skin)
	return mesh

func lights(pos: Vector3, colour: Color, energy: float, shadows: bool = false) -> void:
	var light := DirectionalLight3D.new()
	view.add_child(light)
	light.position = pos
	light.look_at(Vector3.ZERO)
	light.light_color = colour
	light.light_energy = energy
	light.shadow_enabled = shadows
	light.directional_shadow_max_distance = 3.
	light.shadow_bias = .022
	light.shadow_normal_bias = .95

func study() -> void:
	var file = FileAccess.open("res://.work/groom-study.bin", FileAccess.READ)
	if file == null:
		push_error("Run tools/people/groom_study.py first.")
		quit(1)
		return
	view = SubViewport.new()
	view.size = Vector2i(TILE * VIEWS.size(), TILE * ROWS)
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.msaa_3d = Viewport.MSAA_4X
	root.add_child(view)
	var cam := Camera3D.new()
	view.add_child(cam)
	cam.set_orthogonal(SPACING * ROWS, .01, 6.)
	cam.position = Vector3(0.,0.,-2.)
	cam.look_at(Vector3.ZERO)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#46515c")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#d1deec")
	env.ambient_light_energy = .35
	cam.environment = env
	lights(Vector3(.53, .62, -.67), Color("#ffdfbd"), 1.43, true)
	lights(Vector3(-.57, .21, -.58), Color("#aaccff"), .56)
	lights(Vector3(-.34, .77, .81), Color("#f5e4ca"), 1.73)
	skin.albedo_color = Color("#ad7e68")
	skin.roughness = .79
	skin.cull_mode = BaseMaterial3D.CULL_DISABLED
	hair.shader = GROOM
	var count: int = file.get_32()
	var args := OS.get_cmdline_user_args()
	var first_page := maxi(0, args[0].to_int()) if not args.is_empty() else 0
	for page in ceili(float(count) / ROWS):
		var set_root := Node3D.new()
		view.add_child(set_root)
		for row in mini(ROWS, count - page * ROWS):
			var f_count = file.get_32()
			var f_tris = file.get_32()
			var h_count = file.get_32()
			var h_tris = file.get_32()
			var face = read_surface(file, f_count, f_tris, false)
			var groom = read_surface(file, h_count, h_tris, true)
			for col in VIEWS.size():
				var look: Vector2 = VIEWS[col]
				var anchor := Node3D.new()
				set_root.add_child(anchor)
				anchor.position = Vector3((VIEWS.size() - 1) * .5 - col, (ROWS - 1) * .5 - row, 0.) * SPACING
				anchor.basis = Basis(Vector3.RIGHT, deg_to_rad(-look.y)) * Basis(Vector3.UP, deg_to_rad(look.x))
				for mesh in [face, groom]:
					var instance := MeshInstance3D.new()
					instance.mesh = mesh
					anchor.add_child(instance)
					instance.position = Vector3(0., -1.65, .028)
		for i in 4:
			await RenderingServer.frame_post_draw
		var path := "res://.work/groom-study-%d.png" % (page + first_page)
		var err := view.get_texture().get_image().save_png(path)
		print("Groom study ", path, " ", error_string(err))
		if err != OK:
			quit(1)
			return
		set_root.queue_free()
	file.close()
	quit()
