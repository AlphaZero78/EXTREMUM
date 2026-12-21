extends "res://world/architecture/room_tools.gd"
## Archival props. The register is explicitly the first summer's roster;
## its ink does not pre-empt changes in the live household database.

func room()->void:
	writing_table()
	radio()
	desk_lamp()
	wiring()
	ledger()
	small_things()

func writing_table()->void:
	k.push(FAMILY_DESK)
	for ix in [-1.,1.]:
		for iz in [-1.,1.]:
			var x=ix*.925
			var z=iz*.454
			k.block(x,-.431,z,.092,.749,.093,ROSEWOOD)
			k.block(x,-.714,z,.101,.174,.107,WALNUT)
			k.block(x,-.645,z,.11,.039,.111,BRONZE)
			k.block(x,-.093,z,.136,.183,.118,CHERRY)
			k.beam(Vector3(x,-.381,z),Vector3(x-ix*.31,-.067,z),.043,grain(WALNUT,1.24))
		k.block(.925*ix,-.527,0.,.067,.08,.872,CHERRY)
		k.block(.925*ix,-.151,0.,.069,.141,.89,ROSEWOOD)
	k.block(0.,-.514,-.022,1.854,.066,.059,CEDAR)
	k.block(0.,-.144,-.47,1.838,.138,.077,WALNUT)
	k.block(0.,-.144,.469,1.834,.17,.078,WALNUT)
	for j in 3:
		var cx=(j-1)*.576
		soft(cx,-.145,.52,.557,.146,.046,.014,CHERRY,2)
		outline(cx,-.145,.544,.48,.1,.006,.002,grain(OAK,.9))
		plaque(cx,-.133,.551,.111,.05,.0028,BRONZE,.002)
		for s in [-1.,1.]:screw(cx+.041*s,-.133,.554,.0054,COPPER)
		knob(cx,-.145,.554,.025)
	slab(0.,-.052,0.,2.114,.057,1.099,.046,WALNUT)
	for j in 6:
		var z=.183*(j-2.5)
		slab(0.,-.0151,z,2.117,.03,.1815,.009,grain(OAK,[.778,.909,.829,.861,.883,.784][j]),2)
		for s in [-1.,1.]:
			k.drum(.96*s,.0002,z,.0042,.001,RIM,6)
	for i in 61:
		var x=k.rng.randf_range(-1.,.91)
		var z=k.rng.randf_range(-.527,.527)
		paving(x,.00065,z,minf(1.04-x,k.rng.randf_range(.04,.26)),.00067,grain(CEDAR,k.rng.randf_range(.79,1.27)))
	for s in [-1.,1.]:
		k.block(s*.998,-.042,.552,.109,.074,.014,BRONZE)
		bolts(s*.998-.028,-.039,.561,.061,0,2,.006,GOLD)
	# A worn, stitched green writing pad beneath the ledger.
	slab(.009,.0038,.127,1.062,.0058,.689,.031,Color(.104,.229,.196,.85))
	top(Vector3(.009,.008,.127))
	box_rim(0.,0.,0.,1.026,.651,.0027,OAK)
	box_rim(0.,0.,.0004,1.013,.639,.0012,BRONZE)
	k.pop()
	k.pop()

