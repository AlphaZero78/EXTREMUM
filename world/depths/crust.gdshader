shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D grit : repeat_enable, filter_linear_mipmap_anisotropic;
uniform bool township = false;
uniform float beat = 0.;
varying vec3 place;
varying vec3 axis;
varying vec3 face;
varying vec3 local;
varying vec3 flat_pos;
varying flat float street;

float hash(vec2 p) {
	vec3 p3=fract(p.xyx*vec3(0.1271,0.113,0.1379));
	p3+=dot(p3,p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}

void vertex() {
	local=VERTEX;
	place=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	face=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	axis=abs(NORMAL);
	flat_pos=MODEL_MATRIX[3].xyz;
	street=hash(flat_pos.xz+vec2(2.,5.1)+flat_pos.y*.48);
}

float box_filter(vec2 p,vec2 half_w,vec2 footprint) {
	vec2 delta=abs(fract(p)-.5);
	vec2 t=smoothstep(half_w-footprint,half_w+footprint,delta);
	return (1.-t.x)*(1.-t.y);
}

vec3 stone_uv(vec3 p,vec3 w) {
	vec3 q=texture(grit,p.yz).rgb*w.x;
	q+=texture(grit,p.xz).rgb*w.y;
	q+=texture(grit,p.xy).rgb*w.z;
	return q;
}

void fragment() {
	float m=COLOR.a;
	float depth=length(VERTEX);
	vec2 uv=axis.y>.66 ? local.xz:vec2(axis.x>axis.z ? local.z:local.x,local.y);
	vec3 base=pow(max(vec3(.002),COLOR.rgb),vec3(2.1));
	vec3 medium=texture(grit,uv*.168).rgb;
	vec3 grain=texture(grit,uv*vec2(.868,1.81)).rgb;
	vec3 stain=texture(grit,uv*vec2(.08,.029)).rgb;
	vec3 flow=texture(grit,uv*vec2(.433,.013)).rgb;
	float detail=1.-smoothstep(16.,township ? 268.:91.,depth);
	float wet=smoothstep(.399,.72,stain.g*.5+flow.b*.41+medium.y*.24);
	float relief=0.;
	float metal=.17;
	float rough=.64;
	float bright=0.;
	float specular=.38;
	vec3 light=vec3(.0);
	float occlusion=1.;
	float launch=clamp(beat/10.98,0.,1.);
	float radial=length(place.xz-vec2(0.,-185.));
	float power=smoothstep(.11,.45,beat);
	float coolant=1.-smoothstep(50.,220.,radial);
	float cave_blue=0.;
	if (m>.97) {
		vec3 norm=pow(abs(face),vec3(3.));
		norm/=dot(norm,vec3(1.));
		float sc=township ? .26:1.;
		vec3 g=stone_uv(place*.029*sc,norm);
		vec3 a=stone_uv(place*.103*sc+vec3(.063,.005,.162)*g.r,norm);
		vec3 b=stone_uv(place*.522*sc+vec3(.059,.026,.017)*a.r,norm);
		vec3 f=stone_uv(place*1.65*sc,norm);
		float strata=place.y*.26*sc+place.x*.029*sc+place.z*.013*sc+1.82*g.g+.34*a.r;
		float crust=smoothstep(.29,.71,g.r*.29+a.r*.48+.33*b.g);
		float ledge=smoothstep(.14,.42,abs(fract(strata)-.5));
		float fracture=1.-smoothstep(.004,.034,abs(b.r*.38+g.g*.07+a.r*.55-.496));
		float relief_scale=1./sc;
		rough=.521+.213*f.g+.14*crust-.381*wet;
		metal=.047;
		base*=mix(vec3(.139,.158,.19),vec3(1.12,.951,.874),crust);
		base*=(.628+.34*b.r+.41*f.g)*(.69+.321*ledge)*(1.-.384*fracture);
		relief=relief_scale*(.12*a.g+.071*b.r+.018*f.r+.024*ledge-.018*fracture);
		relief*=.28+.72*detail;
		specular=.263+.255*wet;
		cave_blue=smoothstep(48.,179.,place.y);
		occlusion=.733+.291*crust;
	} else if(m>.76) {
		// Damp iron, chipped furnace paint and dark run-off under plate seams.
		vec2 plate=uv*vec2(.55556,.28351);
		vec2 deriv=clamp(.551*fwidth(plate),vec2(.001),vec2(.469));
		float seam=(1.-box_filter(plate,vec2(.495,.498),deriv))*(1.-smoothstep(.036,.236,length(deriv)));
		float oxidized=smoothstep(.562,.814,.422*stain.b+.181*medium.r+.269*flow.y+.253*grain.g);
		float rim=pow(1.-clamp(abs(dot(VIEW,NORMAL)),0.,1.),3.1);
		base*=.632+.35*medium.b+.248*grain.y+.204*flow.b;
		base=mix(base,vec3(.187,.076,.029),oxidized*.389);
		base*=1.-.383*seam;
		metal=m>.871?.628:.252;
		rough=.325+.236*oxidized+.124*grain.r-.13*wet;
		rough+=.102*(1.-detail);
		relief=detail*(.005*grain.b+.0022*medium.g+.009*oxidized-.008*seam);
		specular=.412;
		light+=rim*(.28+.722*medium.r)*vec3(.023,.041,.059);
	} else if(m>.63) {
		vec2 grid=uv*vec2(6.,3.);
		vec2 aa=clamp(fwidth(grid)*.51,vec2(.007),vec2(.42));
		float hole=box_filter(grid,vec2(.437,.414),aa);
		base*=.18+.87*(1.-hole);
		metal=.651;
		rough=.489;
		relief=.009*(1.-hole);
	} else if (m>.49) {
		vec2 brick=uv*vec2(.691,1.642);
		brick.x+=mod(floor(brick.y),2.)*.49;
		vec2 dd=clamp(fwidth(brick)*.51,vec2(.007),vec2(.46));
		float block=box_filter(brick,vec2(.488,.475),dd);
		base*=.65+.18*flow.g+.219*hash(floor(brick))+.227*medium.g+.274*grain.r;
		base*=mix(.561,1.,block);
		relief=detail*(.014*block+.005*medium.r+.003*grain.r);
		metal=.034;
		rough=.793;
	} else if (m>.39) {
		float stripe=sin(uv.x*14.+uv.y*10.99);
		float yellow=smoothstep(-.26,.26,stripe);
		base*=mix(vec3(.082,.126,.196),vec3(1.),yellow);
		base*=.48+grain.b;
		relief=detail*(.004*grain.g+.003*medium.b);
		rough=.49;
	} else if (m>.319) {
		// Each apartment has a reveal, a lintel, two sashes and a partly
		// drawn blind. Screen derivatives retain the light of far windows.
		vec2 grid=uv/vec2(3.,3.3);
		vec2 dd=clamp(fwidth(grid)*.493,vec2(.005),vec2(.63));
		vec2 origin=floor(grid)+floor(street*51.45)+step(.5,axis.x)*77.;
		vec2 inner=fract(grid)-.5;
		float sill=box_filter(grid,vec2(.342,.349),dd);
		float trim=box_filter(grid,vec2(.304,.309),dd);
		float window=box_filter(grid,vec2(.266,.273),dd);
		float blind=hash(origin+32.84);
		float shade=smoothstep(-.194,.683,blind*.82-inner.y);
		float bar=1.-smoothstep(.019-dd.x,.023+dd.x,abs(inner.x));
		float top=1.-smoothstep(.014-dd.y,.02+dd.y,abs(inner.y-.108));
		float haze=smoothstep(.051,.31,length(dd));
		float panes=mix((1.-.745*bar)*(1.-.709*top),.838,haze);
		base*=.44+.302*medium.r+.22*grain.b+.278*flow.b;
		base*=.919+.21*sill-.87*trim;
		float room=hash(origin);
		float home=float(room>.374+.204*street);
		float cluster=.19+.779*hash(vec2(floor(grid.y)+9.,floor(street*49.)));
		float ribbon=(278.-flat_pos.z)*.000621+flat_pos.x*.000606;
		float switch_on=.041+.728*ribbon+.184*street+.117*cluster+.053*room;
		float hot=smoothstep(switch_on-.008,switch_on+.016,launch);
		hot=max(hot,.601*float(room>.927));
		float evening=mix(.103,1.249,hash(origin+12.5));
		hot*=home*(.254+.738*cluster)*evening;
		hot*=mix(1.21,.447,smoothstep(361.,909.,depth));
		vec3 candle=mix(vec3(2.719,.396,.054),vec3(1.946,1.391,.547),blind);
		if(room>.911) candle=vec3(.418,.789,.968);
		if(room>.967) candle=vec3(1.953,.366,.07);
		light+=hot*candle*(window*panes*(.246+.754*shade)+.093*trim+.043*sill);
		light+=.018*window*vec3(.376,.597,.833);
		light+=hot*vec3(.151,.056,.009)*(1.-smoothstep(.127,.611,abs(inner.y)));
		relief=detail*(.035*sill-.098*trim+.011*medium.b);
		metal=.09;
		rough=.822-.56*window;
		occlusion=.665+.354*clamp((local.y+1.)*.19,0.,1.);
		if(axis.y>.699) {
			light=vec3(0.);
			base=vec3(.039,.058,.066)*(medium.r+.442);
		}
	} else if(m>.262) {
		// A header receives steam first. The upper return chambers light
		// up after the condensate galleries at the base of the exchanger.
		float flowline=smoothstep(.19,.93,beat-.0084*place.y);
		float steam=.763+.474*texture(grit,place.xy*vec2(.111,.063)-vec2(0.,beat*.078)).g;
		light+=base*(.149+flowline*(3.14+steam));
		rough=.281;
	} else if(m>.205) {
		float signal=.118+.82*smoothstep(.19,.311,launch+place.z*.000627-place.x*.00061+.074*stain.r);
		bright=2.88*signal;
	} else if(m>.14) {
		light+=base*.342;
		rough=.192;
	} else if(m>.1) {
		bright=3.4*(.289+.735*smoothstep(-.219,.69,sin(beat*3.5+.046*floor(place.y*.04)+.013*floor(place.x*.23))));
	} else {
		bright=m<.069?4.913:5.14;
	}
	if(township) {
		float low=exp(-max(place.y,0.)*.009);
		float radiant=(.028+power*.638)*coolant;
		vec3 fire=vec3(1.,.327,.068);
		vec3 inward=normalize(vec3(-place.x,.0,-185.-place.z)+vec3(.002));
		light+=base*fire*(.16*low+(.216+max(0.,dot(face,inward)))*radiant);
		light+=base*vec3(.048,.087,.187)*cave_blue*(.6+.7*stain.r);
		float skyline=smoothstep(.13,.73,launch)*smoothstep(86.,531.,depth)*(1.-smoothstep(53.,219.,place.y));
		light+=skyline*vec3(.056,.022,.007)*(.25+.92*stain.g);
	} else {
		float flame=smoothstep(55.,164.,-place.y);
		light+=base*vec3(.94,.241,.057)*flame*(.337+.833*max(-face.y,0.));
		light+=base*vec3(.062,.141,.238)*max(.0,face.y);
	}
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	vec3 cross_y=cross(dy,NORMAL),cross_x=cross(NORMAL,dx);
	float det=dot(dx,cross_y);
	vec3 grad=(cross_y*dFdx(relief)+cross_x*dFdy(relief))*sign(det);
	vec3 n=normalize(max(abs(det),.00000007)*NORMAL-grad);
	NORMAL=normalize(mix(NORMAL,n,.825));
	ALBEDO=base;
	AO=occlusion;
	METALLIC=metal;
	ROUGHNESS=clamp(rough,.15,.99);
	SPECULAR=specular;
	EMISSION=light+base*bright;
}
