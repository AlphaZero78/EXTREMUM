shader_type sky;
uniform float seconds=0.;
uniform sampler2D grains:filter_linear,repeat_enable;
uniform vec3 centre=vec3(.042,.118,-1.);

float noise2(vec2 xy){
	vec2 u=fract(xy);
	u=u*u*(3.-2.*u);
	return texture(grains,(floor(xy)+u+.5)/512.).r;
}
float wave(vec2 p){
	float val=0.;
	float amp=.497;
	for(int k=0;k<9;k++){
		val+=amp*noise2(p);
		p=mat2(vec2(1.76,1.2),vec2(-1.2,1.76))*p+vec2(21.63,97.82);
		amp*=.514;
	}
	return val;
}
void sky(){
	vec3 ray=EYEDIR;
	vec3 sun=normalize(centre);
	float height=clamp(ray.y,0.,1.);
	float delta=length(ray-sun);
	vec2 dir=ray.xz/(max(.0,ray.y)+.144);
	vec2 current=(dir+vec2(-seconds*.019,seconds*.002)+vec2(.41,1.766))*1.9;
	float l=wave(current*vec2(1.,.35)+.87);
	float mist=wave(current*vec2(1.7,.65)+vec2(.45*l,1.56*l)+seconds*.002)*.67+.33*l;
	float cirrus=wave(current*vec2(3.82,2.33)+.8*l);
	float sheet=smoothstep(.33,.66,mist+.07*cirrus+.14*(1.-smoothstep(.0,.08,height))-.18*exp(-delta*17.));
	float cover=smoothstep(.25,.74,mist+.39*(cirrus-.5));
	float thickness=.11+.73*sheet+.22*cover;
	float cloud=exp(-max(.0,thickness-.03)*2.2);
	float rim=clamp((sheet-cover)*1.22+.4,0.,1.);
	vec3 blue=mix(vec3(.334,.384,.419),vec3(.036,.097,.166),smoothstep(.0,.39,height));
	vec3 steel=mix(vec3(.021,.042,.066),vec3(.375,.424,.446),cloud);
	float close=exp(-delta*7.);
	vec3 sky=mix(blue,steel,smoothstep(.03,.93,cover));
	vec3 fire=vec3(1.07,.77,.481);
	sky+=fire*(.657+.14*cirrus)*close*(.07+1.21*cloud);
	sky+=vec3(.124,.12,.103)*rim*(.2+.8*cloud);
	sky=mix(vec3(.305,.319,.328),sky,smoothstep(.0,.096,ray.y+.021));
	float core=1.-smoothstep(.022,.02238,delta);
	vec2 f=(ray.xy-sun.xy)*44.;
	float bruise=1.-smoothstep(.137,.22,length(f*vec2(.87,1.12)-vec2(.075,.12))+(wave(f*12.)-.5)*.3);
	float gas=.79+.09*wave(f*13.)-.52*bruise;
	vec3 disk=vec3(2.96,2.58,2.01)*gas;
	disk*=1.-.59*cover;
	disk*=1.-.28*smoothstep(2.66,9.,seconds);
	sky=mix(sky,disk*.68,core)+close*exp(-delta*27.)*fire*.16;
	sky+=vec3(.084,.046,.024)*exp(-abs(ray.y-sun.y)*172.)*close;
	COLOR=sky;
}