func radio()->void:
	k.push(Vector3(-1.578,DESK_Y,-1.163),.084)
	for side in [-1.,1.]:
		for sign_z in [-1.,1.]:
			k.drum(.212*side,.012,.073*sign_z,.021,.023,LETTER,9)
	soft(0.,.192,0.,.64,.347,.241,.052,WALNUT,6)
	soft(0.,.19,.105,.628,.334,.043,.052,CHERRY,6)
	soft(0.,.194,.13,.591,.295,.027,.039,grain(CEDAR,.652),6)
	soft(0.,.194,.143,.573,.273,.011,.028,BRONZE,5)
	soft(0.,.195,.151,.561,.263,.011,.022,WALNUT,5)
	# The dial is under a brass bezel, with a separate indicator and backlight.
	soft(.136,.237,.158,.247,.133,.019,.012,BRONZE)
	soft(.136,.237,.165,.231,.115,.009,.006,grain(LAMP_GLASS,.684))
	for j in 25:
		var y=.237+.009*float(j%3==0)
		panel(.029+.009*j,y,.1707,.00153,.009 if j%3 else .024,LETTER)
	panel(.137,.252,.1708,.22,.002,LETTER)
	panel(.137,.221,.1708,.22,.002,LETTER)
	lettering("80      96      108",.136,.27,.171,.016,LETTER,false,.207)
	lettering("回 风   ·   北 站",.136,.201,.171,.016,LETTER,true,.204)
	k.block(.172,.24,.172,.0035,.101,.002,GARNET)
	for xx in [.064,.214]:
		k.tube(Vector3(xx,.115,.148),Vector3(xx,.115,.171),.049,BRONZE,18,.046)
		k.tube(Vector3(xx,.115,.168),Vector3(xx,.115,.194),.039,CARBON,18,.033)
		disc(xx,.115,.195,.026,grain(CHERRY,.73),16)
		ring_z(xx,.115,.196,.027,.027,.196,.025,.025,COPPER,22)
		flash(xx+.007,.127,.197,.0032,.027,PALE,-.394)
		for j in range(21):
			var angle=TAU*j/21.
			var offset=Vector3(xx+.0354*cos(angle),.115+.0354*sin(angle),.178)
			k.tube(offset-Vector3.BACK*.007,offset+Vector3.BACK*.009,.00172,TIN,5)
		for j in range(11):
			var a=-1.955+.391*j
			flash(xx+.055*sin(a),.115+.055*cos(a),.1571,.0014,.0072,HEMP,-a)
	for i in 3:
		k.block(.117+i*.019,.108,.171,.013,.033,.025,PALE if i!=1 else WINE)
	# A slotted speaker with vertical weave and a central medallion.
	soft(-.136,.195,.157,.26,.244,.023,.032,F.IRON)
	soft(-.136,.195,.168,.245,.227,.012,.027,grain(HEMP,.65))
	for xx in range(-17,18):panel(-.136+xx*.0064,.195,.1744,.0015,.206,grain(OAK,1.039))
	for yy in range(-14,15):panel(-.136,.195+yy*.00693,.1748,.227,.00126,grain(FLAX,.843))
	for i in range(-4,5):
		soft(-.136,.195+i*.023,.179,.242-absf(i)*.003,.009,.011,.002,BRONZE,1)
	disc(-.136,.195,.187,.031,LETTER,22)
	strap(-.136,.195,.187,.031,.031,.003,.003,COPPER,17,0.,TAU)
	for s in [-1.,1.]:
		flash(-.136+.009*s,.194,.191,.004,.026,COPPER,.71*s)
	k.block(-.136,.202,.192,.009,.003,.004,GOLD)
	for sx in [-1.,1.]:
		for sy in [-1.,1.]:screw(sx*.284,.193+.129*sy,.151,.0045,GOLD)
		k.block(.165*sx,.368,-.009,.048,.018,.057,GOLD)
	tubing([Vector3(-.165,.375,-.012),Vector3(-.165,.391,-.012),Vector3(-.152,.411,-.012),Vector3(-.129,.415,-.012),Vector3(.131,.415,-.012),Vector3(.147,.409,-.012),Vector3(.161,.395,-.012),Vector3(.164,.375,-.012)],.013,WALNUT)
	k.drum(.232,.364,-.063,.021,.033,BRONZE,10)
	k.tube(Vector3(.231,.376,-.061),Vector3(.284,.717,-.066),.0063,RIM,8,.0042)
	k.tube(Vector3(.284,.717,-.066),Vector3(.327,1.006,-.07),.0035,RIM,8,.0027)
	oval(.327,1.006,-.07,.016,.018,.016,F.INK,7,5)
	tubing([Vector3(-.203,.097,-.094),Vector3(-.247,.038,-.151),Vector3(-.337,.012,-.19),Vector3(-.371,.012,-.233),Vector3(-.386,.007,-.278),Vector3(-.397,-.033,-.337),Vector3(-.397,-.108,-.358)],.009,LETTER)
	k.pop()

