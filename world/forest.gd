extends RefCounted
## One set of whorls per species. Camera distance changes twig count,
## never the height, lean, orientation or outer extent of the principal boughs.
const F=preload("res://world/forge.gd")
const BARK=Color(.253,.199,.149,.77)
const UP=Vector3.UP

static func crown(kind:int,stage:int) -> ArrayMesh:
	var k=F.new(522+kind*189)
	var height=7.1+1.49*kind
	var tint=[Color(.184,.257,.193,.032),Color(.111,.219,.201,.029),Color(.148,.238,.209,.028)][kind]
	var radius=height*[.222,.186,.211][kind]
	var lean=Vector3(.11-.15*kind,0,.064*(kind+1.))
	var cut=[.19,.13,.205][kind]
	var bark=F.WOOD.lerp(BARK,.78)
	k.tube(Vector3(0,-.26,0),UP*height*.982+lean,.101+height*.0109,bark,5 if stage<2 else 9,.031)
	if stage==2:
		# Fluted buttresses emerge into the same soil as the trunk.
		for i in 5:
			var a=i*TAU/5.+kind*.371
			k.tube(UP*.89,Vector3(cos(a)*.366,-.202,sin(a)*.366),.058,bark,5,.142,false)
	for h in 9:
		var ratio=h/9.
		var y=height*lerpf(cut,.941,ratio)
		var center=UP*y+lean*(y/height)
		var size=radius*pow(1.-ratio,.712)
		var count=6 if h<7 else 4
		var twist=h*2.399+kind*.833
		for j in count:
			var a=(j+k.rng.randf_range(-.17,.184))*TAU/count+twist
			var dir=Vector3(cos(a),0,sin(a))
			var across=Vector3(-sin(a),0,cos(a))
			var length=size*k.rng.randf_range(.658,1.19)
			var fall=lerpf(1.,.37,ratio)
			var drop=(.231+.119*kind+k.rng.randf_range(-.181,.213))*fall
			var bend=k.rng.randf_range(-.187,.215)*fall
			var base=center+UP*(height*.117*fall)
			var tip=center+dir*length+across*bend-UP*drop
			var mid=base.lerp(tip,.614)-UP*(.172*fall)
			var left=mid+across*(size*.36)-UP*(height*.028)*fall
			var right=mid-across*(size*.351)-UP*(height*.033)*fall
			var color=k.tint(tint,.791,1.186)
			var flank=k.tint(color,.89,1.1)
			var top=(dir+UP*.79).normalized()
			var n1=(top+across*.38).normalized()
			var n2=(top-across*.41).normalized()
			if stage==0:
				k.tri(base,left,tip,color,n1)
				k.tri(base,tip,right,flank,n2)
				continue
			# Sweep the branch down under its own weight, with a short
			# upturned tip. Facets slant away from a continuous woody core.
			k.tri(base,left,mid,color,n1)
			k.tri(left,tip,mid,flank,n1)
			k.tri(base,mid,right,flank,n2)
			k.tri(mid,tip,right,color,n2)
			k.tri(center+UP*.127,right,left,color.darkened(.23),Vector3.DOWN)
			for side in [-1.,1.]:
				var edge=left if side>0. else right
				var point=tip.lerp(edge,.51)+dir*.118*fall-UP*(.117+.075*side)*fall
				k.tri(mid,edge,point,flank,(top+across*.619*side).normalized())
				k.tri(tip,point,mid,color,(top+across*.329*side).normalized())
			if stage<2:continue
			var pivot=center.lerp(tip,.631)-UP*.029*fall
			k.tube(center+UP*.051,pivot,.039*fall,bark,4,.019*fall,false)
			k.tube(pivot,tip,.019*fall,bark,4,.005,false)
			for q in 5:
				var u=.142+q*.174
				var rib=base.lerp(mid,minf(1.,u/.614)) if u<.614 else mid.lerp(tip,(u-.614)/.386)
				for side in [-1.,1.]:
					var length_factor=1.+.229*sin(13.*q+2.7*j+side*3.311+h)
					var span=across*side*size*(.348-u*.163)*length_factor
					var shoulder=rib+span*.454+dir*length*.079-UP*.108*fall
					var point=rib+span+dir*length*.208-UP*(.311-.027*q)*fall
					var sweep=rib+dir*length*.203-UP*.147*fall
					var bright=(UP*.742+dir*.542+across*side*.384).normalized()
					var shade=(dir*.553+across*side*.97+UP*.161).normalized()
					k.tri(rib,shoulder,sweep,flank,bright)
					k.tri(shoulder,point,sweep,color,shade)
					# Short needle sprays break up the long geometric edge.
					for p in 3:
						var origin=rib.lerp(point,.189+.255*p)
						var end=origin+dir*(.193-.033*p)*fall+span*.394-UP*(.154+.025*p)*fall
						k.tri(origin,origin+dir*.107*fall,end,flank,bright if p%2 else shade)
			# A dead spur lower down does not carry green needles.
			if h<2 and j%3==1:
				var root=center-UP*.413
				var nub=root+dir*.54+UP*.053
				k.tube(root,nub,.033,bark,4,.015,false)
				k.tube(nub,nub+dir*.16-UP*.134,.015,bark,4,.005,false)
	# Do not cap the tree with a detached geometric cone. Three thinner
	# sprays overlap the last branch whorl and follow the actual trunk.
	for tier in 3:
		var base_y=.931+.033*tier
		var leader=UP*height*base_y+lean*base_y
		var size=radius*(.144-.037*tier)
		var hand=3 if stage==0 else 5
		for i in hand:
			var a=i*TAU/hand+kind*.564+2.3*tier
			var axis=Vector3(cos(a),0,sin(a))
			var side=Vector3(-axis.z,0,axis.x)
			var tip=leader+axis*size*(.86+.26*sin(i*7.43+tier))-UP*height*(.053-.008*tier)
			var left=tip.lerp(leader,.294)+side*size*.527-UP*.014
			var right=tip.lerp(leader,.32)-side*size*.519
			var top=leader+UP*height*.02
			var tone=k.tint(tint,.859,1.221)
			k.tri(top,left,tip,tone,(axis+UP*.79+side*.22).normalized())
			k.tri(top,tip,right,tone.darkened(.092),(axis+UP*.86-side*.24).normalized())
			if stage==2:
				for sign_s in [-1.,1.]:
					var root=leader.lerp(tip,.36)
					var end=tip+axis*.079+side*(size*.377*sign_s)-UP*.069
					k.tri(root,root+side*(.136*sign_s),end,tint,(axis+UP*.63).normalized())
	return k.finish()
