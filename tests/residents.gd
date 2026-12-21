extends "res://tests/seventh.gd"
## Show the same subjects at street and ticket-window distances. Reuse the
## actual story cameras so the comparison is reproducible with F12 and Tab.
func run():
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	app.continue_slot=""
	app.ui.title_fade=4.
	prefix="v7"
	if "--draft" in OS.get_cmdline_user_args():prefix="../.work/people7"
	await frames(8)
	await click("street")
	await frames(14)
	await photo("north",-1.,true)
	await click("streetcam:detail")
	await photo("punch",-1.,true)
	await click("streetcam:detail")
	await click("streetcam:saloon")
	await frames(9)
	await photo("saloon",-1.,true)
	await click("streetcam:alternative")
	await photo("saloon_wide",-1.,true)
	await click("streetcam:detail")
	await photo("saloon_near",-1.,true)
	await click("streetcam:seventh")
	await photo("window",5.7)
	await click("streetcam:alternative")
	await photo("hall",4.4,true)
	for i in 6:
		await click("streetcam:study_"+str(i))
		await photo(["transfer","clerk","family","ticket","cup","letters"][i],[5.74,4.52,9.42,5.74,7.13,10.11][i],true)
		for actor in app.town.rooms.below.actors.actors:
			verify(actor.layer==0 and actor.head_mesh and actor.head_mesh.visible,actor.name+" in focus")
	await click("streetcam:ask")
	await photo("ask",4.52)
	print("PORTRAITS ",checks," checks, ",presses," clicks, ",bad)
	app.sound.shutdown()
	quit(0 if bad.is_empty() else 1)
