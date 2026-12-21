shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never,shadows_disabled;
uniform sampler2D grit:repeat_enable,filter_linear_mipmap;
uniform float clock=0.;
uniform float burn=1.;
uniform vec2 wind=vec2(-.58,.11);
uniform float offset=.0;
varying float seed;
varying float ember;
varying float flare;
varying float heat;

float random(float f) { return fract(sin(f*17.167+5.318)*479.339); }
void vertex(){
	float id=float(INSTANCE_ID)+offset;
	seed=random(id);
	ember=step(13.5,float(INSTANCE_ID));
	float t=clock+offset;
	float turn=seed*6.28318;
	float u=fract(random(id+.917)+t*(.741+.664*random(id+.518)));
	float r=.281*sqrt(random(id+.111));
	vec3 p=MODEL_MATRIX[3].xyz+vec3(r*sin(turn),.024,r*cos(turn));
	float k=sin(t*7.614+turn)+.384*cos(t*14.75+1.73*turn);
	float vigor=clamp(.663+.18*k+.133*random(id+.371),.37,1.049);
	float width=.296+.226*seed;
	float height=.0;
	float along=1.-UV.y;
	float lobe_height=.581+.47*random(id+.635);
	vec2 uv=VERTEX.xy;
	height=lobe_height*(vigor+.087*sin(turn*7.+t*6.913))*(.631+.421*burn);
	flare=vigor;
	heat=1.;
	if(ember>.5){
		p.y+=.159+u*(1.04+1.94*seed)+.19*u*sin(t*5.+turn);
		p.xz+=wind*(u*.571+u*u*1.69)+vec2(sin(turn+u*4.29),cos(turn+u*5.16))*.173*u;
		heat=pow(1.-u,1.14)*smoothstep(.0,.161,u)*(.69+.31*sin(turn+t*16.8));
		uv*=vec2(.013+.018*seed,.026+.067*seed);
		uv.x+=uv.y*.41*dot(wind,INV_VIEW_MATRIX[0].xz);
		POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(p,1.)+vec4(uv,0.,0.));
	}else{
		// Each tongue grows out of its own gap between logs. Flex the base
		// with the draught, then let the narrow tip peel away in the wind.
		p.xz+=along*along*wind*(.36+.06*k);
		p.xz+=vec2(cos(turn),sin(turn))*along*.103*k;
		p.y+=along*height-.046;
		float w=(.71+.27*cos(turn))*width;
		vec3 side=normalize(vec3(INV_VIEW_MATRIX[0].x,.0,INV_VIEW_MATRIX[0].z));
		p+=side*uv.x*w;
		POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
	}
}
void fragment(){
	vec2 uv=vec2(UV.x,1.-UV.y);
	if(ember>.5){
		float d=length(UV-.5);
		ALBEDO=vec3(5.71,1.34,.19);
		ALPHA=burn*heat*(1.-smoothstep(.16,.513,d));
	}else{
		float t=clock+offset;
		vec2 q=uv*vec2(.089,.192)+vec2(seed,-t*.263);
		vec3 n=texture(grit,q).rgb;
		vec3 noise=texture(grit,q*1.68+vec2(-t*.011,.0)+n.gb*.066).rgb;
		float wave=.531*n.r+.198*n.g+.271*noise.r;
		float warp=(wave-.49)*.629+sin(uv.y*7.89-t*8.53+seed*7.36)*uv.y*.096;
		float d=abs(uv.x-.5+warp);
		float length1=uv.y*.875+.287*wave;
		float edge=d*1.027+length1*.45;
		float mask=(1.-smoothstep(.318,.513,edge))*(1.-smoothstep(.546,.957,length1));
		float hot=1.-smoothstep(.178,.491,edge);
		vec3 colour=mix(vec3(2.861,.283,.027),vec3(5.73,1.653,.142),hot);
		colour+=vec3(1.87,1.932,.738)*(1.-smoothstep(.02,.247,length1));
		ALBEDO=colour*(.491+.619*flare);
		ALPHA=mask*burn*(.419+.281*wave);
	}
}
