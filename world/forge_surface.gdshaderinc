render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// MAT is encoded by the mesh forge in vertex alpha. Local coordinates keep
// panel wear attached to moving carriages, and world space controls the snow.
uniform sampler2D grit : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float snow = 0.85;
uniform bool old_town = false;
uniform float dark = 0.0;
uniform float grid = 1.0;
uniform float heat = 1.0;
uniform float focus_glow = 0.0;
uniform float faded = 0.0;
uniform float patina = 0.06;
uniform float wind = 0.56;
uniform float crop_motion = 1.0;
uniform vec2 heading=vec2(1.,.0);
uniform vec2 bell_swing = vec2(0.);
instance uniform float odometer = 0.0;
instance uniform float powered = 1.;
instance uniform float selected = .0;
instance uniform float assembly_y = 1000.;
instance uniform float assembly_depth = 1.;
instance uniform float raising = .0;
instance uniform vec2 restoring = vec2(.0);
instance uniform float dismantling = .0;
varying float below_ground;
instance uniform vec3 tyre_left = vec3(0.);
instance uniform vec3 tyre_right = vec3(0.);
uniform float surface_detail = 1.0;
varying vec3 wp;
varying vec3 wn;
varying vec3 loc;
varying vec3 local_normal;
varying float protected_surface;

void vertex(){
	loc=VERTEX;
	local_normal=NORMAL;
	protected_surface=step(215.5,UV2.x);
	below_ground=.0;
	if(UV2.y< -1999.5){
		// Sleepers settle in the order the real work party laid them.
		float key=clamp((assembly_depth-UV2.x)*24.+.5,.0,1.);
		below_ground=1.-step(.01,key);
		VERTEX.y-=.739*(1.-smoothstep(.0,1.,key));
	}else if(UV2.y>1.){
		// Displacement and tangent correction vanish at the luff.
		float u=clamp((VERTEX.x-UV2.x)/UV2.y,0.,1.);
		float strength=clamp(wind,.0,1.65);
		float phase=TIME*(2.4+strength*.7)-u*7.3+.55*VERTEX.y;
		VERTEX.z+=strength*u*(.185*sin(phase)+.039*sin(phase*2.1));
		VERTEX.y-=u*(.152*(1.-min(strength,1.))+.052*strength*sin(phase-.7));
		NORMAL.x+=strength*u*NORMAL.z*.53*cos(phase);
	}else if(UV2.y< -1000.5){
		float along=clamp(UV2.x,.0,1.);
		float ripple=3.97*TIME+loc.x*1.751-along*6.37;
		float push=clamp(wind,.0,1.36);
		VERTEX.x+=along*along*(.096+.041*sin(ripple));
		VERTEX.z+=along*heading.y*.71+along*push*(.26*sin(ripple)+.13*sin(1.6*ripple));
		VERTEX.y+=along*(.16*sin(.831*ripple)*push-.39*(1.-min(push,1.)));
		NORMAL.x+=NORMAL.z*along*push*.641*cos(ripple);
	}else if(UV2.y< -499.5 && UV2.y> -500.5){
		// Only stems rooted in the east-bank beds carry this mark. UV2.x
		// is the height of the furrow, so roots stay put as the ears bend.
		float rise=max(0.,VERTEX.y-UV2.x);
		float phase=TIME*2.57-dot(heading,VERTEX.xz)*.914;
		float pressure=crop_motion*clamp(wind,0.,1.4)*(.089+.049*sin(phase)+.028*sin(1.76*phase+1.414*VERTEX.z));
		VERTEX.xz+=heading*(pressure*rise*rise);
		VERTEX.y-=.667*pressure*pressure*rise*rise*rise;
		NORMAL.y-=2.*rise*pressure*dot(heading,NORMAL.xz);
	}else if(UV2.y< -8.){
		// Powered pumps have a small pulse. At rest all three pointers sit
		// against the zero mark, regardless of the angle of the dial.
		vec2 hinge=vec2(UV2.x,-10.-UV2.y);
		float line_id=round((VERTEX.z+2.85)/3.47);
		float zero=2.179-.78+.45*line_id;
		float angle=mix(zero,.018*sin(8.7*TIME+line_id)+.007*sin(15.4*TIME),grid);
		float c=cos(angle),s=sin(angle);
		mat2 pulse=mat2(vec2(c,s),vec2(-s,c));
		VERTEX.xy=hinge+pulse*(VERTEX.xy-hinge);
		NORMAL.xy=pulse*NORMAL.xy;
	}else if(UV2.y< -1.){
		float angle=UV2.y> -2.5?bell_swing.x:bell_swing.y;
		float c=cos(angle),s=sin(angle);
		vec2 hinge=vec2(0.,UV2.x);
		mat2 swing=mat2(vec2(c,s),vec2(-s,c));
		VERTEX.xy=hinge+swing*(VERTEX.xy-hinge);
		NORMAL.xy=swing*NORMAL.xy;
	}else if (abs(UV2.y)>.4 && abs(UV2.y)<.6 && abs(odometer)>0.0001){
		float radius=abs(UV2.y);
		vec2 pivot=vec2(UV2.x,UV2.y>0.?radius+.0725:.468);
		float angle=-odometer/radius;
		float c=cos(angle),s=sin(angle);
		mat2 spin=mat2(vec2(c,s),vec2(-s,c));
		VERTEX.xy=pivot+spin*(VERTEX.xy-pivot);
		NORMAL.xy=spin*NORMAL.xy;
	}
	// Axle travel is applied after the hub has rotated in its own frame.
	if(UV2.y<-.40 && UV2.y>-.60){
		vec3 dy=VERTEX.z<0.?tyre_left:tyre_right;
		VERTEX.y+=UV2.x< -1.2?dy.x:(UV2.x<.0?dy.y:dy.z);
	}
	wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	if (COLOR.a<.06 && UV2.y> -499.5){
		float bend=pow(clamp(VERTEX.y*.09,0.,1.),2.0);
		vec3 center=MODEL_MATRIX[3].xyz;
		VERTEX.xz+=heading*wind*bend*(.094+.044*sin(TIME*1.56+center.x*.061+center.z*.034)+.019*sin(TIME*3.41+VERTEX.y*1.26));
	}
	wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}

