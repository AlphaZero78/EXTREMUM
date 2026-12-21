extends RefCounted
## Each sheet has a retained CanvasItem. Outgoing sheets keep only their
## last set of drawing commands, never live callbacks or input targets.
class Sheet extends RefCounted:
	var item=RID()
	var assets={}
	var xform=Transform2D.IDENTITY
	var born=0.
	var leaving=-1.
	var shape=""
	var role=""
	var token=""
	var anchor=Vector2.ZERO
	var travel=Vector2.ZERO
	var leave_by=Vector2.ZERO
	var scale=.0
	var rotate=.0
	var delay=.0
	var length=.26
	var opacity=1.
	var final_alpha=1.
	var depth=0
	var resting=false
	var unit=Vector2.ONE
	var exit_pose=Transform2D.IDENTITY
	var group=""
	func attach(parent:RID,z:int):
		item=RenderingServer.canvas_item_create()
		RenderingServer.canvas_item_set_parent(item,parent)
		RenderingServer.canvas_item_set_default_texture_filter(item,RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)
		depth=z
		RenderingServer.canvas_item_set_draw_index(item,z)
	func dispose():
		if item.is_valid():RenderingServer.free_rid(item)
		item=RID()
		assets.clear()
	func clear():
		RenderingServer.canvas_item_clear(item)
		assets.clear()
	func set_style(style:String,pivot:Vector2,reverse:bool):
		var side=-1. if reverse else 1.
		shape=style
		anchor=pivot
		match style:
			"drawer":travel=Vector2(68.,.0);leave_by=Vector2(59.,.0);length=.287
			"page":travel=Vector2(26.*side,.0);leave_by=Vector2(-22.*side,.0);length=.206
			"goal":travel=Vector2(-34.,0.);leave_by=Vector2(-19.,0.);length=.222
			"tool":travel=Vector2(.0,34.);leave_by=Vector2(.0,26.);length=.254
			"top":travel=Vector2(.0,-43.);leave_by=Vector2(0.,-42.);length=.304
			"dock":travel=Vector2(0.,44.);leave_by=Vector2(0.,39.);length=.318;delay=.037
			"dispatch":travel=Vector2(8.,48.);leave_by=Vector2(-7.,17.);scale=-.035;rotate=-.014;length=.386
			"menu":travel=Vector2(0.,22.);leave_by=Vector2(0.,9.);scale=-.018;length=.241
			"prompt":travel=Vector2(.0,15.);leave_by=Vector2(.0,13.);scale=-.025;length=.182
			"caption":travel=Vector2(-14.,18.);leave_by=Vector2(18.,9.);length=.225
			"preface":travel=Vector2(-21.,.0);leave_by=Vector2(0.,-10.);length=.367
			"slip":travel=Vector2(.0,17.);leave_by=Vector2(0.,-13.);length=.204
			"tooltip":travel=Vector2(.0,5.);leave_by=Vector2(.0,-4.);length=.117
			"lens":travel=Vector2(20.,.0);leave_by=Vector2(15.,0.);length=.19
			"front":travel=Vector2(-27.,0);leave_by=Vector2(-17.,0.);length=.442
			"veil":length=.231
			"flat":length=.115
	func depart(now:float):
		leaving=now
		exit_pose=xform
		final_alpha=opacity
		RenderingServer.canvas_item_set_draw_index(item,depth-1)
	func seek(now:float,reduced:bool)->bool:
		if leaving>=0.:
			var progress=clampf((now-leaving)/(.072 if reduced else minf(.19,length*.65)),0.,1.)
			if progress>=1. or final_alpha<.012:return false
			opacity=final_alpha*(1.-smoothstep(0.,1.,progress))
			xform=exit_pose
			if not reduced:xform.origin+=leave_by*progress*progress
		elif not resting:
			var age=now-born
			var u=clampf((age-(0. if reduced else delay))/(.092 if reduced else length),0.,1.)
			opacity=smoothstep(-.134,.775,u)
			# Braked travel, followed by a very small settling motion. Text
			# and the entire sheet are at exact pixel coordinates at rest.
			var back=.0 if reduced else .378 if shape in ["drawer","goal","tool","dispatch","prompt"] else .0
			var d=0. if reduced else (1.-u)*(1.-u)*((1.+back)*(1.-u)-back)
			xform=Transform2D(rotate*d,unit*(1.+scale*d),.0,Vector2.ZERO)
			xform.origin=anchor-xform.basis_xform(anchor)+travel*d
			if u>=1.:
				xform=Transform2D.IDENTITY
				resting=true
		else:return true
		RenderingServer.canvas_item_set_transform(item,xform)
		RenderingServer.canvas_item_set_modulate(item,Color(1.,1.,1.,opacity))
		return true

	# Mirror the CanvasItem operations used by the existing interface.
	func draw_string(font:Font,pos:Vector2,words:String,align:=0,width:=-1.,height:=16,col:=Color.WHITE):
		font.draw_string(item,pos,words,align,width,height,col)
	func draw_string_outline(font:Font,pos:Vector2,words:String,align:=0,width:=-1.,height:=16,stroke:=1,col:=Color.WHITE):
		font.draw_string_outline(item,pos,words,align,width,height,stroke,col)
	func draw_texture_rect(tex:Texture2D,r:Rect2,tile:bool,col:=Color.WHITE,transpose:=false):
		if tex:
			assets[tex]=true
			tex.draw_rect(item,r,tile,col,transpose)
	func draw_texture_rect_region(tex:Texture2D,r:Rect2,where:Rect2,col:=Color.WHITE,transpose:=false,clip:=true):
		if tex:
			assets[tex]=true
			tex.draw_rect_region(item,r,where,col,transpose,clip)
	func draw_set_transform(where:Vector2,angle:=.0,size:=Vector2.ONE):
		RenderingServer.canvas_item_add_set_transform(item,Transform2D(angle,size,.0,where))
	func draw_line(a:Vector2,b:Vector2,c:Color,thickness:=-1.,aa:=false):
		RenderingServer.canvas_item_add_line(item,a,b,c,thickness,aa)
	func draw_polyline(pts:PackedVector2Array,c:Color,thickness:=-1.,aa:=false):
		if pts.size()>1:RenderingServer.canvas_item_add_polyline(item,pts,PackedColorArray([c]),thickness,aa)
	func draw_rect(r:Rect2,c:Color,filled:=true,width:=-1.,aa:=false):
		if filled:RenderingServer.canvas_item_add_rect(item,r,c,aa)
		else:draw_polyline(PackedVector2Array([r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y),r.position]),c,width,aa)
	func draw_polygon(pts:PackedVector2Array,colors:PackedColorArray,uvs:=PackedVector2Array(),tex:Texture2D=null):
		if tex:assets[tex]=true
		RenderingServer.canvas_item_add_polygon(item,pts,colors,uvs,tex.get_rid() if tex else RID())
	func draw_colored_polygon(pts:PackedVector2Array,col:Color,uvs:=PackedVector2Array(),tex:Texture2D=null):
		draw_polygon(pts,PackedColorArray([col]),uvs,tex)
	func draw_arc(at:Vector2,rad:float,lo:float,hi:float,points:int,tint:Color,width:=-1.,aa:=false):
		var p=PackedVector2Array()
		p.resize(points)
		var step=(hi-lo)/maxi(1,points-1)
		for i in points:p[i]=at+Vector2.from_angle(lo+i*step)*rad
		draw_polyline(p,tint,width,aa)
	func draw_circle(at:Vector2,rad:float,col:Color,filled:=true,width:=-1.,aa:=false):
		if filled:RenderingServer.canvas_item_add_circle(item,at,rad,col,aa)
		else:draw_arc(at,rad,.0,TAU,clampi(ceili(rad*2.1),14,88),col,width,aa)
	func draw_dashed_line(a:Vector2,b:Vector2,col:Color,width:=-1.,dash:=2.,align:=true,aa:=false):
		var length=a.distance_to(b)
		if length<.001:return
		var dir=(b-a)/length
		var u=0.
		if align and length>dash:u=-fposmod(length+dash,2.*dash)*.5
		while u<length:
			draw_line(a+dir*maxf(0,u),a+dir*minf(length,u+dash),col,width,aa)
			u+=2.*dash

