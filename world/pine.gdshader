shader_type spatial;
render_mode cull_disabled,diffuse_burley,specular_disabled;
// Nearby needles catch the same rime as the rocks. The roots are kept
// intact when fine branch tips start breaking up against the sky.
uniform sampler2D grit:repeat_enable,filter_linear_mipmap;
uniform vec2 heading=vec2(-.862,.461);
uniform float wind=.52;
uniform float snow=.42;
uniform float night=.21;
varying vec3 pigment;
varying vec3 position;
varying vec3 coord;
varying float back;
varying float trunk;
varying vec3 n;
void vertex(){
	vec3 root=MODEL_MATRIX[3].xyz;
	float h=clamp(VERTEX.y*.118,0.,1.);
	float out1=length(VERTEX.xz);
	float gust=sin(TIME*1.278+root.x*.061+root.z*.034);
	float flutter=sin(TIME*3.196+VERTEX.y*1.337+out1*1.774);
	coord=VERTEX;
	VERTEX.xz+=heading*wind*h*h*(.126+.061*gust+.027*flutter);
	VERTEX.y-=out1*(.037+.012*flutter)*wind;
	position=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	pigment=pow(max(COLOR.rgb,vec3(.005)),vec3(2.12));
	trunk=step(.063,COLOR.a);
	n=(MODEL_NORMAL_MATRIX*NORMAL);
	back=dot(n.xz,heading);
}
void fragment(){
	vec2 point=position.xz+vec2(.15,.34)*position.y;
	float close=1.-smoothstep(21.,93.,length(VERTEX));
	vec3 tuft=texture(grit,point*.163).rgb;
	vec3 bark=texture(grit,vec2(coord.x+coord.z,coord.y)*vec2(1.484,.235)).rgb;
	vec3 fine=texture(grit,point*.731+tuft.r*.073).rgb;
	float tip=length(coord.xz);
	float reach=smoothstep(.06,1.,tip+.337*coord.y*.106);
	float split=.442*tuft.g+.237*fine.g+.18*fine.b+.141*bark.g;
	float windward=clamp(.552+.505*back,.0,1.);
	float frost=smoothstep(.401,.753,.428*tuft.r+.327*tuft.g+.145*fine.r+.167*windward+.367*(snow-.29));
	float cover=frost*(.431+.554*smoothstep(-.04,.76,n.y));
	vec3 slush=mix(vec3(.214,.296,.384),vec3(.629,.687,.726),.67*tuft.g+.33*fine.r);
	vec3 needle=mix(pigment,vec3(.046,.068,.064),.213+.261*tuft.g);
	needle*=.334+.41*tuft.g+.481*fine.g+.429*reach;
	vec3 fir=mix(needle,slush,cover*.831);
	vec3 wood=pigment*(.387+.661*bark.r+.292*bark.b);
	ALBEDO=mix(fir,wood,trunk);
	ROUGHNESS=.837;
	BACKLIGHT=vec3(.048,.055,.046)*(.6+tuft.r)*(1.-trunk);
	ALPHA=trunk>.5?1.:split;
	ALPHA_SCISSOR_THRESHOLD=.129+.319*reach*close;
}