float hash(vec2 p){
	vec3 p3=fract(p.xyx*vec3(0.1031,0.1030,0.0973));
	p3+=dot(p3,p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}

float rebate(vec2 p,float width){
	vec2 size=max(fwidth(p),vec2(0.001));
	vec2 edge=abs(fract(p)-0.5);
	vec2 q=smoothstep(vec2(0.5-width)-size*0.5,vec2(0.5-width)+size*0.5,edge);
	return max(q.x,q.y)*(1.0-smoothstep(0.23,1.1,length(size)));
}

void fragment(){
#ifdef FIELD_ASSEMBLY
	if(below_ground>.5)discard;
	if(assembly_y<990.){
		float edge=wp.y+.084*sin(wp.x*1.53)+.08*sin(wp.z*1.47);
		if(edge>assembly_y+.0073)discard;
	}
	if(abs(restoring.y)>.0001){
		float row=wp.x+.141*wp.y+.119*sin(wp.z*.71);
		if((row-restoring.x)*restoring.y>.0)discard;
	}
#endif
	float mat=COLOR.a;
	vec3 axis=abs(local_normal);
	vec2 uv=(axis.y>0.67?loc.xz:vec2(axis.x>axis.z?loc.z:loc.x,loc.y));
	vec2 plane=(abs(wn.y)>0.65?wp.xz:vec2(abs(wn.x)>abs(wn.z)?wp.z:wp.x,wp.y));
	vec3 base=pow(clamp(COLOR.rgb,vec3(0.001),vec3(1.2)),vec3(2.12));
	vec3 detail=texture(grit,uv*0.243).rgb;
	vec3 stain=texture(grit,uv*vec2(0.056,0.061)).rgb;
	vec3 minute=texture(grit,uv*vec2(1.87,1.37)).rgb;
	float near=1.0-smoothstep(34.0,105.0,length(VERTEX));
	float grime=0.62*stain.r+0.38*detail.g;
	float distance_base=smoothstep(-0.09,1.47,wp.y+0.31*detail.r);
	float cap=smoothstep(0.16,0.85,wn.y+snow*0.34+(grime-0.5)*0.74);
	float snow_grain=texture(grit,plane*0.073).b;
	float cover=smoothstep(0.15,1.015,snow*(1.24-snow_grain*0.61)+(detail.r-0.46)*0.33)*cap;
	float metal=0.025;
	float rough=0.81;
	float relief=(minute.b-0.5)*0.0025;
	float coat=0.0;
	vec3 emit=vec3(0.);
	float edgeLight=pow(1.0-clamp(abs(dot(NORMAL,VIEW)),0.0,1.0),3.0);
	float oxidation=clamp(0.65*stain.g+0.22*detail.r+0.13*minute.b+patina*0.122,0.,1.);
	float runoff=texture(grit,uv*vec2(0.42,0.021)).g;
	float footprint=max(length(dFdx(uv)),length(dFdy(uv)));
	float textile=0.;
	float spec=.354;

	if(mat<0.06){
		cover*=smoothstep(0.38,0.79,stain.g*0.64+detail.b*0.36)*0.94;
		base*=0.63+0.62*stain.g;
	} else if(abs(mat-0.12)<0.016){
		cover=max(cover,0.83);
		rough=0.94;
	} else if(abs(mat-0.50)<0.019 && axis.y<0.7){
		// Brick bond with recessed joints, long water stains and pale mortar.
		vec2 brick=uv*vec2(2.84,6.94);
		brick.x+=mod(floor(brick.y),2.0)*0.5;
		float variation=hash(floor(brick));
		float mortar=rebate(brick+0.014*(minute.gb-0.5),0.039);
		float fine=1.-smoothstep(0.43,1.25,length(fwidth(brick)));
		base*=mix(0.91,0.66+0.53*variation,fine);
		base=mix(base,vec3(0.157,0.148,0.133)*(0.66+detail.r*0.41),mortar*0.83);
		base*=1.-smoothstep(0.51,0.91,runoff)*0.22;
		relief+=(variation*0.007-mortar*0.013)*fine+(detail.g-0.41)*0.013;
		rough=0.92;
	} else if(abs(mat-0.77)<0.014){
		// Anisotropic fibres. Geometry supplies the seams and board ends.
		vec2 grain_uv=uv*vec2(0.26,3.58);
		grain_uv.y+=0.32*stain.b+0.21*detail.g;
		float wood=texture(grit,grain_uv).g;
		float ring=.5+.5*sin(uv.y*151.+wood*7.4+detail.r*6.7);
		float fibre=(.84*wood+.16*ring)*near+(1.-near)*.5;
		float grain=texture(grit,uv*vec2(.731,12.1)).r;
		float rubbed=smoothstep(.477,.91,.39*stain.g+.45*grain+.16*minute.b);
		base*=.707+.421*fibre+.082*detail.b+.103*(grain-.5);
		base=mix(base,vec3(dot(base,vec3(.299,.568,.133))),.099);
		base*=vec3(.881,.91,.932)+.104*rubbed;
		base=mix(base,vec3(0.144,0.119,0.092),smoothstep(0.68,0.87,runoff)*0.36);
		rough=.741+.137*wood-.091*rubbed;
		spec=.267;
		relief*=.373;
		relief+=(fibre-.5)*.0023+(grain-.5)*.00057;
	} else if(abs(mat-0.56)<0.014 || abs(mat-0.95)<0.014){
		bool copper=mat<0.6;
		float streak=texture(grit,uv*vec2(0.32,12.6)).g;
		base*=.803+streak*.256;
		base=mix(base,copper?vec3(0.069,0.125,0.11):vec3(0.126,0.132,0.15),smoothstep(0.66,0.80,oxidation)*0.45);
		float wear=smoothstep(.45,.751,oxidation);
		metal=(copper?.731:.642)-wear*.179;
		rough=.341+.19*streak+.121*wear;
		spec=.329;
		relief*=.226;
		relief+=(streak-.5)*.00058;
		cover*=0.62;
	} else if(abs(mat-0.35)<0.017){
		// Vitreous coach enamel. Keep paint legible down to platform level.
		float chip=smoothstep(0.68,0.80,oxidation+minute.b*0.08);
		base=mix(base,vec3(0.195,0.088,0.047),chip*0.63);
		metal=.137+.17*chip;
		rough=.356+.204*detail.g+chip*.227;
		coat=.149;
		spec=.28;
		relief*=.29;
		relief+=.00063*detail.g-chip*.00204;
		cover*=0.85;
	} else if(abs(mat-.81)<.011&&protected_surface>.5){
		// Seat moquette and curtains. Suppress the smaller weave as soon
		// as it would alias, retaining the larger direction of the nap.
		float fine=1.-smoothstep(.00055,.0017,footprint);
		float broad=1.-smoothstep(.00164,.0043,footprint);
		float pile=texture(grit,uv*vec2(6.3,14.46)).g-.5;
		float cord=cos(uv.x*1278.+.28*sin(uv.y*897.));
		float weave=sin(uv.x*2147.+uv.y*2338.+pile*1.2);
		float fuzz=.11*cord*broad+.094*weave*fine+.289*pile;
		base=mix(base,vec3(dot(base,vec3(.27,.59,.14))),.089);
		base*=.958+fuzz+.162*(detail.g-.5);
		rough=.861+.077*pile;
		spec=.173;
		metal=.0;
		textile=1.;
		relief=.00047*fuzz+.00028*(minute.b-.5);
	} else if(abs(mat-0.90)<0.025 || abs(mat-0.40)<0.019 || abs(mat-0.83)<0.013){
		float rust=smoothstep(0.59,0.79,oxidation);
		base=mix(base,vec3(0.147,0.061,0.028),rust*0.63);
		rough=clamp(0.35+detail.b*0.34+0.12*rust,0.31,0.88);
		metal=0.43-0.31*rust;
		relief+=(detail.g-0.5)*0.0043+rust*0.004;
		if(abs(mat-0.40)<0.019){
			float pleat=uv.x*3.1;
			float ridge=(1.0-smoothstep(0.024,0.068,abs(fract(pleat)-0.5)))*(1.-smoothstep(0.1,0.67,fwidth(pleat)));
			base*=1.-0.23*ridge;
			relief+=0.014*ridge;
		}
	} else if(abs(mat-0.70)<0.018 || abs(mat-0.60)<0.018 || abs(mat-0.2)<0.018 || abs(mat-0.3)<0.016 || abs(mat-0.26)<0.015){
		bool panel=abs(mat-0.30)<0.016||abs(mat-0.26)<0.015;
		rough=panel?.298+detail.r*.149:.391;
		metal=panel?.29:.086;
		coat=panel?.164:.084;
		spec=panel?.286:.219;
		float lamp=abs(mat-.6)<.018?grid*2.183:.0;
		float fire=abs(mat-0.2)<0.018?heat*(1.74+0.16*sin(TIME*6.3+wp.y*7.0)):0.0;
		vec2 room=vec2(floor(uv.x*0.38),floor((uv.y+0.17)*0.341));
		float lives=hash(room+floor(wp.xz*0.016));
		float blinds=smoothstep(0.10,0.85,texture(grit,uv*vec2(1.23,0.056)).g);
		float light=abs(mat-.70)<.018?(.027+heat*.212+grid*.455)*(.488+.962*lives):.0;
		float scatter=.69+.219*blinds+.139*detail.g;
		emit=base*(light*scatter+lamp+fire)*(.617+dark*1.394);
		if(old_town){
			float reveal=clamp(powered*1.19-.19*lives,.0,1.);
			float cloth=smoothstep(.341,.671,blinds)*smoothstep(.331,.687,stain.r);
			float shutter=smoothstep(.56,.79,detail.r*.26+stain.g*.47+runoff*.27);
			float pulse=sin(TIME*10.943+wp.z*1.11)*.06+sin(TIME*4.979+wp.z*.41)*.051;
			if(abs(mat-.70)<.018){
				emit*=mix(vec3(1.),vec3(1.063,.647,.362),.621*lives+.21*cloth);
				emit*=1.197-.39*cloth-.43*shutter;
			}
			if(fire>.02)emit*=1.381+pulse*1.59;
			if(lamp>.01)emit*=1.08+.03*pulse;
			emit*=reveal;
		}
		vec3 view_world=normalize(mat3(INV_VIEW_MATRIX)*VIEW);
		vec3 ray=reflect(-view_world,normalize(wn));
		vec3 ref=mix(vec3(0.029,0.042,0.054),vec3(0.19,0.296,0.378),smoothstep(-0.12,0.56,ray.y+0.12*stain.b));
		ref*=mix(1.0,0.21,dark);
		base=(panel?.36*base:vec3(.017,.026,.041))+ref*(.323+.627*edgeLight)+emit*.037;
		cover*=0.08;
		relief=0.;
	} else if(mat>0.97){
		float lime=smoothstep(0.51,0.83,detail.r*0.61+minute.b*0.39);
		base*=0.90+0.14*stain.b+0.092*lime;
		base*=1.-0.24*smoothstep(0.63,0.89,runoff);
		relief+=(minute.g-0.5)*0.0046+0.006*lime;
	}
	float patina_noise=0.61+0.37*stain.b+0.24*detail.r+0.13*minute.b;
	base*=patina_noise*(0.69+0.31*distance_base);
	base*=1.036-smoothstep(0.45,0.90,stain.r*0.61+runoff*0.39)*0.23;
	float powder=clamp(0.24*detail.b+0.53*stain.g+0.23*minute.r,0.,1.);
	vec3 frost=mix(vec3(0.314,0.395,0.469),vec3(0.851,0.928,0.991),powder);
	frost*=1.0-0.135*(1.-distance_base);
	cover*=1.-protected_surface;
	// Contact frost takes the sky colour. Do not put enamel or polished
	// metal highlights through a snow cap.
	float windward=texture(grit,plane*vec2(.067,.174)+stain.r*.04).r;
	frost*=.926+.096*windward;
	if(old_town && protected_surface<.5){
		// Back-of-factory walls stain from roof to plinth. Maintain the
		// painted coach finish and the difference between clay, steel and timber.
		float up=clamp(wn.y,.0,1.);
		float flank=1.-smoothstep(.41,.92,abs(wn.y));
		float streaks=smoothstep(.437,.793,.626*runoff+.206*detail.r+.168*minute.r);
		float fall=smoothstep(.34,.652,.513*stain.g+.192*stain.r+.295*runoff);
		float ground=1.-smoothstep(.031,.67,wp.y-.39*detail.r);
		float exposed=smoothstep(.34,.717,.73*windward+.27*stain.r);
		bool glass=(abs(mat-.70)<.018 || abs(mat-.30)<.016 || abs(mat-.26)<.015);
		bool fixture=abs(mat-.60)<.018 || abs(mat-.2)<.018;
		bool iron=abs(mat-.90)<.024 || abs(mat-.40)<.019 || abs(mat-.80)<.016 || abs(mat-.35)<.017;
		if(!fixture && !glass && abs(mat-.12)>.016){
			base*=1.-.237*ground;
			float damp=flank*fall*streaks;
			float dry=clamp(.18+.64*patina+.213*fall,.0,.913);
			base*=mix(vec3(1.),vec3(.437,.41,.393),(.641*damp+.279*fall*flank)*dry);
			rough=clamp(rough-.31*damp-.104*ground,.179,.91);
			if(iron){
				float oxidized=smoothstep(.599,.718,oxidation*.65+.18*runoff+.11*detail.g+.06*stain.r+patina*.058);
				float nick=smoothstep(.674,.781,minute.b*.511+detail.r*.351+stain.g*.138);
				base=mix(base,vec3(.124,.059,.032)*(.47+.861*detail.g),oxidized*.879);
				metal*=1.-oxidized*.78;
				base=mix(base,vec3(.317,.354,.36),nick*(1.-oxidized)*near*.372);
				rough=clamp(rough+.201*oxidized-.142*nick,.206,.91);
				spec=mix(spec,.287,oxidized);
				relief+=.0029*oxidized-.0018*nick;
			}
			// Snow can build in a wide, sheltering fold without leaving
			// a white checker-board over each individual plank.
			float shield=.319+.46*windward+.739*snow-.273*stain.r;
			float ridge=smoothstep(.377,.952,shield+.082*(detail.g-.51)) * smoothstep(.47,.919,up);
			float dust=mix(.971,.548,smoothstep(.0,.23,mat)*step(mat,.305));
			float divide=smoothstep(.03,.72,wp.y);
			cover=clamp(max(cover*.714,ridge*dust*(.126+.875*divide)),0.,1.);
			cover*=1.-.047*ground;
			frost=mix(frost,vec3(.466,.559,.654),.26);
		}else if(glass){
			float etched=smoothstep(.517,.704,.408*detail.g+.19*minute.r+.187*stain.b+.215*runoff);
			float fog=etched*smoothstep(.06,.912,snow)*flank;
			emit*=1.-.581*fog;
			base=mix(base,vec3(.217,.29,.348),.649*fog);
			rough=mix(rough,.681,fog);
			relief+=.0016*fog;
		}
	}
	ALBEDO=mix(base,frost,cover)*(1.-.24*dismantling);
	ROUGHNESS=mix(rough,.882,cover);
	SPECULAR=mix(spec,.147,cover);
	RIM=.076*textile;
	RIM_TINT=.641;
	METALLIC=metal*(1.0-cover);
	CLEARCOAT=coat*(1.-cover);
	CLEARCOAT_ROUGHNESS=.418;
	EMISSION=emit+vec3(0.49,0.34,0.145)*(focus_glow+selected)*(.113+edgeLight);
	if(raising>.001)EMISSION+=vec3(.206,.129,.067)*raising*exp(-abs(assembly_y-.128-wp.y)*4.24);
	float height=mix(relief,(minute.r-.5)*.0039+detail.g*.009+windward*.012,cover);
	vec3 dx=dFdx(VERTEX);
	vec3 dy=dFdy(VERTEX);
	vec3 rx=cross(dy,NORMAL);
	vec3 ry=cross(NORMAL,dx);
	float det=dot(dx,rx);
	vec3 slope=sign(det)*(dFdx(height)*rx+dFdy(height)*ry)/max(abs(det),0.0000001);
	NORMAL=normalize(NORMAL-slope*near*surface_detail/(1.+2.42*length(slope)));
}
