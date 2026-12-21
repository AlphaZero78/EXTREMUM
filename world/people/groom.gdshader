shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// UV is millimetres across and along a lock. UV2 identifies the surface
// and its unique strand pattern. Coverage is entirely opaque geometry.
instance uniform vec3 expression : instance_index(2)=vec3(0.);
instance uniform vec3 up_axis : instance_index(3)=vec3(0.,1.,0.);
instance uniform vec3 side_axis : instance_index(4)=vec3(1.,0.,0.);
instance uniform vec4 labial : instance_index(8)=vec4(0.);
varying vec3 pigment;
varying vec3 fibre_view;
varying vec3 response;

float hash_fibre(float x) {
	float q = fract(x * .1031);
	q *= q + 33.33;
	q *= q + q;
	return fract(q);
}

float fibres(float x) {
	float lo = floor(x);
	float f = fract(x);
	return mix(hash_fibre(lo),hash_fibre(lo+1.),f*f*(3.-2.*f)) - .5;
}

void vertex() {
	// Same action and axes as the adjacent lip, with roots weighted
	// from the neutral skin during the offline head fitting.
	if(CUSTOM0.w>.5){
		float dir=2.*CUSTOM0.z-1.;
		float jaw=(CUSTOM0.x*1.36-.3)*expression.z;
		float corner=1.25*CUSTOM0.y*(expression.x*(.969+.044*dir)+labial.y*dir);
		vec3 forward=normalize(cross(up_axis,side_axis));
		VERTEX+=.001*(up_axis*(-6.98*jaw+4.27*corner)+side_axis*dir*2.67*corner-.73*jaw*forward);
	}
	pigment = pow(max(vec3(.001),COLOR.rgb),vec3(2.12));
}

void fragment() {
	vec3 n = dot(NORMAL,VIEW) >= 0. ? NORMAL : -NORMAL;
	vec2 u = dFdx(UV);
	vec2 v = dFdy(UV);
	vec3 dx = dFdx(VERTEX);
	vec3 dy = dFdy(VERTEX);
	// Recover the signed direction of a strand after skeletal deformation.
	// A degenerate UV footprint disables the directional highlight.
	vec3 along = (dy*u.x - dx*v.x) * sign(u.x*v.y - u.y*v.x);
	along -= n * dot(along,n);
	float m = dot(along,along);
	vec3 t = along * inversesqrt(max(m,1.e-21));
	float stable = smoothstep(1.e-19,1.e-15,m);
	vec3 b = cross(n,t);
	float footprint = length(vec2(u.x,v.x)) + .027*length(vec2(u.y,v.y));
	float phase = UV2.y*287.3;
	float grain = UV.x + .17*sin(.11*UV.y+phase) + .25*sin(.046*UV.y-.35*phase);
	// Attenuate each frequency band independently under minification. A
	// moving camera should see coherent locks without noisy bright points.
	float broad = fibres(grain*.71+phase) * (1.-smoothstep(.6,2.4,footprint));
	float fine = fibres(grain*3.62+phase) * (1.-smoothstep(.128,.57,footprint));
	float silk = fibres(grain*8.84-phase) * (1.-smoothstep(.05,.21,footprint));
	float flick = fibres(grain*1.43-.23*phase+.009*UV.y)*(1.-smoothstep(.241,.93,footprint));
	float tone = .284*broad + .42*fine + .342*silk+.192*flick;
	float kind = floor(UV2.x + .5);
	bool brass = kind == 4.;
	bool cloth = kind == 5.;
	bool bed = kind == 0.;
	bool short_hair = kind == 3.;
	float strand = bed ? .46 : (short_hair ? .68 : 1.);
	float sheen = COLOR.a*strand*stable;
	if (brass || cloth) {
		tone *= .31;
		sheen = 0.;
	}
	fibre_view = t;
	response = vec3(sheen*(1.+.38*tone), .067+.051*broad, kind);
	NORMAL = normalize(n + b*strand*stable*(.077*broad+.057*fine+.031*silk));
	ROUGHNESS = brass ? .43 : (cloth ? .84 : (.817-.18*sheen-.053*tone));
	METALLIC = brass ? .72 : 0.;
	SPECULAR = brass ? .52 : .16+.081*sheen;
	ALBEDO = pigment*(1.+tone*strand)*(brass||cloth ? vec3(1.) : vec3(.889,.929,.998));
}

void light() {
	const float INV_PI = .318309886;
	vec3 irradiance = LIGHT_COLOR*ATTENUATION*INV_PI;
	float ndl = dot(NORMAL,LIGHT);
	vec3 half_dir = (LIGHT+VIEW)*inversesqrt(max(.00001,dot(LIGHT+VIEW,LIGHT+VIEW)));
	if (response.z >= 3.5) {
		float spec = pow(max(0.,dot(NORMAL,half_dir)),39.);
		DIFFUSE_LIGHT += irradiance*max(0.,ndl);
		SPECULAR_LIGHT += irradiance*spec*max(0.,ndl)*(response.z<4.5 ? vec3(.32,.22,.13) : vec3(.018));
	} else {
		float wrap = max(0.,(ndl+.168)*.85616);
		float nh = max(0.,dot(NORMAL,half_dir));
		float th = dot(fibre_view,half_dir);
		float shift = response.y*nh;
		// A soft surface lobe and a wider, warm, offset internal reflection.
		// Both turn with the groom and broaden at the edges of the strand.
		float lobe_a = exp(-29.*(th+shift)*(th+shift));
		float lobe_b = exp(-10.3*(th-1.89*shift)*(th-1.89*shift));
		float grazing = 1.-max(0.,dot(NORMAL,VIEW));
		float through = max(0.,-ndl)*grazing*grazing*response.x;
		vec3 glint = vec3(.032,.031,.03)*lobe_a + vec3(.015,.011,.009)*lobe_b;
		glint *= (.51+.54*nh)*(.35+.65*wrap)*response.x;
		glint += through*vec3(.019,.013,.009);
		DIFFUSE_LIGHT += irradiance*wrap;
		SPECULAR_LIGHT += irradiance*glint;
	}
}
