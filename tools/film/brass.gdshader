shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grit:repeat_enable, filter_linear;
uniform float flame=1.;
varying vec3 p;
varying vec3 face;
void vertex(){
	p=VERTEX;
	face=abs(NORMAL);
}
float surface(vec2 v){return texture(grit,v).r;}
void fragment(){
	vec2 u=p.xz;
	if(face.y<face.x || face.y<face.z)u=face.x>face.z?p.zy:p.xy;
	float code=COLOR.a;
	float base=surface(u*.047);
	float grain=surface(u*1.13);
	float patina=surface(u*.023);
	float mark=surface(vec2(u.x*.11-u.y*.156,u.y*2.1));
	float gloss=.34;
	float metal=.71;
	vec3 finish=pow(max(COLOR.rgb,vec3(.001)),vec3(2.04));
	if(abs(code-.77)<.015){
		vec2 cut=vec2(u.x*.00132,u.y*.027);
		float vein=surface(cut+base*.00086);
		float rings=.37*surface(4.*cut+base*.00166)+.47*vein+.16*surface(21.*cut);
		vec3 wood=mix(vec3(.42,.235,.16),vec3(1.2,.965,.806),rings);
		finish*=wood*(.67+.38*grain+.22*patina);
		finish*=.791+.39*smoothstep(.21,.52,mark);
		gloss=.45+.21*grain;
		metal=.046;
	}else if(abs(code-.5)<.044){
		finish*=.536+.23*base+.3*grain+.36*patina;
		gloss=.68+.22*grain;
		metal=.018;
	}else if(abs(code-.3)<.037){
		finish*=.353;
		gloss=.148;
		metal=.48;
	}else if(abs(code-.6)<.027){
		EMISSION=vec3(2.9,1.27,.256)*flame*((.91+.17*base));
		gloss=.15;
		metal=.19;
	}else if(abs(code-.2)<.016){
		EMISSION=vec3(6.5,3.11,.671)*flame;
		gloss=.22;
		metal=.0;
	}else{
		float stain=smoothstep(.54,.79,base*.48+grain*.26+patina*.26);
		float scratch=smoothstep(.832,.965,mark)*base;
		finish=mix(finish,vec3(.116,.089,.043),stain*.79);
		finish*=.74+.28*grain+.34*base;
		finish+=vec3(.48,.361,.23)*scratch;
		gloss=.199+.13*mark+.236*stain;
		metal=.779-.21*stain;
	}
	ALBEDO=finish;
	ROUGHNESS=gloss;
	METALLIC=metal;
	SPECULAR=.45;
	float detail=grain+.24*mark;
	NORMAL_MAP=normalize(vec3(dFdx(detail)*.127,dFdy(detail)*.166,1.))*.5+.5;
}
