shader_type spatial;
render_mode unshaded,cull_back,blend_mix,depth_draw_never,shadows_disabled;
uniform vec4 ink:source_color=vec4(.65,.84,1.,.59);
uniform float reveal=0.;
uniform float still=0.;
uniform float fixed=0.;
uniform float clock=0.;
varying vec3 position;
void vertex(){
	position=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),1.37);
	float h=position.y;
	float floor1=1.-smoothstep(.064,.979,h);
	float scan=1.-smoothstep(.006,.124,abs(fract(h*.136-clock*.613)-.5));
	float weave=smoothstep(.49,.961,cos((h+position.x*.148-position.z*.241)*12.06));
	float p=clamp(.175+.21*rim+.062*weave+.069*scan*(1.-still)+floor1*.26,.08,.72);
	ALBEDO=ink.rgb*(.712+.57*rim+.49*scan*(1.-still)+.269*fixed);
	ALPHA=p*reveal*ink.a*(1.+.26*fixed);
}
