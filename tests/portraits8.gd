extends "res://tests/neighbours_reel.gd"
## Short close study of three unbroken replies. All lines, timing and
## cameras are the playable street scenes, including their winter ambience.
## No stock images, burn-in faces or recorded voices are used.
const CUTS=[0.,2.57,10.15,12.94,21.42,24.82,28.61,31.76,43.62,48.]
const ZOOM=[[1.04,.911],[.888,.631],[1.024,.923],[.867,.663],
	[.868,.698],[1.04,.963],[1.011,.883],[.889,.613],[.964,1.037]]
const LAST_FRAME=1440
var full_line=""
var speaker
var summary={}
var take_failures=[]

func pick_shot(index:int):
	caption=""
	credit=""
	speaker=null
	var street=app.street
	match index:
		0:
			street.enter(app,"north")
			street.clean=true
			street.mask=.0
		1:
			turn("near_0")
			credit="回风北站　 /　检票员"
			speaker=street.nearby.speaker
			full_line=street.nearby.quote
		2:
			turn("saloon")
			if app.town.rooms.cast:app.town.rooms.cast.elapsed=9.176
		3:
			turn("near_0")
			credit="二一六号客车　 /　窗边的旅客"
			full_line=street.nearby.quote
			speaker=street.nearby.speaker
		4:
			turn("seventh")
			turn("study_1")
			app.town.rooms.below.actors.elapsed=.16
		5:turn("study_0")
		6:turn("study_2")
		7:
			turn("study_1")
			turn("question2")
			speaker=app.town.rooms.below.actors.actors[0]
			credit="第七城　 /　水务接待"
			full_line=street.visit.details[2]
			app.town.rooms.below.actors.elapsed=.18
		8:
			turn("north")
			turn("alternative")
			app.town.set_train("passenger",true,false)
	street.manual=true
	if index in [1,3,7]:
		if not speaker or full_line=="":failed=true
		summary[index]={"min_lid":1.,"max_lid":0.,"press":0.,"brow":0.,"open":0.,"max_error":0.}
	print("CLOSE ",index," ",CUTS[index]," ",credit)

func timed_words(t:float):
	# Anchor each group to the punctuation beats in this speaker's line.
	var presented=0
	var next=""
	var found=false
	for ch in full_line:
		if ch in ["“","”","「","」","《","》"]:continue
		next+=ch
		if ch in ["…","。","！","？","，","、","；"," "]:
			if ch in ["，","、"] and next.length()<13:continue
			if presented>=speaker.phrases.size() or speaker.phrases[presented].x>t+.17:
				found=true
				break
			next=""
		else:presented+=1
	caption=next if found and t<speaker.line_end+.68 else ""

func record_motion():
	var f=speaker.features
	var q=summary[stage]
	q.min_lid=minf(q.min_lid,f.blink)
	q.max_lid=maxf(q.max_lid,f.blink)
	q.press=maxf(q.press,f.labial.x)
	q.brow=maxf(q.brow,absf(f.accents.y))
	q.open=maxf(q.open,speaker.last_amount.z)
	var t=speaker.line_time
	if t>.99 and t<speaker.line_end-.19:
		var axis=speaker.get_bone_global_pose(3)
		var ray=axis.affine_inverse()*speaker.to_local(app.town.cam.global_position)-Vector3(.0,.076,-.118)
		var target=Vector2(atan2(ray.x,-ray.z),atan2(ray.y,Vector2(ray.x,ray.z).length()))
		q.max_error=maxf(q.max_error,rad_to_deg((target-f.look/11.82).length()))

func take_close(frame:int):
	var t=frame/30.
	if stage+1<CUTS.size()-1 and t>=CUTS[stage+1]:
		stage+=1
		pick_shot(stage)
	var local=t-CUTS[stage]
	var left=CUTS[stage+1]-t
	var u=smoothstep(CUTS[stage],CUTS[stage+1],t)
	var zoom=lerpf(ZOOM[stage][0],ZOOM[stage][1],u)
	if stage in [1,3,7]:zoom+=.061*smoothstep(.819,1.,u)
	app.street.zoom=zoom
	app.street.target_zoom=zoom
	var intro=.68 if stage==0 else (.201 if stage in [2,4,8] else .084)
	var outro=1.31 if stage==8 else (.182 if stage in [1,3,7] else .092)
	fade=1.-minf(smoothstep(.0,intro,local),smoothstep(.0,outro,left))
	ink=smoothstep(.14,.42,local)*smoothstep(.14,.44,left)
	app._process(1./30.)
	if speaker:
		timed_words(local)
		if local>.2 and speaker.layer==0:record_motion()
	app.ui.queue_redraw()
	overlay.queue_redraw()

func run():
	app=Main.new()
	app.set_meta("automated",true)
	app.set_meta("footage",true)
	app.prefs.music=0
	root.add_child(app)
	app.set_process(false)
	app.continue_slot=""
	ceiling=CanvasLayer.new()
	ceiling.layer=10
	root.add_child(ceiling)
	overlay=Control.new()
	overlay.size=Vector2(4096.,2304.)
	overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	overlay.draw.connect(draw_titles)
	ceiling.add_child(overlay)
	for i in LAST_FRAME+1:
		take_close(i)
		await RenderingServer.frame_post_draw
	for key in summary:
		var data=summary[key]
		print("GAZE ",key," ",data)
		if data.max_error>14. or data.max_lid<.75 or data.open<.45 or data.brow<.16:
			take_failures.append(key)
	app.sound.shutdown()
	print("CLOSE REEL ",root.size," failures ",take_failures)
	await create_timer(.27).timeout
	quit(1 if failed or not take_failures.is_empty() else 0)