func wiring():
	# Lamp and receiver both plug into a porcelain strip at the back edge.
	# The supply cable hangs loosely to the skirting board on the far wall.
	tubing([Vector3(-2.093,1.294,-.918),Vector3(-2.075,1.279,-1.079),Vector3(-2.092,1.278,-1.214),Vector3(-2.088,1.278,-1.364),Vector3(-2.082,1.273,-1.407),Vector3(-2.073,1.244,-1.452),Vector3(-2.071,1.167,-1.481)],.008,LETTER)
	soft(-2.049,1.151,-1.406,.239,.118,.077,.021,BONE)
	for x in [-2.071,-2.004]:
		k.tube(Vector3(x,1.154,-1.434),Vector3(x,1.154,-1.483),.021,LETTER,10)
	tubing([Vector3(-1.965,1.145,-1.407),Vector3(-1.926,1.137,-1.473),Vector3(-1.877,1.051,-1.572),Vector3(-1.818,.838,-1.631),Vector3(-1.748,.678,-1.752),Vector3(-1.631,.579,-1.979),Vector3(-1.556,.563,-2.296),Vector3(-1.469,.589,-2.608),Vector3(-1.412,.691,-2.749),Vector3(-1.389,.838,-2.817),Vector3(-1.389,.903,-2.878)],.012,LETTER)
	soft(-1.389,.901,-2.939,.153,.197,.087,.019,BONE)
	k.tube(Vector3(-1.389,.901,-2.923),Vector3(-1.389,.901,-2.864),.041,LETTER,13)
	for s in [-1.,1.]:screw(-1.389,.901+s*.067,-2.894,.009,TIN)

func desk_lamp()->void:
	var lamp_z=READING.z-.093
	var x=READING.x-.093
	var y=DESK_Y
	lathe(x,y,lamp_z,[[0.,.096],[.011,.116],[.031,.12,BRONZE],[.041,.111],[.066,.076],[.078,.061,COPPER],[.083,.034],[.112,.023]],CARBON,24)
	k.drum(x,y+.186,lamp_z,.021,.228,BRONZE,14)
	k.drum(x,y+.142,lamp_z,.033,.043,GOLD,16,.024)
	tubing([Vector3(x,y+.254,lamp_z),Vector3(x,y+.421,lamp_z),Vector3(x+.008,y+.501,lamp_z+.02),Vector3(x+.029,y+.55,lamp_z+.06),Vector3(x+.071,y+.57,lamp_z+.092),Vector3(READING.x,1.831,READING.z)],.016,COPPER,14)
	k.push(Vector3(READING.x,1.816,READING.z),-.043)
	lathe(0,-.054,0.,[[0.,.157,BRONZE],[.015,.163,COPPER],[.024,.156],[.074,.127],[.103,.092],[.122,.037,BRONZE],[.142,.028],[.147,0]],GREEN,32)
	k.drum(0,-.053,0.,.147,.006,BONE,30)
	oval(0,-.066,0,.119,.09,.119,LAMP_GLASS,20,10)
	tubing([Vector3(.116,-.043,0),Vector3(.116,-.151,0)],.0023,BRONZE,6)
	oval(.116,-.153,0,.014,.02,.014,COPPER,8,6)
	k.pop()

