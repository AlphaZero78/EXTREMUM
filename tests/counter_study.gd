extends "res://tests/seventh.gd"
## Single continuous performance under the same lens at both ends of
## the counter. The camera positions are exactly the ones offered in game.
func run():
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	await frames(10)
	var args=OS.get_cmdline_user_args()
	prefix="v8" if args.is_empty() else args[0]
	app.continue_slot=""
	app.ui.title_fade=4.
	await click("street")
	await click("streetcam:seventh")
	app.street.manual=true
	await click("streetcam:study_0")
	await photo("transfer",5.74,true)
	await photo("write",1.75,true)
	await photo("lift",3.41,true)
	await photo("offer",4.85,true)
	await photo("return",7.38,true)
	await photo("bag",10.5,true)
	await click("streetcam:study_3")
	await photo("ticket",5.74,true)
	await click("streetcam:study_1")
	await photo("clerk",4.52,true)
	await photo("read",1.45,true)
	await click("streetcam:study_2")
	await photo("family",9.42,true)
	await photo("react",6.5,true)
	app.stop()
	app.sound.shutdown()
	await create_timer(.25).timeout
	quit(1 if not bad.is_empty() else 0)
