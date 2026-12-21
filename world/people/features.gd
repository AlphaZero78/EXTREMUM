extends RefCounted
## Facial performance uses scene seconds. Every pose is a continuous function
## of time, even when replaying a card or skipping a camera. Distances are
## millimetres on the eye surface, then bounded muscle weights on the head.
var seed=.0
var phase=.0
var look=Vector2.ZERO
var blink=.0
var eyelids=Vector4.ZERO
var accents=Vector4.ZERO
var labial=Vector4.ZERO
var clock=.0
var thought=.0
var breath=.0
var squeeze=.0
var side=.0
var role=""

func configure(index:float,id:String):
	seed=index
	phase=seed*17.42
	side=1. if cos(phase)>0. else -1.
	role=id

static func pulse(t:float,center:float,width:float)->float:
	var u=(t-center)/width
	return exp(-u*u)

static func closure(t:float)->float:
	# A fast closing stroke, momentary seal, then a slower re-opening.
	return smoothstep(.0,.064,t)*(1.-smoothstep(.085,.204,t))

func focus(offset:Vector2,t:float):
	clock=t
	var tempo=1.+.104*cos(phase)
	var beat=t*tempo+phase
	var cycle=3.41+seed*1.88
	# Two unequal intervals, with an occasional partial second blink.
	var local=fposmod(t+seed*5.19,2.*cycle)
	var dt=local if local<cycle-.33 else local-cycle-.16*sin(phase)
	var skew=.0036*side
	var left=closure(dt-skew)
	var right=closure(dt+skew)
	if seed>.71 and local>cycle-.33:
		left+=.86*closure(dt-.288-skew)
		right+=.86*closure(dt-.288+skew)
	blink=.5*(left+right)
	# The lids share one contact curve. A few milliseconds of asymmetry
	# matter most at the end of a blink, not when the lids are shut.
	eyelids.x=.5*(right-left)
	# Small saccades alternate short fixations. Keep the eye still between
	# them, without drifting like a pair of pendulums.
	var s=fposmod(beat,4.67)
	var follow=smoothstep(.716,.77,s)-smoothstep(1.366,1.435,s)
	var glance=smoothstep(2.45,2.54,s)-smoothstep(2.96,3.028,s)
	var dart=smoothstep(3.829,3.901,s)-smoothstep(4.069,4.15,s)
	look=offset+Vector2(side*(.408*follow-.73*glance+.255*dart),.105*follow-.44*glance+.152*dart)
	look+=Vector2(.067*sin(2.1*beat),.041*cos(1.78*beat))
	look=look.limit_length(4.19)
	thought=pulse(s,2.763,.342)
	breath=.5+.5*sin(beat*1.718+.49*sin(.367*t+phase))
	squeeze=pulse(s,1.444,.174)+.68*pulse(s,4.014,.2)

func perform(amount:Vector3,line_time:float,line_end:float,mood:float):
	var t=line_time
	var smile=clampf(amount.x,-.72,1.)
	var concern=clampf(-smile*1.42-minf(.0,amount.y)*.53,.0,1.)
	var speaking=t>=.0
	var ponder=.0
	var resolve=.0
	var swallow=.0
	var pauses=.0
	var phrase=clock
	if speaking:
		phrase=t
		ponder=pulse(t,.34,.241)
		resolve=pulse(t,line_end-.07,.302)
		swallow=pulse(t,line_end+.293,.154)
		pauses=(1.-smoothstep(.058,.26,amount.z))*smoothstep(.08,.35,t)*(1.-smoothstep(line_end,line_end+.38,t))
		concern+=maxf(.0,-mood)*.47*ponder
	else:
		# Individual accents of the handover. A moment of concentration
		# over the ledger, a careful read of the card, then recognition.
		var u=fposmod(clock,14.)
		match role:
			"admit_clerk":
				ponder=.74*pulse(u,2.18,.461)
				resolve=pulse(u,5.69,.345)
				swallow=.78*pulse(u,6.78,.26)
			"admit_visitor":
				ponder=.95*pulse(u,7.64,.47)
				resolve=.93*pulse(u,8.972,.39)
				swallow=pulse(u,5.347,.226)
			"admit_child":
				ponder=.67*pulse(u,8.339,.241)
				resolve=pulse(u,9.39,.481)
	var joy=maxf(.0,smile)
	var down=smoothstep(.38,2.23,-look.y)
	var startle=clampf(ponder+.32*amount.y,.0,1.)
	# Asymmetric narrowing, cheek lift and pupil change.
	eyelids.y=clampf(.023+.111*joy+.129*concern+.064*thought+.071*squeeze+.038*down-.088*startle,-.043,.325)
	eyelids.z=side*(.016*squeeze+.04*thought-.029*resolve+.008*sin(phase+.76*clock))
	eyelids.w=clampf(.237*startle-.11*resolve+.050*sin(phase+clock*.63),-.21,.35)
	# Inner brow gathering, unilateral lift, malar lift, alar widening.
	accents.x=clampf(.49*concern+.27*ponder+.11*thought-.08*resolve,.0,.86)
	accents.y=side*(.51*ponder-.28*resolve+.229*thought+.083*squeeze+.049*breath)
	accents.z=clampf(.59*joy+.13*squeeze+.19*resolve+.09*amount.z,.0,1.)
	accents.w=clampf(.27*breath+.236*ponder+.285*amount.z+.16*swallow,.0,.79)
	# Lip press between phrases, unilateral corner tension and rounding
	# on selected syllables. The resting teeth do not move with the lips.
	labial.x=(.114+.237*concern+.57*swallow+.31*pauses+.269*ponder)*(1.-smoothstep(.0,.33,amount.z))
	labial.y=side*(.074*thought+.089*joy+.164*resolve-.094*ponder+.061*squeeze)
	labial.z=amount.z*(.52+.34*sin(phase+phrase*10.45)+.135*cos(.97+phrase*15.19))
	labial.w=swallow
