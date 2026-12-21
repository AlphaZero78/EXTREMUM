shader_type spatial;
render_mode cull_disabled;
uniform sampler2D pigment : source_color, filter_linear, repeat_disable;
uniform sampler2D backing : source_color, filter_linear, repeat_disable;
uniform sampler2D fibres : repeat_enable, filter_linear;
uniform int leaf;
uniform float turn;
uniform bool cut_ticket;
varying float trough;

void vertex() {
	float u=UV.x;
	float width=1.83;
	trough=0.;
	if(leaf==1){
		float corner=sin(turn*3.14159265);
		float a=(turn+.071*corner*(.64-UV.y))*3.14159265;
		float b=corner*(-.992+.064*cos(UV.y*6.28));
		float theta=a-.52*b;
		float arc=max(.001,u)*width;
		float chord=max(.00001,abs(b*u*.5));
		arc*=sin(chord)/chord;
		float pitch=theta+b*u*.5;
		VERTEX.x=arc*cos(pitch)-width*.5;
		VERTEX.y+=arc*sin(pitch)+.006*UV.y;
		float angle=theta+b*u;
		NORMAL=vec3(-sin(angle),cos(angle),.195*corner*u);
		trough=(1.-smoothstep(.0,.074,u))*.54;
	}
	if (leaf>=1) {
		float at_spine=1.-smoothstep(.0,.136,leaf==3?1.-u:u);
		VERTEX.y+=.0017*sin(41.*u+24.*UV.y)+.0014*cos(UV.y*19.)+.003*cos(u*17.-UV.y*6.4)+.013*sin(UV.y*3.14159);
		VERTEX.y-=.027*at_spine;
		trough+=.238*at_spine;
	}
}
void fragment(){
	vec2 p=UV;
	vec3 ink=texture(pigment,p).rgb;
	if(!FRONT_FACING && leaf==1)ink=texture(backing,vec2(1.-p.x,p.y)).rgb;
	if(leaf==-1 && length(p-.5)>.50)discard;
	if(cut_ticket && distance((p-vec2(.864,.526))*vec2(1.51,.671),vec2(.0))<.038)discard;
	float fibre=texture(fibres,p*vec2(2.9,4.61)).r;
	float pulp=texture(fibres,p*vec2(.13,.112)).r;
	float old=texture(fibres,p*vec2(.047,.036)).r;
	float margin=min(min(p.x,p.y),min(1.-p.x,1.-p.y));
	float scorch=exp(-margin*36.)*(.31+old*.36);
	float grain=(.62*fibre+.28*pulp+.15*old)-.5;
	ALBEDO=ink*(.97-trough+.27*grain)*mix(vec3(1.),vec3(.71,.459,.25),scorch);
	ROUGHNESS=.73+.17*pulp;
	SPECULAR=.21;
	NORMAL_MAP=normalize(vec3(dFdx(grain)*.29,dFdy(grain)*.29,1.))*.5+.5;
}
