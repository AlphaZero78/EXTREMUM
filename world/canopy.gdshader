shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;

// Firs share the town's weather and grain tile. Using a dedicated leaf
// material keeps the boiler, copper and glass branches off the mountains.
uniform sampler2D grit : repeat_enable, filter_linear_mipmap;
uniform float snow = 0.0;
uniform float wind = 0.0;
uniform vec2 heading=vec2(1.,.0);
varying vec3 pigment;
varying vec3 location;
varying float upward;
varying float trunk;

void vertex(){
	vec3 root=MODEL_MATRIX[3].xyz;
	float h=clamp(VERTEX.y*.096,0.,1.);
	float gust=sin(TIME*1.56+root.x*.061+root.z*.034);
	float flutter=sin(TIME*3.41+VERTEX.y*1.26);
	VERTEX.xz+=heading*wind*h*h*(.094+.044*gust+.019*flutter);
	location=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	upward=(MODEL_NORMAL_MATRIX*NORMAL).y;
	pigment=pow(max(COLOR.rgb,vec3(.001)),vec3(2.12));
	trunk=step(.06,COLOR.a);
}

void fragment(){
	vec2 plane=location.xz+vec2(location.y*.37,location.y*.19);
	vec3 tile=texture(grit,plane*.235).rgb;
	vec3 patches=texture(grit,plane*.067).rgb;
	float grain=.58*patches.g+.42*tile.b;
	float weight=smoothstep(.36,.81,grain);
	float cap=smoothstep(.16,.84,upward+snow*.34+(grain-.5)*.74);
	float cover=smoothstep(.15,1.015,snow*(1.24-.61*patches.b)+(tile.r-.46)*.33)*cap;
	vec3 ice=mix(vec3(.314,.395,.469),vec3(.851,.928,.991),.55*patches.g+.45*tile.r);
	vec3 fir=pigment*(.58+.66*patches.g)*(.79+.35*tile.b);
	ALBEDO=mix(mix(fir,pigment*.77,trunk),ice,cover*mix(weight*.94,1.,trunk));
	ROUGHNESS=.93;
}
