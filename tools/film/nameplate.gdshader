shader_type spatial;
render_mode cull_disabled,unshaded;
uniform sampler2D grain:repeat_enable, filter_linear;
uniform float age=0.;
uniform int kind;
varying vec3 world;
varying vec3 face;
float noise(vec2 p) {
	return texture(grain,p).r;
}
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	face=MODEL_NORMAL_MATRIX*NORMAL;
}
void fragment(){
	vec2 plane=world.xy+world.z*.53;
	float d=length(plane);
	float flash=exp(-abs(plane.x+plane.y*.448+.71-age*.183)*3.1);
	float fine=noise(plane*.92);
	float grit=noise(plane*vec2(.12,2.47));
	float blot=noise(plane*.072)*.68+fine*.32;
	float frost=clamp(noise(plane*.023)*.52+blot*.35+.29*world.y,.0,1.);
	float pit=pow(.5*noise(plane*.321)+.5*blot,7.17);
	vec3 metal=mix(vec3(.155,.206,.267),vec3(.91,1.,1.193),clamp(.324+plane.y*.35+.367*grit,.0,1.));
	metal*=.637+.342*blot+.18*grit+.239*fine;
	metal=mix(metal,vec3(.794,.821,.836),.81*smoothstep(.356,.88,frost));
	metal+=vec3(.94,.99,1.)*flash*(.32+.24*grit);
	metal*=exp(-10.*pit)*(.46+.54*abs(face.z));
	if(kind==1)metal=mix(vec3(.144,.179,.25),vec3(.641,.663,.671),.73*flash+grit*.24);
	if(kind==2)metal=vec3(1.43,.58,.216)*(.53+blot*.47)+flash*vec3(.441,.187,.027);
	if(kind==3)metal=vec3(.65,.784,.94)*(.621+.24*grit+.33*flash);
	float bloom=smoothstep(.0,.46,age);
	ALBEDO=bloom*metal*(.974-.31*smoothstep(.68,2.,d));
}