var on={}
var spent=[]
var used={}
var live=false
var reduced=false
var frame_time=0.
var previous=0.
var previous_size=Vector2.ZERO
var dt=0.
var parent:RID
var states={}
var follow={}
var hover=""
var held=""
var animating=false
var strikes={}
var sequence=0
var last_hover=""
var hover_age=0.
var hot={}
var points={}
var trigger_count=0

func wipe():
	for layer in on.values():layer.dispose()
	for layer in spent:layer.dispose()
	on.clear();spent.clear();used.clear()
	hot.clear();follow.clear();states.clear();strikes.clear()
	live=false

func begin(owner:Control,now:float,still:bool):
	if previous_size!=owner.size:
		previous_size=owner.size
		wipe()
	parent=owner.get_canvas_item()
	frame_time=now
	dt=clampf(frame_time-previous,.0,.1)
	if frame_time<previous:dt=.016
	previous=frame_time
	reduced=still
	used.clear()
	live=true
	animating=false
	sequence+=1
	hover=owner.hover
	held=owner.held
	if last_hover!=hover:
		hover_age=0.
		last_hover=hover
	else:hover_age+=dt
	if hover!="":
		hot[hover]=minf(1.,hot.get(hover,0.)+dt*8.75+.082)
		if hot[hover]<1.:animating=true
	for cmd in hot.keys():
		if cmd!=hover:
			animating=true
			hot[cmd]-=dt*6.4
			if hot[cmd]<=0:hot.erase(cmd)
	for cmd in strikes.keys():
		if frame_time-strikes[cmd]>.38:strikes.erase(cmd)
	for k in range(spent.size()-1,-1,-1):
		var layer=spent[k]
		if not layer.seek(frame_time,reduced):
			layer.dispose();spent.remove_at(k)
	if sequence%150==0:
		for key in states.keys():
			if sequence-states[key].seen>144:states.erase(key)
		for key in follow.keys():
			if sequence-follow[key][1]>144:follow.erase(key)
	