func ledger()->void:
	k.push(Vector3(-1.31,DESK_Y+.009,-.625),.038)
	slab(0.,.0048,0.,.618,.0145,.399,.015,grain(WINE,.624),4)
	# Rounded spine, linen thread, thumb-worn corners and raised page tabs.
	k.tube(Vector3(.0,.02,-.2),Vector3(.0,.02,.2),.014,grain(ROSEWOOD,1.064),12)
	for sign0 in [-1.,1.]:
		for dz in [-.191,.191]:
			k.block(sign0*.291,.0121,dz,.032,.0023,.012,grain(BRONZE,.849))
	for j in range(6):
		var z=-.16+.062*j
		tubing([Vector3(-.009,.036,z),Vector3(.0,.039,z-.008),Vector3(.009,.036,z-.016)],.00084,FLAX,5)
	for s in [-1.,1.]:
		var center=.155*s
		slab(center,.023,0.,.291,.024,.381,.007,grain(HEMP,1.11),3)
		for i in range(7):
			var t=.014+i*.0039
			var shade=grain(FLAX,1.07+.095*(i%3))
			k.block(center,t,.192,.292,.002,.002,shade)
			k.block(center,t,-.192,.292,.002,.002,shade)
			k.block(s*.301,t,0,.002,.002,.38,shade)
		# Match the sloped pages on the two covers. The wedge closes the
		# shadow gap between the crown of the stack and the printed sheet.
		var spine_corner=Vector3(s*.012,.04222,.189)
		var leaf_corner=Vector3(s*.298,.03566,.189)
		for d in [0.,-.378]:
			quad(spine_corner+Vector3.BACK*d,leaf_corner+Vector3.BACK*d,Vector3(leaf_corner.x,.034,d+.189),Vector3(spine_corner.x,.034,d+.189),grain(FLAX,1.23))
		top(Vector3(center,.039,.0))
		turn(Vector3.UP,.023*s)
		panel(0,0,.0,.286,.379,PAPER)
		box_rim(0,0,.00045,.263,.351,.00146,RULE)
		box_rim(0,0,.00052,.257,.345,.00081,RULE)
		if s<0:residents_sheet()
		else:desk_sheet()
		k.pop()
		for i in range(4):
			var x=s*(.012-.004*i)
			var p0=Vector3(x,.042-.006*i,.19)
			var p1=Vector3(x-.004*s,.036-.006*i,.19)
			quad(p0,p1,p1-Vector3.BACK*.38,p0-Vector3.BACK*.38,grain(PAPER,.865))
	slab(0.,.022,.023,.011,.002,.42,.001,WINE,2)
	k.block(.19,.017,.229,.024,.004,.124,GARNET,Vector3(.062,0,-.039))
	# Three worn, stitched bookmark tabs protrude below the old ledger.
	for i in range(3):
		k.block(.305,.019+i*.007,-.131+i*.058,.032,.002,.037,[AMBER,GREEN,GARNET][i])
	k.pop()

func residents_sheet():
	lettering("回风镇居民名册",0,.141,.00082,.0315,LETTER,true,.233)
	lettering("第一年　夏季　　接任副本",0,.104,.00096,.0134,RULE,true,.222)
	for y in [.083,.059,.028,-.003,-.034,-.065,-.096,-.127]:
		panel(0,y,.00063,.237,.00081,RULE)
	for x in [-.119,-.062,.01,.119]:panel(x,-.022,.00071,.00072,.21,RULE)
	for item in [["编号",-.089],["姓名",-.026],["原登记",.064]]:
		lettering(item[0],item[1],.071,.00112,.0135,RULE,true)
	var names=[["林梅","机修记录员"],["林岚","小学生"],["葛进","司炉工"],["卢英","护士"],["葛小川","学生"],["葛山","退休工人"]]
	for i in names.size():
		var row=.0436-i*.031
		lettering("%04d"%(i+1),-.091,row,.00115,.0159,LETTER,false,.042)
		lettering(names[i][0],-.027,row,.00115,.0189,LETTER,true,.058)
		lettering(names[i][1],.064,row,.00115,.0159,LETTER,false,.094)
	lettering("北站保留原件",-.048,-.148,.00112,.0128,RULE,true)
	lettering("一",.089,-.148,.00114,.0128,LETTER,true)

func sign_receipt(person:String,when:String) -> void:
	# This mesh belongs to a single playthrough. Restoring an earlier
	# decision swaps the ink without rebuilding the furniture or book.
	k.push(Vector3(-1.31,DESK_Y+.009,-.625),.038)
	top(Vector3(.155,.039,0.))
	turn(Vector3.UP,.023)
	var blue=Color(.087,.178,.239,.81)
	lettering(person,.025,-.021,.00132,.0195,blue,true,.145)
	lettering(when,.004,-.062,.00141,.0132,blue,true,.105)
	lettering("杜平",.001,-.102,.0014,.0176,blue,true,.065)
	k.pop()
	k.pop()

func desk_sheet():
	lettering("暖房登记簿",0,.141,.00082,.028,LETTER,true,.202)
	lettering("回风镇　北站办事处",0,.103,.00093,.0133,RULE,true)
	for y in [.083,.041,-.001,-.043,-.085,-.127]:panel(0,y,.00071,.23,.0009,RULE)
	for i in 5:
		lettering(["旧址","钥匙","持有人","领用日","经办人"][i],-.085,.062-i*.042,.00102,.0146,RULE,true,.052)
	panel(-.053,-.022,.00071,.00086,.211,RULE)
	lettering("老镇长旧屋",.026,.063,.0011,.019,LETTER,true)
	lettering("黄铜　壹把",.021,.02,.00114,.0178,LETTER,true)
	# No fixed recipient. The campaign grants the house by the player's vote.
	lettering("存根　勿撕",-.058,-.146,.00105,.0127,RULE,true)
	disc(.074,-.097,.00116,.0388,grain(PAPER,.996),30)
	ring_z(.074,-.097,.00126,.0389,.0389,.00126,.0365,.0365,INK_RED,32)
	ring_z(.074,-.097,.00128,.0341,.0341,.00128,.0332,.0332,INK_RED,32)
	lettering("回风",.074,-.086,.00138,.0184,INK_RED,true)
	lettering("北站",.074,-.108,.00138,.0184,INK_RED,true)

