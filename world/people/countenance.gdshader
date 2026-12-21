shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// The sampled pigment is a relative albedo, not a colour-corrected photograph.
// Bind-space offsets in CUSTOM0 move along the skinned axes, in millimetres.
uniform sampler2D dermis : repeat_disable, filter_linear_mipmap_anisotropic;
uniform vec3 cheek_ref=vec3(.897,.718,.604);
uniform float age=.1;
uniform float hazel=.25;
uniform vec4 arch=vec4(14.,18.,12.,6.);
uniform float brow_end=53.;
uniform float mouth_height=-69.;
instance uniform vec2 eye_target : instance_index(1)=vec2(0.);
instance uniform vec3 expression : instance_index(2)=vec3(0.);
instance uniform vec3 up_axis : instance_index(3)=vec3(0.,1.,0.);
instance uniform vec3 side_axis : instance_index(4)=vec3(1.,0.,0.);
instance uniform float blink : instance_index(5)=0.;
instance uniform vec4 eyelids : instance_index(6)=vec4(0.);
instance uniform vec4 accents : instance_index(7)=vec4(0.);
instance uniform vec4 labial : instance_index(8)=vec4(0.);
instance uniform float wind_chill : instance_index(9)=0.;
varying vec3 pigment;
varying float region;
varying float motion;
varying float viewing;
varying vec2 local_mm;
varying vec4 face_mask;

float random_at(vec2 p) {
	vec3 a=fract(p.xyx*vec3(.1031,.11369,.13787));
	a+=dot(a,a.yzx+19.19);
	return fract((a.x+a.y)*a.z);
}

float velvet(vec2 p) {
	vec2 s=floor(p);
	vec2 t=fract(p);
	t=t*t*(3.-2.*t);
	return mix(mix(random_at(s),random_at(s+vec2(1.,0.)),t.x),
		mix(random_at(s+vec2(0.,1.)),random_at(s+vec2(1.)),t.x),t.y);
}

float band(float distance_mm,float sigma) {
	float v=distance_mm/sigma;
	return exp(-v*v);
}

void vertex(){
	region=floor(COLOR.a*16.);
	pigment=COLOR.rgb;
	local_mm=UV2;
	face_mask=CUSTOM1;
	float signed_x=UV2.x;
	float x=abs(signed_x);
	float y=UV2.y;
	float gate=CUSTOM1.x;
	float dir=clamp(signed_x*.062,-1.,1.);
	// Corneal UV2 stores radial coordinates. Infer its side from COLOR.
	float side=abs(region-3.)<.25?sign(COLOR.g-.5):sign(signed_x);
	float smile=expression.x*(.969+.044*dir)+labial.y*dir;
	float relax=.054+.056*smoothstep(.21,.68,age)-.042*max(0.,expression.y);
	float close=clamp(blink+eyelids.x*side,0.,1.);
	float track=clamp(relax+eyelids.y+eyelids.z*side+max(0.,-eye_target.y)*.073,.018,.5);
	motion=close+track*(1.-close);
	float down=CUSTOM0.x*motion;
	float brow_inner=1.-smoothstep(16.,43.,x);
	float brow_pitch=expression.y*2.71+accents.y*1.98*dir*(.73+.27*brow_inner);
	brow_pitch-=accents.x*(1.92*brow_inner-.31);
	float cheek=accents.z*CUSTOM1.z;
	float lip=(2.*CUSTOM1.y-1.)*labial.x;
	float rounding=labial.z*band(y-mouth_height,10.3)*band(x,21.)*gate;
	float breath=CUSTOM1.w*accents.w;
	float vertical=down+CUSTOM0.y*brow_pitch-6.98*CUSTOM0.z*expression.z+4.27*CUSTOM0.w*smile;
	vertical+=1.73*cheek-1.44*lip+.37*breath;
	if(abs(region-2.)<.25)vertical-=motion*CUSTOM1.z*4.7;
	float lateral=(2.67*CUSTOM0.w*smile-CUSTOM0.y*(.63*expression.y+1.67*accents.x*brow_inner))*dir;
	lateral+=.48*cheek*dir-2.42*rounding*dir+.77*side*breath;
	vec3 ahead=normalize(cross(up_axis,side_axis));
	float arc=.081*abs(down)-.73*CUSTOM0.z*expression.z+.72*cheek+.21*breath;
	arc+=2.32*rounding-.62*abs(lip)-.21*CUSTOM0.y*accents.x;
	if(abs(region-4.)<.25){
		float throat=band(UV.x,.029)*band(UV.y-.147,.029);
		arc+=1.53*labial.w*throat;
		vertical+=2.71*labial.w*throat;
	}
	VERTEX+=.001*(up_axis*vertical+side_axis*lateral+ahead*arc);
	viewing=length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz);
}

