shader_type spatial;
render_mode ambient_light_disabled,specular_disabled,cull_disabled,fog_disabled;
uniform float twilight=.0;
uniform float zoom=1.;
varying vec3 proc;
varying vec3 n;
float fleck(vec3 p) {
	p=fract(p*vec3(.1136,.1324,.0973));
	p+=dot(p,p.yzx+29.15);
	return fract((p.x+p.y)*p.z);
}
void vertex() {
	proc=VERTEX;
	n=normalize((MODEL_MATRIX*vec4(NORMAL,.0)).xyz);
}
void fragment() {
	vec3 body=COLOR.rgb;
	float light=smoothstep(.78,.94,body.r)*(1.-smoothstep(.34,.55,body.b));
	float snow=smoothstep(.76,.9,body.b)*smoothstep(.68,.82,body.r);
	float sun=clamp(dot(normalize(n),normalize(vec3(-.51,.653,-.56))),.0,1.);
	float grit=fleck(floor(proc*8.31))-.51;
	float stain=fleck(floor(proc*vec3(4.,.135,4.)));
	float base=smoothstep(.04,4.5,proc.y);
	vec3 shadow=mix(vec3(.105,.155,.207),vec3(.091,.103,.142),twilight);
	body=mix(shadow,body,(.7+.34*sun)*(.745+.255*base));
	body+=vec3(.124,.067,.042)*sun-.045*twilight;
	body+=vec3(.089*grit-.077*smoothstep(.85,1.,stain))*smoothstep(1.8,6.,zoom);
	body=mix(body,vec3(.63,.722,.807)+.165*sun+.069*grit,snow*(.89-.13*twilight));
	body=mix(body,vec3(1.1,.72,.327)*(.94+.23*twilight),light);
	ALBEDO=pow(max(body,vec3(.02)),vec3(2.2));
	EMISSION=vec3(.408,.137,.013)*light;
}
void light(){
	float sun=clamp(dot(normalize(n),normalize(vec3(-.51,.653,-.56))),.0,1.);
	DIFFUSE_LIGHT+=mix(vec3(1.),vec3(.47,.543,.62)+vec3(.65,.58,.48)*ATTENUATION*(.763+.52*sun),smoothstep(3.,8.,zoom));
}
