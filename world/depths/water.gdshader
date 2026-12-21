shader_type spatial;
render_mode cull_disabled,unshaded;
uniform sampler2D grit:repeat_enable,filter_linear_mipmap_anisotropic;
uniform float beat;
uniform bool township;
varying vec3 place;
void vertex(){place=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}

// The reflection plane intersects the return tower and the quays on both
// sides of the cut. Perturb the reflection ray before finding the projection.
void fragment(){
	vec3 a=texture(grit,place.xz*vec2(.014,.114)+beat*vec2(.0094,.011)).rgb;
	vec3 b=texture(grit,place.xz*vec2(.037,.563)+beat*vec2(-.009,.02)+.043*a.br).rgb;
	vec3 c=texture(grit,place.xz*vec2(.106,.86)+beat*vec2(.021,.027)).rgb;
	vec3 normal=normalize(vec3((a.r-.49)*.237+(b.g-.5)*.2,1.,(b.b-.514)*.132+(c.r-.5)*.126));
	vec3 eye=normalize(place-CAMERA_POSITION_WORLD);
	vec3 r=reflect(eye,normal);
	float s=(-185.-place.z)/min(r.z,-.01);
	vec3 tower=place+s*r;
	float head=smoothstep(1.6,2.4,beat);
	float glow=(1.-smoothstep(8.,31.,abs(tower.x)))*(1.-smoothstep(148.,224.,tower.y));
	float levels=sin(tower.y*.245+1.674*sin(tower.y*.39))*.41+.55;
	vec3 sheen=vec3(.031,.081,.146)*(.53+.331*b.r);
	sheen+=vec3(1.18,.273,.037)*glow*(.18+head)*levels*(.14+.823*a.g);
	float side=abs(place.x)+r.x*39.;
	float pier=smoothstep(9.,38.,abs(side));
	sheen+=vec3(.351,.127,.011)*smoothstep(.431,.884,c.g+b.r*.26)*(.09+.72*pier)*(.31+.67*smoothstep(.0,4.1,beat));
	float edge=1.-smoothstep(2.7,17.,abs(place.z-21.));
	sheen*=.93-.341*edge;
	sheen+=vec3(.083,.151,.283)*smoothstep(.674,.94,b.g+c.r*.33);
	ALBEDO=sheen;
}
