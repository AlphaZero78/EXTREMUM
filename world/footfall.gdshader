shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled,shadows_disabled;
void vertex(){
	// A small, deformable contact patch under the pair of boots.
	// World shadows from the sun and the surrounding geometry remain independent.
	VERTEX=vec3(VERTEX.x*.942,.0,VERTEX.y*.783);
}
void fragment(){
	vec2 foot=(UV-.5)*vec2(1.,.78);
	float heel=length((vec2(abs(foot.x),foot.y)-vec2(.116,.0))*vec2(1.37,.89));
	float narrow=1.-smoothstep(.0,.169,heel);
	float width=1.-smoothstep(.039,.406,length(foot));
	float far1=1.-smoothstep(58.,102.,length(VERTEX));
	ALBEDO=vec3(.012,.014,.022);
	ALPHA=(.439*narrow+.373*width*width)*far1;
}
