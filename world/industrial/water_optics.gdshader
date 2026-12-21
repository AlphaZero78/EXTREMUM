shader_type spatial;
render_mode unshaded, blend_mix, cull_back, depth_draw_never;

// The clock faces are shallow convex panes. A ceiling strip spans the panes
// and the sight glass but leaves the centre of each dial legible.
void fragment(){
	vec3 view=normalize(VIEW);
	vec3 n=normalize(NORMAL);
	vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-view,n);
	float rim=1.-clamp(dot(n,view),0.,1.);
	float side=1.-smoothstep(.014,.056,abs(ray.x+.39));
	float strip=1.-smoothstep(.021,.085,abs(ray.y-.31+.19*ray.x));
	float broad=smoothstep(.17,.44,ray.y);
	if (COLOR.a>.6) {
		ALBEDO=mix(vec3(.093,.17,.195),vec3(.951,.815,.612),strip*.71+side*.18);
		ALPHA=.028+rim*.103+strip*.134+side*.039+broad*.055;
	} else {
		float glint=1.-smoothstep(.014,.059,abs(ray.x-.6));
		ALBEDO=mix(vec3(.177,.378,.416),vec3(.764,.963,1.),clamp(glint+.8*side+rim,.0,1.));
		ALPHA=clamp(.119+pow(rim,2.)*.58+glint*.38+side*.47+strip*.11,.0,.74);
	}
}