func small_things()->void:
	# Painted enamel chipped at the lip; a fine metal ring masks the join.
	k.push(Vector3(-.846,DESK_Y+.008,-.705),-.184)
	var milk=Color(.844,.809,.706,.85)
	var blue=Color(.126,.226,.276,.85)
	lathe(0,0,0,[[-.0005,.0],[-.0005,.044,blue],[-.0014,.046],[-.0014,.049],[.004,.052],[.011,.058],[.128,.061],[.137,.064,blue],[.144,.064],[.144,.056],[.14,.055],[.115,.054]],milk,36)
	for j in [0.,1.]:
		top(Vector3(.0,.1221,.0))
		ring_z(.0,.0,.00009,.05-j*.006,.05-j*.006,.00018,.049-j*.006,.049-j*.006,grain(TEA,1.59),27,.42+j,4.92-j)
		k.pop()
	for i in range(7):
		var a=.359+.078*i
		var r=.0638
		oval(r*sin(a),.139+.0014*sin(i*2.),r*cos(a),.0043,.0029,.0016,grain(RIM,.719),7,4)
	k.drum(0,.119,0,.056,.006,TEA,26)
	k.drum(0,.108,0,.057,.019,grain(BONE,.46),26)
	var handle=[]
	for j in 15:
		var a=-1.79+3.58*j/14.
		handle.append(Vector3(.056+.055*cos(a),.079+.046*sin(a),0.))
	tubing(handle,.0092,milk,10)
	for y in [.034,.124]:oval(.058,y,.0,.014,.022,.024,grain(milk,.965),10,6)
	# Enamel station badge and a pair of fine blue bands.
	k.drum(0,.017,0,.0596,.006,blue,36)
	var mark_start=k.v.size()
	disc(0,.073,.061,.0225,blue,24)
	strap(0.,.073,.062,.0195,.0195,.0017,.0013,COPPER,18,0,TAU)
	for s in [-1.,1.]:flash(.006*s,.074,.064,.0021,.018,PALE,.662*s)
	# The fired transfer follows the cylinder. On the old flat badge the
	# edges stood almost 5 mm off the wall when seen beside the register.
	var inv=k.frame.affine_inverse()
	for j in range(mark_start,k.v.size()):
		var p=inv*k.v[j]
		var radius=.058+(p.y-.011)*.003/.117
		var phi=p.x/radius
		var d=radius+.00041+.211*(p.z-.061)
		k.v[j]=k.frame*Vector3(d*sin(phi),p.y,d*cos(phi))
		k.n[j]=k.frame.basis*Vector3(sin(phi),.0,cos(phi))
	k.pop()
	# A telegrapher's fountain pen with a narrow nib and removable cap.
	k.push(Vector3(-.937,DESK_Y+.017,-.546),.295)
	k.tube(Vector3(0,0,-.116),Vector3(0,0,.104),.0084,Color(.079,.156,.187,.85),12,.0095)
	for z in [-.113,.08,.088]:k.tube(Vector3(0,0,z),Vector3(0,0,z+.005),.01,GOLD,12)
	k.tube(Vector3(0,0,-.142),Vector3(0,0,-.113),.0023,COPPER,8,.0097)
	k.block(0,.0104,.055,.0036,.002,.068,COPPER)
	k.pop()
	# Copper-framed spectacles lying astride the old blue receipt booklet.
	k.push(Vector3(-1.934,DESK_Y,-.478),-.157)
	thin_book(Vector3(0.,0.,0.),.284,.031,.188,NAVY)
	top(Vector3(0.,.032,0.))
	box_rim(0,0,.0008,.25,.153,.0019,GOLD)
	lettering("北 站",0.,.042,.0016,.0246,GOLD,true)
	for s in [-1.,1.]:
		strap(s*.042,-.021,.00014,.036,.032,.0024,.0031,COPPER,36,0.,TAU)
		var anchor=Vector3(s*.078,-.016,.002)
		tubing([anchor,anchor+Vector3(.006*s,.003,.009),Vector3(.031*s,-.033,.009),Vector3(-.056*s,-.029,.012),Vector3(-.069*s,-.038,.007)],.0019,BRONZE,8)
		k.block(s*.012,-.013,.004,.0037,.011,.006,PALE)
		oval(s*.079,-.016,.003,.007,.008,.006,GOLD,8,5)
	strap(0.,-.014,.0014,.009,.006,.0024,.003,COPPER,11,0.,PI)
	k.pop()
	k.pop()
	# A tin box of correspondence and one uncancelled ticket.
	k.push(Vector3(-.59,DESK_Y,-1.15),-.103)
	thin_book(Vector3(0.,.001,0.),.311,.052,.267,grain(WINE,.69))
	slab(0.,.088,0.,.274,.07,.223,.011,TIN)
	slab(0.,.13,0.,.282,.017,.23,.014,GREEN)
	k.block(.0,.11,.119,.041,.031,.01,BRONZE)
	top(Vector3(0.,.139,.0),-.109)
	panel(0.,0.,.0008,.213,.115,grain(PAPER,.95))
	box_rim(0.,0.,.0012,.204,.103,.0026,WINE)
	lettering("回 风 北 站",0.,.022,.00164,.0225,INK_RED,true)
	lettering("候车凭证   N° 03",0.,-.019,.00167,.0143,LETTER)
	k.pop()
	k.pop()
	# Copper pot for pens and the radio log.
	k.push(Vector3(-2.219,DESK_Y,-1.194))
	lathe(0.,0.,0.,[[0.,.066],[.013,.071],[.149,.059,BRONZE],[.154,.063],[.162,.061],[.162,.054]],TIN,17)
	k.drum(0.,.151,0.,.055,.006,LETTER,16)
	for j in 5:
		var alpha=j*TAU/5.
		var n=Vector3(cos(alpha),0.,sin(alpha))
		var a=Vector3(.0,.093,.0)+.019*n
		var b=Vector3(.0,.248+.028*sin(j*3.73),.0)+.066*n
		k.tube(a,b,.0065,[WINE,TILE,CEDAR,BRONZE,OAK][j],6)
		var point=(b-a).normalized()
		k.tube(b,b+point*.026,.0065,OAK,6,.0016)
		k.tube(b+point*.026,b+point*.029,.0016,LETTER,6,.00058)
	k.pop()
