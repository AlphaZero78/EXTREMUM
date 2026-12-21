shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grains :repeat_enable, filter_linear;
varying vec3 wp;
varying vec3 wn;
void vertex() {
	wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	wn=NORMAL;
}
float n(vec2 p) {
	return texture(grains,(p+.5)/512.).r;
}
void fragment() {
	vec2 v=wp.xy+vec2(.174*wp.z,.376*wp.z-.39*wp.x);
	float grain=.58*n(v*.23)+.33*n(v*.7)+.19*n(v*2.3);
	float face=clamp(wn.y+.267*wn.x,.0,1.);
	float detail=smoothstep(.4,.74,grain);
	float snow=smoothstep(23.,67.,wp.y+24.*(detail-.44))*smoothstep(.287,.917,face+.6*(detail-.4));
	vec3 rock=vec3(.059,.072,.087)*(.2+grain+.36*face);
	ALBEDO=mix(rock,vec3(.658,.69,.714)*(.63+.5*grain),snow);
	ROUGHNESS=.92;
}
