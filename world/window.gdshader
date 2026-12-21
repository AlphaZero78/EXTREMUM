shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
uniform sampler2D grit : filter_linear_mipmap, repeat_enable;
uniform float cold=.91;
uniform float night=.7;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
	vec2 uv=UV;
	vec2 edge=min(uv,1.-uv);
	vec3 detail=texture(grit,uv*vec2(1.29,.78)+p.x*.127).rgb;
	float seed=detail.b*.5+detail.r*.3+detail.g*.2;
	float fog=1.-smoothstep(.049,.3,min(edge.x,edge.y)+.114*(seed-.5));
	float slick=texture(grit,uv*vec2(1.96,.115)+p.x*.21).r;
	float ice=pow(fog,1.31)*smoothstep(.29,.78,cold*.55+detail.g*.52);
	float glint=pow(1.-clamp(abs(dot(normalize(NORMAL),VIEW)),0.,1.),3.);
	float frost=ice*(.1+seed*.57);
	ALBEDO=mix(vec3(.155,.245,.292),vec3(.79,.89,.96),frost);
	ALBEDO+=vec3(.131,.079,.028)*night;
	ALPHA=clamp(.047+.056*slick+glint*.19+frost,.05,.61);
}
