extends "res://world/architecture/room_tools.gd"
## Enamel, marble and joinery shared by the public desk and the mail room.
## The fourth colour channel selects a foundry finish.
const MORTAR=Color(.274,.284,.254,.85)
const GROUT=Color(.258,.293,.279,1.)
const GREENSTONE=Color(.219,.294,.283,.85)
const JADE=Color(.225,.359,.328,.35)
const FIR=Color(.154,.249,.231,.35)
const HONEY=Color(.683,.434,.206,.77)
const UMBER=Color(.254,.152,.092,.77)
const OXIDE=Color(.378,.198,.141,.85)
const COPPER_EDGE=Color(.78,.507,.275,.56)
const ANTIQUE=Color(.308,.227,.147,.56)
const TERRAZZO=Color(.531,.509,.449,1.)
const MOSS=Color(.225,.331,.289,.85)
const BONE_TILE=Color(.743,.692,.603,.35)
const CHALK=Color(.788,.733,.62,.85)
const ALABASTER=Color(.77,.751,.656,1.)
const ARCH=Color(.492,.509,.497,1.)
const ASHLAR=Color(.656,.617,.53,1.)
const DARK=Color(.086,.113,.111,.85)
const BLACKWOOD=Color(.161,.126,.109,.77)
const JADE_BLACK=Color(.093,.212,.203,.85)
const LIGHT_BLUE=Color(.413,.584,.668,.60)
const WICK=Color(.942,.658,.337,.60)
const MAINS=Color(.119,.146,.157,.95)
const BRASS=Color(.714,.482,.214,.56)
const OPAL=Color(.98,.816,.514,.70)
const TYPE=Color(.916,.838,.626,.85)
const EAST=6.2
const END=4.5
const FRONT=5.5
const SPRING=2.89
const RISE=3.59
const VAULT_RIBS=[-4.304,-2.14,.198,2.765,5.285]

func pipe_z(x:float,y:float,z:float,z2:float,r:float,mat:Color,sides:=14)->void:
	k.tube(Vector3(x,y,z),Vector3(x,y,z2),r,mat,sides)

func cornice(y:float,z:float,width:float,height:float,c:Color,lip:=.052):
	k.block(.0,y,z,width,height,lip,c)
	k.block(.0,y-height*.5,z+.011,width,.014,lip+.028,grain(c,.86))
	k.block(.0,y+height*.5,z+.004,width,.019,lip+.021,grain(c,1.107))

func enamel_board(pos:Vector3,w:float,h:float,caption:String,cap:float,finish:=FIR,ink:=TYPE):
	k.push(pos)
	soft(.0,.0,.0,w,h,.049,minf(.058,h*.155),ANTIQUE,3)
	soft(.0,.0,.021,w-.017,h-.016,.025,minf(.053,h*.145),finish,3)
	box_rim(0.,0.,.034,w-.064,h-.058,.006,ink)
	lettering(caption,0.,0.,.035,cap,ink,true,w-.118)
	for side in [-1.,1.]:
		screw(side*(w*.5-.056),.0,.036,.009,BRASS)
	k.pop()

# The city's mark is a mirrored tunnel lining above two converging rails.
func lining_badge(x:float,y:float,z:float,r:float,base:Color,edge:Color):
	disc(x,y,z,r,base,32)
	ring_z(x,y,z+.001,r,r,z+.002,r*.933,r*.933,edge,32)
	ring_z(x,y-.112*r,z+.003,r*.65,r*.65,z+.003,r*.583,r*.583,edge,22,.0,PI)
	ring_z(x,y-.112*r,z+.003,r*.474,r*.474,z+.003,r*.408,r*.408,edge,22,.0,PI)
	for s in [-1.,1.]:
		line2(Vector2(x+.121*s*r,y-.041*r),Vector2(x+.475*s*r,y-.527*r),z+.004,.069*r,edge)
	panel(x,y-.201*r,z+.005,.702*r,.045*r,edge)
	panel(x,y-.366*r,z+.005,.94*r,.048*r,edge)

func hood_lamp(pos:Vector3,r:float,finish:Color):
	k.push(pos)
	lathe(0.,.0,.0,[[r*.178,r*.913],[r*.221,r],[r*.282,r,BRASS],[r*.333,r*.969],[r*.658,r*.406],[r*.746,r*.334],[r*.91,r*.282,BRASS],[r*.978,r*.235]],finish,22)
	k.drum(0.,r*.185,.0,r*.87,.012,TYPE,22)
	oval(.0,.0,.0,.794*r,.761*r,.794*r,WICK,16,9,.84)
	k.drum(.0,r*.804,.0,r*.231,r*.443,MAINS,13)
	for j in 6:
		var d=Vector3(cos(TAU*j/6.),.0,sin(TAU*j/6.))
		tubing([.636*r*d+Vector3.UP*r*.199,.492*r*d-Vector3.UP*r*.302,.203*r*d-Vector3.UP*r*.485,Vector3.DOWN*r*.52],.012*r,BRASS,5)
	k.drum(.0,-r*.508,.0,.17*r,.124*r,ANTIQUE,9)
	k.pop()

func rosette(center:Vector3,width:float,height:float,mat:Color):
	var a=center+Vector3.UP*height
	var b=center+Vector3.RIGHT*width
	var c=center-Vector3.UP*height
	var d=center-Vector3.RIGHT*width
	quad(d,c,b,a,mat)

func wall_light(x:float,y:float,z:float):
	k.push(Vector3(x,y,z))
	soft(0.,.206,-.271,.163,.216,.088,.042,MAINS)
	for s in [-1.,1.]:
		screw(.0,.207+s*.074,-.226,.0083,ANTIQUE)
	pipe_z(0.,.251,-.238,-.184,.028,BRONZE,11)
	tubing([Vector3(.0,.25,-.259),Vector3(.0,.257,-.085),Vector3(0.,.247,-.034),Vector3(.0,.226,.0),Vector3(.0,.185,.0)],.015,BRASS)
	hood_lamp(Vector3.ZERO,.213,FIR)
	k.pop()