func relief_sheet(person:String,address:String,when:String,subject:String,missing:String) -> void:
	# A dated slip lies on top of the old certificate. It is generated
	# from the same household delivery that the player can open in town.
	k.push(Vector3(-1.31,DESK_Y+.009,-.625),.038)
	top(Vector3(.155,.039,.0))
	turn(Vector3.UP,.023)
	var blue=Color(.087,.178,.239,.81)
	panel(0,.0,.0026,.281,.37,grain(PAPER,1.06))
	box_rim(0,0,.00302,.266,.349,.00155,RULE)
	box_rim(0,0,.00314,.26,.343,.00081,RULE)
	lettering("街道领用簿",0,.141,.00351,.028,LETTER,true,.204)
	lettering("回风镇　北站办事处",0,.104,.00368,.0138,RULE,true,.215)
	for y in [.084,.041,-.002,-.045,-.088,-.131]:panel(0,y,.00351,.231,.00094,RULE)
	var names=["日期","住址","户名","物资","未领"]
	var values=[when,address,person,subject,missing]
	for i in names.size():
		var y=.062-i*.043
		lettering(names[i],-.086,y,.00382,.0146,RULE,true,.052)
		lettering(values[i],.032,y,.00394,.0168 if i<2 else .0182,blue,true,.146)
	panel(-.054,-.023,.00360,.00092,.215,RULE)
	lettering("撤离时带走",-.058,-.147,.00383,.0128,INK_RED,true,.097)
	lettering("存　根",.084,-.147,.00388,.0137,RULE,true,.069)
	k.pop()
	k.pop()
