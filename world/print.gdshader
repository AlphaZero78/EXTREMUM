shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Exposed 3D image before the map, instruments, captions and menus.
uniform sampler2D exposed_frame : hint_screen_texture, repeat_disable, filter_linear;
uniform float evening=0.0;
uniform float twilight=0.0;
uniform float strength=1.0;
uniform float grain_frame=0.0;
uniform float intimacy=0.0;
uniform float quality=1.0;
uniform vec2 gate=vec2(1.,1.);
uniform float overcast=0.0;
uniform vec2 sun_image=vec2(-2.,-2.);
uniform float solar=0.;
float noise(vec2 p){
	vec3 n=fract(p.xyx*vec3(.1031,.1030,.0973));
	n+=dot(n,n.yxz+31.195);
	return fract((n.x+n.y)*n.z);
}
vec3 scene(vec2 uv){return textureLod(exposed_frame,uv,0.).rgb;}
vec3 shoulder(vec3 a){
	// Rounded toe, straight mid-scale and roll-off in the lamps.
	vec3 z=clamp(a,0.,1.);
	return mix(z,z*z*(3.-2.*z),.37-.083*evening);
}
void fragment(){
	vec2 p=SCREEN_UV;
	vec2 position=(p-.5)*gate;
	vec3 src=scene(p);
	vec3 rgb=src;
	float y=dot(src,vec3(.245,.682,.073));
	vec3 halo=vec3(0.);
	if(quality>.25){
		vec2 pixel=SCREEN_PIXEL_SIZE;
		vec3 cross_mean=(scene(p+vec2(pixel.x,0.))+scene(p-vec2(pixel.x,0.))+scene(p+vec2(0.,pixel.y))+scene(p-vec2(0.,pixel.y)))*.25;
		rgb+=clamp((src-cross_mean)*(.265-.13*intimacy),vec3(-.021),vec3(.021));
		if(quality>.75){
			vec2 dist=pixel*vec2(4.4,2.15);
			vec3 surround=scene(p+dist)+scene(p-dist)+scene(p+vec2(dist.x,-dist.y))+scene(p+vec2(-dist.x,dist.y));
			vec3 bright=max(surround*.25-vec3(.533),vec3(.0));
			halo=vec3(1.,.535,.267)*bright.r*.087+bright*.033;
		}
	}
	vec3 c=shoulder(min(vec3(1.),max(vec3(0.),rgb)));
	float low=(1.-smoothstep(.035,.512,y));
	float high=smoothstep(.348,.994,y);
	float silver=smoothstep(.23,.68,y)*(1.-smoothstep(.72,.96,y));
	float ember=smoothstep(.036,.224,src.r-src.b)*smoothstep(.108,.65,src.r);
	vec3 black=mix(vec3(.013,.021,.031),vec3(.008,.013,.023),evening);
	c+=black*low;
	c*=mix(vec3(.855,1.001,1.094),vec3(1.071,1.02,.958),smoothstep(.203,.826,y+.243*twilight));
	vec3 cool=vec3(-.013,.004,.022)*silver*(1.-twilight*.77);
	c+=cool+high*twilight*vec3(.028,.0,-.016);
	float density=dot(c,vec3(.229,.686,.085));
	c=mix(vec3(density),c,.874+.257*ember-.055*overcast);
	c+=vec3(.026,.009,-.007)*ember;
	c+=halo;
	float radius=dot(position,position);
	c*=1.-smoothstep(.044,.657,radius)*(.164+.095*intimacy);
	// Veiling glare occurs only when the source is above the ridge.
	vec2 rel=(p-sun_image)*gate;
	c+=vec3(.166,.084,.035)*solar*exp(-dot(rel,rel)*9.)*(.27+y);
	float grain=noise(floor(FRAGCOORD.xy)+mod(grain_frame,79.)*vec2(49.,117.))-.5;
	c+=grain*mix(.014,.029,intimacy)*(.57+.39*sin(3.14*y))*quality;
	COLOR=vec4(mix(src,c,strength),1.0);
}
