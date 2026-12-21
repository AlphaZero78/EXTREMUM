shader_type spatial;
render_mode unshaded, blend_mix, cull_back, depth_draw_never, shadows_disabled;
uniform sampler2D grit : repeat_enable, filter_linear_mipmap;
uniform float night=.5;
uniform float snow=.8;
uniform float wind=.55;
varying vec4 puff;
varying vec3 sphere;

void vertex(){
	puff=INSTANCE_CUSTOM;
	sphere=VERTEX*2.;
}
void fragment(){
	// An expanding, closed ellipsoid. The chord through the cloud gives
	// a soft silhouette without a camera-facing edge or a rotating decal.
	float chord=max(0.,dot(normalize(NORMAL),VIEW));
	vec3 r=sphere*vec3(.37,.41,.381)+vec3(puff.w,puff.x*.123,puff.w*1.35);
	float low=texture(grit,r.xy+r.z*.46).r;
	float high=texture(grit,r.xz*1.822+r.y*.54).g;
	float v=.64*low+.36*high;
	float billow=smoothstep(.047,.93,chord+.49*(v-.53));
	float depth=chord*billow*(.391+v*.987);
	vec3 tone=mix(vec3(.722,.781,.837),vec3(.273,.328,.39),night);
	ALBEDO=tone*(.864+.18*v+.046*snow);
	ALPHA=depth*puff.y*(.989-.066*abs(wind));
}
