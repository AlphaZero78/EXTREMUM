shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D grit : repeat_enable, filter_linear_mipmap;
uniform float clock=0.;
uniform float snow=0.;
uniform float night=0.;
uniform float wind=0.;
varying vec4 data;
void vertex(){
	data=INSTANCE_CUSTOM;
	POSITION=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.);
}
void fragment(){
	vec2 uv=UV*2.-1.;
	float air=0.;
	vec3 tint=vec3(.015,.024,.038);
	if(data.x<.5){
		air=data.y*pow(max(.0,1.-dot(uv,uv)),1.49);
	}else{
		float t=max(.0,clock-data.y);
		float toe=length(vec2(uv.x*1.08,(uv.y+.341)*1.58));
		float heel=length(vec2(uv.x*1.34,(uv.y-.555)*2.58));
		float stitch=1.-.26*(.5+.5*sin(58.3*uv.y+10.*abs(uv.x)))*(1.-smoothstep(.045,.18,fwidth(uv.y)));
		float edge=1.-smoothstep(.82,1.04,min(toe,heel)+.078*(texture(grit,UV*.731).r-.5));
		tint=mix(vec3(.124,.172,.193),vec3(.044,.058,.077),night);
		air=edge*stitch*smoothstep(.21,.81,snow)*.59*(1.-smoothstep(5.,18.,t));
	}
	ALBEDO=tint;
	ALPHA=air;
}
