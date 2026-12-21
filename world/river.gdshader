shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D grit : repeat_enable,filter_linear_mipmap_anisotropic;
uniform float ice=0.;
uniform bool old_town=false;
uniform float dawn=.0;
uniform vec3 slant=vec3(.7,.3,-.6);
uniform vec2 flow=vec2(-.9,.34);
uniform float dark=0.;
varying vec3 wp;
void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	VERTEX.y+=(sin(VERTEX.x*3.4-TIME*1.93)+sin(VERTEX.z*2.24-TIME*.91))*0.012*(1.0-ice);
}
vec2 seed(vec2 cell){
	vec3 p=fract(cell.xyx*vec3(.143,.127,.071));
	p+=dot(p,p.yzx+33.33);
	return fract((p.xx+p.yz)*p.zy);
}
void fragment(){
	vec2 uv=wp.xz;
	vec3 map=texture(grit,uv*0.073).rgb;
	vec3 v=texture(grit,uv*vec2(.14,.23)+vec2(.0,-TIME*.048)).rgb;
	vec3 v2=texture(grit,uv*vec2(.26,.43)+vec2(.36,-TIME*.065)).rgb;
	vec3 powder=texture(grit,uv*0.41).rgb;
	vec2 cell=uv*.39+.455*powder.rb+.73*map.gb;
	vec2 ip=floor(cell);
	vec2 dir=fract(cell);
	float a=6.;
	float b=6.;
	for(int i=-1;i<=1;i++)for(int j=-1;j<=1;j++){
		vec2 n=vec2(float(i),float(j));
		vec2 q=n+seed(ip+n)-dir;
		float d=dot(q,q);
		b=min(b,max(a,d));
		a=min(a,d);
	}
	float width=clamp(fwidth(b-a),.002,.1);
	float crack=(1.-smoothstep(.004,.017+width,b-a))*smoothstep(.248,.78,map.g);
	float pack=smoothstep(.34,.68,ice*.74+COLOR.r*.24+map.b*.32-.18);
	float frost=smoothstep(0.51,.86,map.r*.77+COLOR.r*.37+ice*.29);
	float cold=clamp(map.r*0.5+powder.b*0.51,0.,1.);
	vec3 water=vec3(.018,.083,.116)*(.74+v.g*.31+v2.b*.34);
	vec3 blue=mix(vec3(.048,.126,.17),vec3(.332,.474,.579),cold);
	blue=mix(blue,vec3(.654,.757,.84),frost*.71);
	blue+=vec3(.155,.188,.208)*crack*(1.-.56*frost);
	float glint=pow(max(0.,.66*v.b+.77*v2.b-.25),5.)*(1.-pack);
	ALBEDO=mix(water,blue,pack)+vec3(.18,.24,.3)*glint;
	ROUGHNESS=mix(.217,.498,pack)+frost*.226;
	METALLIC=.081-.045*pack;
	SPECULAR=.317-.121*pack;
	CLEARCOAT=.29*(1.-frost*.77);
	CLEARCOAT_ROUGHNESS=.19;
	vec3 ripple=((v+v2)*.5-vec3(.5))*.37;
	vec3 crust=(powder-vec3(.5))*.108+vec3(crack*.052,-crack*.04,crack*.105);
	NORMAL=normalize(NORMAL+mix(ripple,crust,pack));
	if(old_town){
		float z=wp.z;
		float centerline=49.2-.115*z+2.37*sin(.043*z);
		float x=wp.x-centerline;
		float half_width=7.46+1.4*sin(.121*z+1.2)+1.12*sin(.055*z+.79);
		float shallow=smoothstep(.373,1.125,abs(x)/(half_width+1.71));
		float ebb=TIME*(.616-.373*ice);
		vec2 grid=vec2(x,z);
		vec3 bank=texture(grit,grid*vec2(.133,.024)).rgb;
		vec2 run=grid-vec2(.0,ebb);
		vec3 rough=texture(grit,run*vec2(.114,.047)+bank.rg*.061).rgb;
		vec3 spray=texture(grit,(run-flow*TIME*.22)*vec2(.233,.315)+rough.rg*.077).rgb;
		float fast=(1.-shallow*.77)*smoothstep(.31,.649,bank.g*.42+rough.g*.391+spray.r*.189);
		float wave=v.g*.32+rough.r*.41+v2.g*.27;
		float wrack=(1.-smoothstep(.026,.109,abs(wave-.518)))*.66;
		float face=smoothstep(.492,.834,shallow*.52+map.r*.362+powder.g*.12+ice*.28);
		float fracture=crack*(.231+.68*shallow);
		float shelf=mix(face,1.,ice*.609);
		// Two drifting streams come back together behind each masonry pier.
		vec3 offset=vec3(z+51.31,z-4.47,z-3.47-39.);
		vec3 past=max(offset,vec3(0.));
		vec3 strip=abs(abs(x)-vec3(6.521,4.965,5.13));
		vec3 dist=abs(strip-past*.153+(.5-wave)*1.69);
		vec3 tails=(1.-smoothstep(vec3(.081),vec3(.567),dist))*(1.-smoothstep(vec3(1.871),vec3(9.937),past))*smoothstep(vec3(-.324),vec3(.863),offset);
		float froth=clamp(dot(tails,vec3(.379))+shallow*.183+fast*.116,.0,.78);
		float foam=wrack*max(.0,froth-.057)*smoothstep(.174,.69,spray.g)*1.4;
		vec3 pool=mix(vec3(.013,.047,.072),vec3(.046,.119,.153),.17+.63*shallow+.139*wave);
		vec3 shelf_tone=mix(vec3(.112,.203,.251),vec3(.473,.577,.631),.44*bank.r+.43*powder.r+.13*crack);
		shelf_tone*=1.-.253*fracture;
		shelf_tone+=.711*fracture*smoothstep(.417,.631,bank.g);
		vec3 stream=mix(pool,shelf_tone,shelf);
		stream+=vec3(.291,.386,.416)*foam*(1.-shelf);
		float distance_m=length(CAMERA_POSITION_WORLD-wp);
		float depth=mix(.12,.036,smoothstep(24.,174.,distance_m));
		vec2 drag=vec2(.118,-.08)+vec2(rough.r-.5,spray.g-.5)*vec2(1.37,1.16);
		vec2 normal1=(drag+.681*(v.rg-.5)+.497*(v2.gb-.5))*depth;
		vec3 wn=normalize(vec3(normal1.x,1.,normal1.y));
		vec3 eye=normalize(CAMERA_POSITION_WORLD-wp);
		float grazing=pow(1.-clamp(dot(eye,wn),.0,1.),4.);
		vec3 dawn_tint=mix(vec3(.28,.441,.579),vec3(.941,.534,.247),dawn);
		float shine=pow(max(dot(reflect(-slant,wn),eye),.0),65.);
		float dust=.853+.197*(rough.r+spray.b-.71);
		ALBEDO=stream*dust;
		EMISSION=mix(vec3(.065,.134,.207),dawn_tint*.37,dawn)*grazing*(1.-shelf)*(1.-.76*dark);
		EMISSION+=dawn_tint*.17*shine*(1.-shelf)*(1.-.93*dark);
		ROUGHNESS=mix(.258+.16*rough.g,.431+.229*powder.r,shelf);
		CLEARCOAT=.137*(1.-shelf);
		CLEARCOAT_ROUGHNESS=.264;
		METALLIC=.114-.065*shelf;
		SPECULAR=.384-.114*shelf;
		NORMAL=normalize(mat3(VIEW_MATRIX)*mix(wn,normalize(crust*.281+vec3(.0,1.,.0)),shelf));
	}
}
