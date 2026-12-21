shader_type spatial;
render_mode cull_disabled;
uniform float seconds;
varying float wheat;
varying float height;
varying vec3 wind;
varying vec3 place;

void vertex(){
	place=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float h=max(0.,VERTEX.y);
	height=h;
	// Along the stem, curvature and the backlit seed heads follow the
	// same passing gust. The root itself stays attached to the furrow.
	vec3 foot=MODEL_MATRIX[3].xyz;
	float phase=seconds*1.64-foot.x*.91+foot.z*.48;
	float gust=.14+.066*sin(phase)+.085*sin(.596*phase+foot.z)+.038*sin(phase*1.6+foot.x*6.7+foot.z);
	wind=vec3(gust,-gust*gust*.66,.31*gust);
	place+=wind*h*h;
	vec3 n=(MODEL_NORMAL_MATRIX*NORMAL);
	n.y-=h*gust*n.x*2.;
	n=normalize(n);
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(place,1.);
	wheat=fract(sin(dot(foot.xz,vec2(.57,11.4)))*3197.);
}

void fragment(){
	float tips=smoothstep(.68,1.12,height);
	ALBEDO=COLOR.rgb*(.57+.52*wheat)*(.46+.54*tips);
	vec3 dir=normalize(place-CAMERA_POSITION_WORLD);
	float glint=pow(max(dot(dir,normalize(vec3(.042,.118,-1.))),0.),46.);
	EMISSION=COLOR.rgb*vec3(.71,.45,.24)*(.024+.35*glint)*(.25+tips*1.06);
	ROUGHNESS=.71;
	SPECULAR=.36;
}
