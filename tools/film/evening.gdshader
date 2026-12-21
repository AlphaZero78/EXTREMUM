shader_type sky;
uniform sampler2D grit:repeat_enable,filter_linear;
uniform float age;
float density(vec2 u){
	vec2 p=fract(u);
	p=p*p*(3.-2.*p);
	return texture(grit,(floor(u)+p+.5)/512.).r;
}
float cloud(vec2 p){
	float total=.0;
	float strength=.469;
	for(int i=0;i<8;i++){
		total+=density(p)*strength;
		p=mat2(vec2(1.7,.97),vec2(-.97,1.7))*p+1.073;
		strength*=.552;
	}
	return total;
}
void sky(){
	vec2 v=EYEDIR.xy/abs(EYEDIR.z+.0001);
	vec2 uv=v*vec2(7.3,14.)+vec2(15.4-age*.033,2.8);
	float wind=cloud(uv);
	float wind2=cloud(uv*2.23+1.2*wind-age*.049);
	float glow=exp(-length(v*vec2(3.28,5.57)));
	float mask=pow(clamp(.54*wind+.46*wind2,0.,1.),2.22)*(.12+glow*1.91);
	vec3 sky=mix(vec3(.0013,.0021,.0052),vec3(.054,.09,.14),mask);
	vec3 fire=vec3(.281,.137,.058)*exp(-abs(v.y-.129)*52.)*exp(-abs(v.x)*18.);
	COLOR=(sky+.075*fire)*(1.-.43*smoothstep(2.6,7.,age));
}