void fragment(){
	int k=int(region+.5);
	vec3 n=normalize(NORMAL);
	vec3 albedo=pow(max(pigment,vec3(.001)),vec3(2.14));
	vec3 glow=vec3(0.);
	float spec=.22;
	float rough=.62;
	float occlusion=1.;
	float height_m=0.;
	float scatter=0.;
	float near_mask=1.-smoothstep(2.8,8.,viewing);
	if(k==0){
		vec2 at=local_mm;
		float x=abs(at.x);
		float y=at.y;
		float pixel=length(fwidth(at));
		vec3 relative=texture(dermis,UV).rgb/cheek_ref;
		vec3 texel=clamp(relative,vec3(.18),vec3(1.37));
		float child=smoothstep(.04,.82,-age);
		float senior=smoothstep(.23,.88,age);
		float nose=band(x,17.)*band(y+37.,18.);
		float cheek=band(x-41.,18.)*band(y+27.,15.);
		float lip=band(x,19.)*band(y-mouth_height,8.7);
		float eyelid=band(x-31.,15.)*band(y,8.);
		float crow=band(x-48.,9.)*band(y+1.,9.);
		float crease=band(x-31.,14.)*band(y+10.9-.011*(x-30.)*(x-30.),.73+pixel*.25);
		float smile=band(x-26.-.28*(-y-63.),1.47+pixel*.14)*band(y+65.,16.);
		float soft=1.-smoothstep(.37,1.08,pixel);
		float forehead=band(y-34.,14.)*band(x,45.)*face_mask.x;
		float bridge=band(x,11.4)*band(y-8.,14.)*face_mask.x;
		float chin=band(x,19.)*band(y-mouth_height+22.,11.)*face_mask.x;
		float pores=velvet(UV*vec2(519.,977.))-.5;
		float hue=velvet(UV*vec2(76.,144.))-.5;
		float mottle=velvet(UV*vec2(196.,367.));
		float pin=soft*smoothstep(.826,.93,mottle)*band(x-27.,33.)*band(y+26.,13.);
		// Low colour frequencies survive the medium view while pores and
		// small broken veins disappear gradually with the optical footprint.
		float depth=1.958-.419*child;
		// Soft undergrowth at the roots fills the spaces between individual
		// fibres. Its height and arc are fitted per resident to the strands.
		float u=clamp((x/brow_end-.2426)*1.3203,0.,1.);
		float inner=mix(arch.x,arch.y,1.-pow(1.-min(u/.636,1.),1.73));
		float arch_y=mix(inner,arch.z,pow(max(0.,u-.636)/.364,1.85));
		float span=arch.w*(1.-.24*u)*(1.-smoothstep(.68,1.09,u)*.94)*(.7+.3*smoothstep(-.018,.133,u));
		float edge=smoothstep(.221,.307,x/brow_end)*(1.-smoothstep(.906,1.,x/brow_end));
		float root=band(y-arch_y-.07*span+pores*.19,max(.41,span*.49))*edge;
		float strands=velvet(vec2(2.3*x-1.9*y,.3*y));
		float density=root*(.684+.246*strands*soft)*(1.-.37*senior-.18*child);
		albedo*=pow(texel,vec3(depth));
		albedo=mix(albedo,vec3(.026,.015,.011),density);
		// The tiny changes of hue are attached to the UV chart and therefore
		// never swim as the mesh turns under a stationary lamp.
		float pore=soft*(.91-.36*child)*(.89+.29*nose+.21*cheek);
		float pits=smoothstep(.60,.95,velvet(UV*vec2(754.,1421.)+vec2(4.34)))*pore;
		albedo*=1.+hue*vec3(.043,.096,.087)+pores*.113*pore;
		albedo*=1.-pin*vec3(.17,.32,.35)-pits*.047;
		albedo*=1.-eyelid*vec3(.078,.103,.129)-lip*vec3(.012,.134,.093);
		float smile_fold=smile*(.033+.145*senior+.14*max(0.,expression.x));
		float orbital=band(x-31.,14.1)*band(y-7.74+.013*(x-31.)*(x-31.),.76+pixel*.33);
		float eye_fold=crease*(.076+.18*senior+.154*eyelids.y)+orbital*(.107+.084*senior)*(1.-.67*motion);
		albedo*=1.-eye_fold-smile_fold;
		albedo*=1.+(cheek+.62*nose)*vec3(.039,-.047,-.039);
		float exposed=clamp(wind_chill*(cheek+.89*nose+.27*chin),.0,.89);
		albedo*=1.+exposed*vec3(.109,-.086,-.067);
		albedo*=1.-lip*wind_chill*vec3(.044,.054,.007);
		float fan_angle=atan(y+1.5,x-41.+.00001);
		float wrinkles=.5+.5*cos(24.*fan_angle+.084*x+2.2*hue);
		float fan=crow*(.38*senior+.47*senior*accents.z+.28*eyelids.y)*soft*pow(wrinkles,4.);
		float furrow=bridge*band(x-4.7-.117*(y-8.),.846+.22*pixel)*accents.x;
		float ridge=pow(.5+.5*cos(.897*y+.0018*x*x+.45*mottle),5.);
		float lines=forehead*(.34*senior+.34*max(.0,expression.y)+.125*accents.x)*ridge;
		float lip_fine=lip*soft*sin(3.93*at.x+.06*y+2.47*hue);
		albedo*=1.-fan*.24-lines*.21-furrow*.18+lip_fine*.028;
		float water=band(y-mouth_height+4.5,2.16)*band(x,12.)*face_mask.x;
		// Broken, wider highlights along the nose, lower lip and brow ridge.
		rough=clamp(.607+.119*pores*pore-.108*nose-.123*lip+.039*senior-.045*forehead-.046*cheek-.065*water+.076*hue,.322,.81);
		spec=.229+.042*nose+.101*lip+.053*water-.041*root;
		float detail=dot(texel,vec3(.304,.582,.114));
		height_m=.000427*(detail-1.)+.000057*pores*pore-.000065*pits;
		height_m+=.000019*lip_fine-.000179*(fan+.83*lines+furrow);
		height_m-=.00058*eye_fold+.00083*smile_fold;
		float fine_fuzz=pow(clamp(1.-dot(n,VIEW),.0,1.),3.)*(.19+.5*cheek+.19*chin);
		glow=albedo*(vec3(.017,.0078,.005)+.034*fine_fuzz);
		scatter=(.203+.045*child+.057*cheek+.052*nose-.079*lip)*(1.-.8*density);
	} else if(k==4){
		// Neck UV: geodesic metres around the neck and below the eyes.
		float pore=velvet(UV*907.)-.5;
		float grain=velvet(UV*209.)-.5;
		float tendon=band(abs(UV.x)-.075+(UV.y-.11)*.34,.013);
		float fold=band(UV.y-.154-.106*abs(UV.x)+.00041*grain,.00113)*band(UV.x,.06);
		float rim=smoothstep(.128,.187,UV.y);
		albedo*=vec3(.97,.99,1.)*(.977+.127*grain+.067*pore-.088*fold+.018*tendon);
		rough=.647+.08*grain;
		occlusion=.912-.232*rim;
		height_m=.000042*pore+.00004*grain-.000091*fold;
		scatter=.183;
	} else if(k==3){
		// UV = millimetres about the pupil. UV2 = geodesic distance to the
		// tear line and height under the upper lid. Eyeballs have curved
		// geometry so they hold their profile under oblique lighting.
		float side=sign(pigment.g-.5);
		vec2 gaze=UV-eye_target+vec2(.224*side,0.);
		float radius=length(gaze);
		float pixel=clamp(fwidth(radius),.059,1.33);
		float rim=local_mm.x;
		float upper=local_mm.y;
		float ducts=smoothstep(7.8,13.6,abs(UV.x));
		float vessels=band(abs(UV.x)-10.,3.)*band(sin(.74*UV.x+.55*UV.y+.67*velvet(UV*.83)),.11+pixel*.24);
		vec3 white=mix(vec3(.339,.317,.287),vec3(.356,.212,.176),ducts);
		white*=1.-vec3(.01,.118,.13)*vessels;
		float a=atan(gaze.y,gaze.x+.0001);
		float spokes=sin(29.*a+.66*radius)*.113+cos(52.*a-1.1*radius)*.097;
		spokes+=.176*(velvet(vec2(a*16.,.47*radius))-.5);
		spokes*=1.-smoothstep(.41,1.07,pixel);
		float amber=band(radius-3.3,.87);
		vec3 iris=mix(vec3(.052,.024,.011),vec3(.11,.062,.022),hazel);
		iris*=.91+spokes+.25*amber-.055*gaze.y;
		iris=mix(iris,vec3(.013,.008,.006),smoothstep(4.16-.44*pixel,5.03+.21*pixel,radius));
		float dilation=eyelids.w;
		iris=mix(vec3(.0033,.0022,.0021),iris,smoothstep(2.17+dilation-.41*pixel,2.504+dilation+.47*pixel,radius));
		albedo=mix(iris,white,smoothstep(5.03-.51*pixel,5.48+.51*pixel,radius));
		float lid=(1.-.541*smoothstep(-.19,1.,upper))*(1.-.47*smoothstep(.75,1.,rim));
		albedo*=lid*(1.-motion*.84);
		vec2 p=gaze-vec2(1.64,1.87);
		float key=band(length(p*vec2(.78,1.16)),.603+.29*pixel)*(.742/(1.+pixel*.59));
		float fill=band(length(gaze-vec2(-2.02,.97)),.263+.232*pixel)*.251;
		float meniscus=band(rim-.917,.071)*smoothstep(.17,.84,-upper)*.113;
		float window=band(gaze.x+1.1,2.3)*band(gaze.y-2.3,.95)*.062;
		glow=(vec3(1.18,1.07,.862)*key+vec3(.68,.79,.91)*fill+vec3(meniscus)+vec3(.73,.85,1.)*window)*(1.-motion)*near_mask;
		glow+=albedo*.064;
		rough=.219;
		spec=.162;
	} else if(k==2){
		rough=.78;
		spec=.116;
	} else if(k==6){
		rough=.39;
		spec=.286;
	} else if(k==1){
		rough=.69;
		spec=.083;
		occlusion=.59;
		glow=vec3(.013,.0025,.0024)*(1.+.62*expression.z);
	} else if(k==5){
		// The recessed incisors live under a moving upper lip. Recover a
		// soft reflected component from the cheek rather than leaving
		// olive rectangles every time the speaker turns from the window.
		float access=smoothstep(.062,.78,expression.z+.095*max(.0,expression.x));
		float facing=clamp(dot(n,VIEW),.0,1.);
		albedo*=vec3(.764,.798,.885)*(.82+.18*access);
		occlusion=mix(.603,.788,access);
		rough=.437;
		spec=.162;
		glow=vec3(.031,.027,.023)*(.47+.84*access)*(.53+.47*facing);
	}
	// A surface gradient in view space. The displaced normal follows the
	// moving head and the relief fades before it loses pixel coverage.
	vec3 dx=dFdx(VERTEX);
	vec3 dy=dFdy(VERTEX);
	vec3 rt=cross(dy,n);
	float jac=dot(dx,rt);
	vec3 slope=(rt*dFdx(height_m)+cross(n,dx)*dFdy(height_m))*sign(jac)/max(abs(jac),1.5e-8);
	if(k==0||k==4)n=normalize(n-near_mask*slope/(1.+length(slope)*4.47));
	NORMAL=n;
	SSS_STRENGTH=clamp(scatter*near_mask,.0,.42);
	ALBEDO=max(vec3(.0005),albedo);
	ROUGHNESS=rough;
	SPECULAR=spec;
	AO=occlusion;
	EMISSION=glow;
}
