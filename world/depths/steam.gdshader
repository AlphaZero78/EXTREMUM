shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D grit:repeat_enable,filter_linear_mipmap;
uniform float beat;
uniform bool township;
varying vec3 cast;
varying float alpha;
varying float rand_id;
varying float age;

void vertex() {
	float phase=INSTANCE_CUSTOM.x;
	float phase2=fract(phase*401.763);
	float large=INSTANCE_CUSTOM.y;
	float span=INSTANCE_CUSTOM.z;
	float life=INSTANCE_CUSTOM.w;
	float angle=phase*6.2831+beat*(.16+.19*phase2);
	float p=fract(phase+beat/life);
	vec3 origin=MODEL_MATRIX[3].xyz;
	vec3 dir=MODEL_MATRIX[1].xyz;
	vec3 sideways=MODEL_MATRIX[0].xyz;
	vec3 wind=MODEL_MATRIX[2].xyz;
	vec3 drift=p*dir+p*p*wind+sideways*p*(.576*sin(p*5.1+phase*46.)+.271*sin(phase2*43.));
	drift+=wind*sin(p*9.+phase2*38.12)*p*.17;
	vec4 t=VIEW_MATRIX*vec4(origin+drift,1.);
	float size=.116+p*(.769+.38*phase2);
	mat2 rotation=mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)));
	POSITION=PROJECTION_MATRIX*(t+vec4((rotation*VERTEX.xy)*(large*size),0.,0.));
	alpha=smoothstep(.0,.134,p)*pow(1.-p,1.35)*span*smoothstep(1.,large*.36+1.,length(t.xyz));
	cast=COLOR.rgb;
	rand_id=phase2;
	age=p;
}

void fragment() {
	vec2 p=UV-.5;
	vec3 n=texture(grit,UV*.382+vec2(.824,-.081)*rand_id+vec2(.03*age,-.012*beat)).rgb;
	vec3 h=texture(grit,UV*vec2(.807,1.4)-.62*rand_id+vec2(.1,-.5)*age).rgb;
	float d=length(p)+.269*(n.r-.5)+.117*(h.g-.5);
	float soft=1.-smoothstep(.056,.53,d);
	float body=smoothstep(.233,.824,h.g*.29+n.g*.319+n.b*.298+h.r*.18);
	ALBEDO=cast*(.683+.363*n.g+.329*body);
	ALPHA=soft*alpha*(.22+body);
}
