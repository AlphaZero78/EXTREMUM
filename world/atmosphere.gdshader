shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled;

// A survey belongs to world metres. Recover the point actually visible in
// each pixel, including roofs and valley walls, from the reverse-Z buffer.
uniform sampler2D town : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D z_buffer : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D normals : hint_normal_roughness_texture, filter_nearest, repeat_disable;
uniform sampler2D traces : filter_linear, repeat_disable;
uniform sampler2D homes : filter_linear, repeat_disable;
uniform sampler2D colours : source_color, filter_linear, repeat_disable;
uniform int channel = 0;
uniform vec2 extents;
uniform float span;
uniform vec3 weather; // regional temperature, wind speed, surface sunshine
uniform vec3 shares;
uniform vec3 pressure_ratio;
uniform vec3 serving;
uniform float furnace;
uniform float dark;
uniform float alpha_scale = 1.;

void vertex(){
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment(){
	float d = textureLod(z_buffer, SCREEN_UV, 0.).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV*2.-1., d, 1.);
	vec3 view = v.xyz / max(v.w, 0.000001);
	vec3 point = (INV_VIEW_MATRIX*vec4(view,1.)).xyz;
	vec2 uv = point.xz / span + .5;
	vec4 wind = texture(traces, uv);
	vec4 house = texture(homes, uv);
	vec3 photograph = max(vec3(.0), textureLod(town, SCREEN_UV, 0.).rgb);
	float luma = dot(photograph,vec3(.246,.681,.073));
	float height = clamp(point.y/9.,0.,1.);
	float magnitude = length(wind.rg)*(1.+dot(house.rgb,pressure_ratio-vec3(1.)));
	float glow = dot(house.rgb,shares)+1.8*house.a*furnace;
	float value = weather.x+wind.b-dark*wind.a+weather.z*(1.-wind.a*.98)+glow*2.19;
	if(channel==1) value = magnitude*weather.y;
	float fill = clamp((value-extents.x)/(extents.y-extents.x),0.,1.);
	vec3 palette = texture(colours,vec2(fill,.5)).rgb;
	vec3 normal = mat3(INV_VIEW_MATRIX)*(textureLod(normals,SCREEN_UV,0.).xyz*2.-1.);
	float sky = clamp(normal.y*.66+.34,0.,1.);
	float rim = clamp(dot(normal,normalize(vec3(.4,.5,-.7))),0.,1.);
	float light = clamp(pow(max(luma,.001),.58)*2.1,.0,1.15);
	float lambert = (.22+light*.72+height*.12)*(.53+.49*sky+.26*rim);
	// Fine isolines in survey units. Fade very dense lines on vertical
	// edges to keep masonry and the river channel readable.
	float level = (channel==1 ? fill*10. : value);
	float width = fwidth(level);
	float distance_to_line = abs(fract(level+.5)-.5);
	float ink = (1.-smoothstep(.0,.012+width*1.04,distance_to_line))*(1.-smoothstep(.12,.44,width));
	float edge = smoothstep(.002,.023,fwidth(view.z)/max(1.,abs(view.z)));
	vec3 display = palette*(lambert+.102)*(1.-edge*.57);
	display += ink*mix(vec3(.045,.085,.13),vec3(.31,.23,.17),fill)*.56;
	display += min(photograph,vec3(1.5))*.24;
	if(channel==2){
		float units = dot(house.rgb,serving);
		float received = dot(house.rgb,shares*serving);
		float system = max(units,house.a);
		float ratio = (received+house.a*min(1.,furnace*2.8))/max(.001,units+house.a);
		vec3 heat = texture(colours,vec2(clamp(ratio,.0,1.),.5)).rgb;
		float band = smoothstep(.03,1.,system);
		vec3 base = mix(vec3(.005,.014,.048),vec3(.067,.161,.315),light);
		base *= (.7+.3*sky+.22*rim);
		base += .081*min(photograph,vec3(.97));
		float built = smoothstep(.18,4.4,point.y);
		float soak = mix(.14,.47+.68*built,band);
		vec3 trace = heat*(.037+pow(max(lambert,.06),1.38)*1.91)*soak;
		// The streets are cold. The heat blooms around walls, rising
		// above the ground plane and picking out ridges and chimneys.
		display = mix(base,trace,band*mix(.40,.98,built));
		display += min(photograph,vec3(3.))*band*(.31+.33*built);
		display *= 1.-edge*.56;
	}
	float fringe = 1.-smoothstep(.408,.494,max(abs(uv.x-.5),abs(uv.y-.5)));
	ALBEDO = mix(photograph,display,alpha_scale*mix(.46,1.,fringe)*smoothstep(.000002,.000014,d));
	ALPHA = 1.;
}
