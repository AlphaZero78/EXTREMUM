extends "res://tests/seventh.gd"
## Real dialogue-camera inputs at all 20 working positions, plus the
## admission office. Keep only the new proof in the current folder.
func portrait(tag:String,clean:bool):
	app.street.clean=clean
	app.street.mask=.0
	app.ui.mouse=Vector2(-250,-250)
	app.ui.hover=""
	app.ui.queue_redraw()
	await frames(4)
	var region=Rect2(-1,-1,app.ui.size.x+2,app.ui.size.y+2)
	for item in app.ui.hit_boxes:verify(region.encloses(item[0]),"outside "+tag+" "+item[1])
	var code=root.get_texture().get_image().save_png("res://evidence/"+prefix+"_"+tag+".png")
	verify(code==OK,"render "+tag)
	app.street.clean=false
	app.ui.queue_redraw()
	await frames(2)

func run():
	app=Main.new()
	app.set_meta("automated",true)
	root.add_child(app)
	var args=OS.get_cmdline_user_args()
	prefix="v8" if args.is_empty() else args[0]
	app.ui.title_fade=4.
	app.prefs.font=2
	app.settings_apply()
	app.continue_slot=""
	await frames(9)
	await click("street")
	var r=app.street
	var conversation=r.nearby
	var count=0
	for place in conversation.LINES:
		await click("streetcam:"+place)
		await frames(4)
		for k in conversation.LINES[place].size():
			var cmd="streetcam:near_"+str(k)
			var tag="meet_"+place+str(k)
			stage=tag
			await click(cmd)
			var body=conversation.speaker
			if body==null:
				check(false,"no speaker "+tag)
				continue
			conversation.age=1.94
			await frames(9)
			verify(body.layer==0 and body.head_mesh and body.visible,tag+" detail")
			verify(body.line_time>0. and not body.phrases.is_empty(),"dialogue not active")
			for line in conversation.LINES[place][k].slice(3):
				verify(app.ui.lines_for("“"+line+"”",674,18,app.ui.SERIF).size()<=2,"text "+tag)
			var p=body.to_global(body.get_bone_global_pose(3)*Vector3(0.,.073,-.116))
			var camera=app.town.cam
			var screen=camera.unproject_position(p)/app.ui.size
			verify(camera.is_position_in_frustum(p) and screen.y>.091 and screen.y<.59,"eyes outside portrait")
			var target=body.to_local(camera.global_position)
			var head=body.get_bone_global_pose(3)
			var delta=head.affine_inverse()*target-Vector3(.0,.075,-.116)
			var focus=Vector2(atan2(delta.x,-delta.z),atan2(delta.y,Vector2(delta.x,delta.z).length()))*12.
			var angle=(focus-body.features.look)*(180./PI/12.)
			verify(angle.length()<12.,"looking away while answering "+tag+": "+str(angle))
			var face=head.basis.get_euler()
			var clavicle=body.get_bone_global_pose(1)
			var toward=clavicle.basis.inverse()*(target-head.origin)
			print("SPEAKER ",tag," eyes ",screen.snapped(Vector2(.01,.01))," miss° ",angle.round()," pose° ",(face*180./PI).round()," target° ",snappedf(rad_to_deg(atan2(-toward.x,-toward.z)),.1))
			await portrait(tag,true)
			if place in ["north","school","saloon"] and k==0:await portrait("talk_"+place,false)
			await click("streetcam:near_-1")
			verify(conversation.selected==-1 and body.line_time<0.,"finished "+tag)
			count+=1
	await click("streetcam:seventh")
	await click("streetcam:ask")
	await click("streetcam:question1")
	var clerk=app.town.rooms.below.actors.actors[0]
	r.reply_time=1.42
	await frames(7)
	verify(clerk.line_time>=1.42,"clerk answers the right question")
	await portrait("response",false)
	await click("streetcam:silence")
	verify(clerk.line_time<0.,"finished at the counter")
	await click("streetcam:exit")
	print("ENCOUNTERS ",count," speakers, ",checks," checks, ",presses," clicks, ",bad)
	app.sound.shutdown()
	quit(0 if bad.is_empty() else 1)