func drop(slot:String):
	var current=on[slot]
	current.depart(frame_time)
	on.erase(slot)
	spent.append(current)
	# Rapid paging never builds a second stack of windows.
	for i in range(spent.size()-2,-1,-1):
		if spent[i].role==slot:
			spent[i].dispose();spent.remove_at(i)

func take(slot:String,key:String,z:int,style:String,pivot:=Vector2.ZERO,reverse:=false)->Sheet:
	used[slot]=true
	var switching=on.has(slot) and on[slot].token!=key
	if switching:drop(slot)
	if not on.has(slot):
		var plate=Sheet.new()
		plate.role=slot;plate.token=key;plate.born=frame_time
		plate.attach(parent,4*z)
		plate.set_style("page" if switching and style=="drawer" else style,pivot,reverse)
		on[slot]=plate
	var sheet=on[slot]
	sheet.clear()
	sheet.seek(frame_time,reduced)
	if not sheet.resting:animating=true
	return sheet

func end():
	for slot in on.keys():
		if not used.has(slot):drop(slot)
	animating=animating or spent.size()>0 or hot.size()>1 or strikes.size()>0

func down(cmd:String,at_time:float):
	if cmd=="":return
	strikes[cmd]=at_time
	trigger_count+=1

func pressure(cmd:String)->float:
	if cmd==held:return 1.
	if not strikes.has(cmd):return 0.
	var age=clampf((frame_time-float(strikes[cmd]))/.224,.0,1.)
	return (1.-age)*(1.-age)*cos(age*5.41)

func shine(cmd:String)->float:
	var t=hot.get(cmd,0.)
	return t*t*(3.-2.*t)

func flip(key:String,value:Variant,duration:=.196)->Dictionary:
	if not states.has(key):states[key]={"old":value,"value":value,"time":-2.,"seen":sequence,"t":1.}
	var track=states[key]
	if track.value!=value:
		track.old=track.value
		track.value=value
		track.time=frame_time
	track.seen=sequence
	track.t=clampf((frame_time-track.time)/(.082 if reduced else duration),0.,1.)
	if track.t<1.:animating=true
	return track

func approach(key:String,target:float,rate:=18.)->float:
	var start=follow.get(key,[target,0])[0]
	var val=lerpf(start,target,1.-exp(-rate*dt))
	if absf(val-target)<.006 or reduced:val=target
	else:animating=true
	follow[key]=[val,sequence]
	return val
