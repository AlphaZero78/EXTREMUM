shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float beat=0.;
uniform bool township;
varying vec4 tone;
void vertex() {
	vec3 p=MODEL_MATRIX[3].xyz;
	float seed=INSTANCE_CUSTOM.z;
	float drop=INSTANCE_CUSTOM.y;
	float extent=township?160.:182.;
	float y=fract(seed+beat*drop/extent);
	p.y=township?y*extent:(y-1.)*extent;
	p.x+=sin(beat*.832+seed*8.74)*.58;
	p.z+=cos(beat*.564+seed*9.42)*.43;
	vec4 t=VIEW_MATRIX*vec4(p,1.);
	float px=clamp(INSTANCE_CUSTOM.x/length(t.xyz),.0015,.008)*max(1.,length(t.xyz));
	float size=township?1.:2.442;
	vec2 micro=vec2(VERTEX.x,VERTEX.y*size)*px;
	POSITION=PROJECTION_MATRIX*(t+vec4(micro,0.,0.));
	float v=.3+.7*max(.0,sin(seed*42.38+beat*1.451));
	tone=vec4(COLOR.rgb,v*smoothstep(.72,2.817,length(t.xyz))*(1.-smoothstep(.75,1.,y))*smoothstep(.0,.25,y));
}
void fragment() {
	ALBEDO=tone.rgb;
	ALPHA=(1.-smoothstep(.063,.501,distance(UV,vec2(.5))))*tone.a;
}
