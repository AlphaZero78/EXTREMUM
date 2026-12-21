shader_type canvas_item;
render_mode unshaded;

float line_distance(vec2 p,vec2 a,vec2 b) {
	vec2 delta = b-a;
	return length(p-a-delta*clamp(dot(p-a,delta)/dot(delta,delta),0.,1.));
}

void fragment(){
	vec2 p=(UV-.5)*vec2(32.,14.);
	float shaft=line_distance(p,vec2(-14.,0.),vec2(11.,0.));
	float point=line_distance(vec2(p.x,abs(p.y)),vec2(6.,4.1),vec2(11.7,0.));
	float shape=min(shaft-.78,point-.93);
	float trail= .27+.73*smoothstep(-14.,7.,p.x);
	float shadow=1.-smoothstep(.2,1.80,shape);
	float fill=1.-smoothstep(-.54,.47,shape);
	vec3 paper=mix(vec3(.031,.065,.145),COLOR.rgb,fill);
	COLOR=vec4(paper,trail*COLOR.a*max(shadow*.56,fill));
}
