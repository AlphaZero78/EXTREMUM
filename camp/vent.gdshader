shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,fog_disabled;
uniform float clock=.0;
uniform float gale=.1;
uniform float presence=.0;
uniform float twilight=.0;
instance uniform float seed=.0;
float h(vec2 p){
	vec3 q=fract(p.xyx*vec3(.139,.113,.17));
	q+=dot(q,q.zxy+37.47);
	return fract((q.x+q.z)*q.y);
}
float fb(vec2 u){
	vec2 p=floor(u),f=fract(u);
	f=f*f*(3.-2.*f);
	return mix(mix(h(p),h(p+vec2(1.,0.)),f.x),mix(h(p+vec2(0.,1.)),h(p+1.),f.x),f.y);
}
void vertex(){
	float t=1.-UV.y;
	VERTEX.x-=t*t*(7.+gale*11.);
	VERTEX.y-=t*t*7.;
}
void fragment(){
	float age=1.-UV.y;
	vec2 u=vec2(UV.x,age)+vec2(.0,seed-clock*.166);
	float a=fb(u*vec2(4.15,6.61))*.46+fb(u*vec2(9.,14.))*.31+fb(u*vec2(20.,31.))*.182;
	float core=abs(UV.x-.5+(a-.54)*(.18+age*.69));
	float ring=1.-smoothstep(.012,.048+.409*age,core);
	float density=ring*smoothstep(.24,.73,a+.08)*smoothstep(.0,.064,age)*(1.-smoothstep(.24,.976,age));
	ALBEDO=mix(vec3(.854,.891,.936),vec3(.405,.505,.62),twilight);
	ALPHA=clamp(density*presence*.689,.0,.75);
}
