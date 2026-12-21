shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never,shadows_disabled;
uniform sampler2D grit:repeat_enable,filter_linear_mipmap;
uniform float storm=.0;
uniform float dusk=.0;
uniform float dawn=.0;
uniform vec2 axis=vec2(-.867,.41);
uniform float clock=.0;
uniform float density=1.;
uniform int kind=0;
uniform float phase=.0;
varying float seed;
varying float vanish;
varying float roll;
varying float breadth;
float hash(float n){
	vec3 f=fract(vec3(n,n+.17,n-.918)*vec3(.1263,.1549,.1221));
	f+=dot(f,f.zxy+33.171);
	return fract((f.x+f.y)*f.z);
}
void vertex(){
	float id=float(INSTANCE_ID)+phase;
	seed=hash(id+.019);
	float salt=hash(id+.836);
	float speed=hash(id+.413);
	float t=clock;
	vec3 origin=MODEL_MATRIX[3].xyz;
	vec2 heading=normalize(axis+vec2(.0001));
	vec2 crosswind=vec2(heading.y,-heading.x);
	vec2 uv=VERTEX.xy;
	vec3 p=origin;
	float age=fract(seed+t*.196);
	if(kind==0){
		// Low streamers are ribbons in the landscape, aligned with
		// the local air. They drift past the feet, not across the HUD.
		age=fract(seed+t*(.093+.064*speed));
		vec2 center=vec2(salt-.5,hash(id+4.381)-.5)*vec2(217.,146.);
		p.xz=center+vec2(.0,12.)+heading*(age-.5)*(18.4+24.*storm+13.*speed);
		p.xz+=heading*uv.x*(9.41+14.*speed)+crosswind*uv.y*(1.72+3.631*salt);
		p.y=.239+.401*seed+(uv.y+.5)*.54+.16*cos(t*.47+id);
		float river=abs(p.x-49.2+.115*p.z-2.37*sin(.043*p.z));
		p.y-=.928*(1.-smoothstep(6.71,11.5,river));
		breadth=.31+seed*.269;
		vanish=.117+.241*storm;
	}else if(kind==1){
		// Breath unfurls only in front of the person speaking on the platform.
		age=fract(t*.684+id*.094);
		float breath=.5+.5*cos((t-age*1.46)*2.391);
		p.xz+=vec2(-.141,.163)*age+heading*age*.293;
		p.y+=age*(-.076+.107*salt)+sin(id+age*6.1)*age*.021;
		breadth=.281;
		vanish=.122*breath;
	}else{
		age=fract(t*.34+id*.077);
		p.xz+=heading*(age*.517+age*age*.937)+crosswind*(salt-.5)*.347;
		p.y+=age*speed*.996+age*.424;
		breadth=.248;
		vanish=.211;
	}
	roll=age;
	float edge=smoothstep(.0,.18,age)*(1.-smoothstep(.471,1.,age));
	float dist=length(CAMERA_POSITION_WORLD-p);
	vanish*=edge*density;
	if(kind==0){
		vanish*=smoothstep(2.5,23.,dist)*(1.-smoothstep(127.,247.,dist));
		POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
	}else{
		float width=kind==1?.054+age*.368:.261+age*1.997;
		POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(p,1.)+vec4(uv*width,.0,.0));
	}
}
void fragment(){
	vec2 p=UV-.5;
	vec2 shift=vec2(roll*.154+seed,seed*5.61);
	vec3 smooth1=texture(grit,p*vec2(breadth*.59,breadth)+shift).rgb;
	vec3 more=texture(grit,p*breadth*1.73+shift*.82+smooth1.rg*.074).rgb;
	float q=.55*smooth1.r+.173*smooth1.g+.277*more.r;
	float width=length(p)+.29*(q-.481);
	float strand=1.-smoothstep(.116,.52,width);
	float frost=smoothstep(.266,.711,q);
	vec3 shade=vec3(.537,.641,.728)+dawn*vec3(.297,.084,.005);
	if(kind==2)shade=mix(shade,vec3(.281,.259,.228),.441);
	ALBEDO=shade*mix(vec3(1.),vec3(.189,.283,.428),dusk);
	ALPHA=strand*vanish*(.36+.89*frost);
}
