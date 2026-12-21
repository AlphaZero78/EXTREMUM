shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float beat=0.;
uniform bool township;
uniform sampler2D grit:repeat_enable,filter_linear_mipmap;
varying vec4 radiance;
varying vec4 optics;
varying float air;

void vertex() {
	vec4 p=VIEW_MATRIX*MODEL_MATRIX[3];
	optics=INSTANCE_CUSTOM;
	float kind=optics.x;
	float extent=length(MODEL_MATRIX[0].xyz);
	float reach=length(MODEL_MATRIX[1].xyz);
	vec3 center=MODEL_MATRIX[3].xyz;
	float hot=1.;
	if(kind>.5 && kind<1.5) {
		float wave=beat*.109+.00049*center.z-.00053*center.x;
		hot=.132+.912*smoothstep(.049,.283,wave);
	} else if(kind>1.5 && kind<2.5) {
		hot=.11+1.12*smoothstep(.19,.93,beat-.0084*center.y);
	} else if(kind>2.5 && kind<3.5) {
		hot=.21+.79*smoothstep(-.1,.52,sin(beat*3.5+.046*floor(center.y*.04)+.013*floor(center.x*.23)));
	}
	float range=length(p.xyz);
	float extinction=township?.00142:.0217;
	air=exp(-range*extinction)*smoothstep(extent*.13,extent*.57+.52,range);
	radiance=vec4(COLOR.rgb,hot*optics.y);
	vec2 sheet=VERTEX.xy*vec2(extent,reach);
	if (kind>3.5) {
		// A continuous down-light through the mist rather than a flat halo.
		vec3 axis=(VIEW_MATRIX*vec4(MODEL_MATRIX[1].xyz,0.)).xyz;
		POSITION=PROJECTION_MATRIX*(p+vec4(sheet.x*(1.-VERTEX.y*1.65),0.,0.,0.)+vec4(axis*VERTEX.y,0.));
	} else {
		POSITION=PROJECTION_MATRIX*(p+vec4(sheet,0.,0.));
	}
}

void fragment() {
	vec2 p=UV-.5;
	float d=length(p)*2.;
	float v=1.-smoothstep(.0,1.,d);
	float halo=.461*pow(v,3.74)+.912*exp(-74.*d*d);
	float line=exp(-abs(p.y)*129.)*pow(max(1.-abs(p.x)*2.,.0),4.)*.261*optics.z;
	if(optics.x>3.5) {
		float grain=texture(grit,UV*vec2(.332,.088)+vec2(optics.w,beat*.0023)).g;
		float edge=abs(p.x)*2.;
		float soft=pow(1.-smoothstep(.0,1.,edge),1.14);
		halo=soft*pow(max(.0,1.-UV.y),1.762)*smoothstep(.0,.107,UV.y)*(.32+grain*1.18);
		line=.0;
	}
	ALBEDO=radiance.rgb*(halo+line);
	ALPHA=air*radiance.a;
}
