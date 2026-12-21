extends "res://tests/seventh.gd"
## Actual street zoom, real conversation and a speaking/idle A-B view.
## No custom portrait lamp or pre-rendered facial image.
func run():
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	await frames(10)
	var args=OS.get_cmdline_user_args()
	prefix=args[0] if not args.is_empty() else "v8"
	app.continue_slot=""
	app.ui.title_fade=4.
	await click("street")
	await click("streetcam:seventh")
	var street=app.street
	street.manual=true
	await photo("transfer",5.74,true)
	await click("streetcam:study_3")
	await photo("ticket",5.74,true)
	await click("streetcam:study_1")
	street.zoom=.61
	street.target_zoom=.61
	street.goal=Vector2.ZERO
	street.turn=street.goal
	await photo("ledger",1.74,true)
	await photo("recognition",4.52,true)
	await click("streetcam:ask")
	await click("streetcam:question1")
	street.zoom=.62
	street.target_zoom=.62
	street.goal=Vector2.ZERO
	street.turn=street.goal
	var actor=app.town.rooms.below.actors.actors[0]
	for j in 4:
		var t=[.329,.578,1.391,actor.line_end+.37][j]
		street.reply_time=t-5./30.
		await photo(["thinking","word","listening","rest"][j],4.5,true)
		print("  ",j," gaze ",actor.features.look," lips ",actor.features.labial," brow/cheek ",actor.features.accents)
	await click("streetcam:silence")
	app.stop()
	app.sound.shutdown()
	await create_timer(.25).timeout
	quit(1 if not bad.is_empty() else 0)
