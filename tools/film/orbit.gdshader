shader_type canvas_item;
render_mode unshaded;
uniform sampler2D turbulence: repeat_enable, filter_linear;
uniform sampler2D land: repeat_enable, filter_linear_mipmap;
uniform sampler2D lights: repeat_enable, filter_linear_mipmap;
uniform float seconds;
uniform float aspect;

float hash21(vec2 p){
	vec3 p3 = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	p3+=dot(p3,p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}

float noise3(vec3 p){
	vec3 k=floor(p);
	vec3 f=fract(p);
	f=f*f*(3.-2.*f);
	vec2 uv=(k.xy+f.xy+k.z*vec2(37.,17.)+.5)/512.;
	return mix(texture(turbulence,uv).r,texture(turbulence,uv+vec2(37.,17.)/512.).r,f.z);
}

float cellular(vec3 p){
	float n=0.;
	float peak=0.;
	vec3 q=floor(p);
	for(int i=-1;i<=1;i++){
		for(int j=-1;j<=1;j++){
			vec3 cell=q+vec3(float(i),float(j),0.);
			vec3 diff=p-cell-vec3(hash21(cell.xy),hash21(cell.yx+7.),.4);
			peak=max(peak,1.-dot(diff.xy,diff.xy));
		}
	}
	return max(0.,peak);
}

float fbm(vec3 p){
	mat3 m=mat3(vec3(.00,.8,.6),vec3(-.80,.36,-.48),vec3(-.6,-.48,.64));
	float amp=.5;
	float n=0.;
	for(int i=0;i<7;i++){
		n+=amp*noise3(p);
		p=m*p*2.065+vec3(53.1,22.3,10.3);
		amp*=.514;
	}
	return n;
}

vec3 stars(vec2 p){
	vec3 sum=vec3(0.);
	for (int i=0;i<3;i++){
		vec2 q=p*(float(i)*91.+48.)+float(i)*47.;
		vec2 id=floor(q);
		float density=hash21(id*.719);
		vec2 d=fract(q)-.18-.64*vec2(hash21(id),hash21(id+14.));
		float spark=smoothstep(.986,.999,density);
		float lum=exp(-dot(d,d)*mix(155.,44.,float(i)*.5))*spark;
		sum+=mix(vec3(.73,.83,1.),vec3(1.,.86,.62),hash21(id+.7))*lum*pow(.46,float(i)+1.);
	}
	return sum;
}

vec3 chromosphere(vec2 q,float s){
	float t=s-9.;
	float closeup=smoothstep(3.7,7.84,t);
	float radius=mix(.326,.497,smoothstep(-1.,4.,t))+.56*closeup;
	vec2 c=mix(vec2(-.137,.007),vec2(.175,-.32),closeup);
	vec2 uv=(q-c)/radius;
	float r=length(uv);
	float ang=atan(uv.y,uv.x);
	vec3 j=vec3(cos(ang),sin(ang),.036*t);
	float torches=pow(fbm(j*8.2+vec3(0.,0.,.075*t)),2.);
	float fine=fbm(j*43.+vec3(.0,t*.05,r*10.)+torches*3.77);
	float edge=1.+(fine-.47)*.006;
	float distance_out=max(.0,r-edge);
	float ring=exp(-distance_out*34.);
	vec2 radial=vec2(ang*47.,r*11.-t*.06);
	float ray=fbm(vec3(radial*vec2(1.8,.5),t*.17));
	vec3 outc=vec3(.012,.014,.023)+stars(q)*.154;
	outc+=vec3(.99,.267,.044)*(.26+.56*torches)*exp(-1.*distance_out*(4.2-1.9*ray));
	outc+=vec3(1.,.57,.179)*ring*(.185+.89*fine*fine)*(1.+.77*torches);
	float limb=(.07+torches*.32)*(.45+fine*.61);
	float flare=pow(clamp(1.-distance_out/limb,0.,1.),1.46);
	float curl=fbm(j*17.+vec3(.0,t*.14,r*39.)+ray*1.83);
	outc+=flare*vec3(1.,.46,.078)*(.22+1.3*smoothstep(.34,.74,curl));
	// Magnetic loops seen edge-on above the solar limb.
	for(int k=0;k<7;k++){
		float offset=-2.91+float(k)*.9065+sin(float(k)*114.1)*.26;
		vec2 mark=vec2(cos(offset),sin(offset));
		vec2 tangent=vec2(-mark.y,mark.x);
		vec2 local=vec2(dot(uv,tangent),dot(uv,mark)-.93);
		float d0=.132+.092*hash21(mark);
		local.x+=sin(26.*local.y+t*.6)*.007;
		float dw=length(local*vec2(.97,.78))-d0;
		float band=exp(-abs(dw+.064*(curl-.5))*154.)+exp(-abs(dw-.016+.061*(ray-.5))*244.);
		outc+=vec3(1.,.42,.08)*band*smoothstep(.05,.14,local.y)*(.22+.36*curl);
	}
	if(r<edge+.004){
		vec3 pos=normalize(vec3(uv,sqrt(max(.0,1.-dot(uv,uv)))));
		float twist=.23+t*(.078-.024*pos.y*pos.y);
		pos.xz=mat2(vec2(cos(twist),sin(twist)),vec2(-sin(twist),cos(twist)))*pos.xz;
		float field=fbm(pos*3.75+vec3(.09*t,.0,.15));
		float knots=fbm(pos*11.+vec3(.03*t,2.,.02*t));
		vec3 tide=pos+.083*vec3(knots,field,knots-field);
		float heat=fbm(tide*44.+vec3(.09*t,.14*t,0.));
		float boiling=fbm(tide*156.+vec3(.0,.0,.37*t));
		float grain=cellular(tide*vec3(187.,193.,171.)+t*.33);
		float flecks=fbm(tide*274.+boiling*2.);
		float flux=field*.63+knots*.25+.12*heat;
		float threshold=mix(.718,.475,smoothstep(.32,7.68,t));
		// An old umbra dissipates even as new ones spread at other latitudes.
		float mark=length((pos-vec3(.13,.09,.986))*vec3(.84,1.12,1.))-.212*(1.-smoothstep(.35,3.77,t));
		float delta=min((threshold-flux)*2.4,mark+.31*(.47-knots)+.18*(heat-.5)+.144*(field-.55));
		float plume=clamp(.52+.67*(heat-.41)+.56*(boiling-.5)+.4*(flecks-.46)+.32*(grain-.75),.03,1.4);
		float temp=plume*(.61+.28*sqrt(max(0.,1.-r*r)));
		float scar=smoothstep(-.106,.036,delta+(boiling-.5)*.051);
		float flame=smoothstep(-.01,.036,delta)*(1.-smoothstep(.02,.13,delta));
		vec3 core=vec3(.066,.032,.026)+vec3(.48,.172,.025)*(.3*plume+.14*boiling)*smoothstep(-.44,.0,delta);
		vec3 gold=mix(vec3(.69,.134,.027),vec3(1.47,.966,.462),pow(max(temp,.01),.93));
		gold+=flame*vec3(.42,.36,.19)*plume;
		gold*=.71+.29*sqrt(max(.0,1.-r));
		vec3 photosphere=mix(core,gold,scar);
		photosphere+=vec3(1.,.48,.12)*(.35+.36*fine)*exp(-abs(1.-r)*133.);
		outc=mix(photosphere,outc,smoothstep(edge-.002,edge+.003,r));
	}
	outc+=vec3(.12,.043,.022)*exp(-r*1.85);
	outc*=1.-.28*smoothstep(5.84,8.,t);
	return outc;
}

vec2 geo(vec3 sphere,float t){
	float incl=-.264;
	sphere.yz=mat2(vec2(cos(incl),sin(incl)),vec2(-sin(incl),cos(incl)))*sphere.yz;
	return vec2(.791+atan(sphere.x,sphere.z)/6.283185+.0064*t,.5-asin(clamp(sphere.y,-1.,1.))/3.14159265);
}

float vapour(vec3 p,float t){
	vec3 u=p*7.+vec3(.011*t,2.,1.);
	float a=fbm(u);
	float b=fbm(u*1.78+3.);
	vec3 turbulence3=vec3(.34-a,b-.5,.07-.18*b);
	float cirrus=fbm((u+turbulence3*2.08)*vec3(3.5,10.,5.))*.46;
	float fog=fbm((u+turbulence3)*3.5)*.36+.18*a;
	return smoothstep(.433,.735,fog+cirrus);
}

vec3 globe(vec2 q,float t){
	float v=.5+.5*sin(t*.35-.7);
	float radius=1.084+.044*t;
	vec2 origin=vec2(.258-.021*t,-radius+.156+.015*t);
	vec2 p=(q-origin)/radius;
	float r=length(p);
	vec2 axis=vec2(-.38-.088*v,.926);
	axis=normalize(axis);
	vec2 disc=origin+axis*radius+axis*(.085-.0185*t);
	float focus=length(q-disc);
	float sunset=(1.-smoothstep(3.54,6.82,t));
	float halfday=smoothstep(.138,1.,dot(normalize(p),axis));
	vec3 space=vec3(.009,.013,.028)+.67*stars(q+origin*.012);
	vec3 col=space;
	float distance_out=max(0.,r-1.);
	vec3 light=normalize(vec3(axis,-1.12-.119*t));
	if(r<=1.){
		vec3 sn=vec3(p.x,p.y,sqrt(max(.0,1.-r*r)));
		vec2 atlas=geo(sn,t);
		vec3 ground=texture(land,atlas).rgb;
		float street=texture(lights,atlas).r;
		float coast=smoothstep(.0,.23,ground.b-ground.g);
		float sun=dot(sn,light);
		float warm=smoothstep(-.32,.38,sun);
		float day=smoothstep(-.081,.335,sun);
		float horizon=pow(1.-sn.z,3.8);
		float haze=pow(1.-sn.z,1.53);
		float cirrus=vapour(sn,t);
		float shade=vapour(normalize(sn+light*.023),t);
		float grad=clamp(.81+1.74*(cirrus-shade),.29,1.4);
		float detail=noise3(sn*721.)*.61+.39*noise3(sn*452.);
		vec3 tint=mix(vec3(.245,.404,.679),vec3(1.02,.91,.84),warm);
		vec3 ocean=mix(ground*.68,vec3(.029,.073,.15)+.187*ground,coast);
		vec3 darkland=.23*ocean*vec3(.25,.38,.55);
		vec3 night=darkland+vec3(.016,.027,.059);
		float electric=pow(max(.0,street-.013),.76)*(1.64+.56*detail);
		night+=vec3(1.28,.766,.294)*electric*(1.-.75*cirrus);
		vec3 earth=mix(night,ocean*vec3(.85,.94,1.04)*(.67+.42*sun)*(.94-.56*shade),day);
		vec3 clouds=tint*mix(vec3(.098,.132,.25),vec3(.82,.974,1.13),max(day,.35*warm))*grad;
		earth=mix(earth,clouds*(.81+.3*detail),cirrus*mix(.49,.91,day));
		vec3 scatter=mix(vec3(.047,.127,.242),vec3(.254,.557,.871),warm)*(.34+.7*day);
		col=mix(earth,scatter,haze*.74);
		col+=vec3(.19,.45,.71)*horizon*(.12+.74*warm);
		col+=vec3(.967,.46,.165)*pow(halfday,92.)*exp(-abs(r-.944)*46.)*(.166+.34*cirrus)*sunset;
	}
	float rim=exp(-abs(r-1.004)*178.);
	vec3 shell=vec3(.075,.286,.712)*(.47+.46*halfday);
	col+=shell*rim*(.53+.52*sunset);
	col+=vec3(.39,.688,1.)*(.35+.64*pow(halfday,7.))*exp(-abs(r-.999)*492.);
	col+=vec3(.121,.232,.433)*exp(-abs(r-1.)*38.)*(.15+.6*halfday);
	col+=vec3(1.,.71,.46)*pow(halfday,114.)*exp(-abs(r-1.)*51.)*(.63*sunset);
	float visible=sunset*(1.-smoothstep(.003,.011,1.-r));
	col+=vec3(1.36,.946,.672)*visible*(1.-smoothstep(.012,.014,focus));
	col+=vec3(1.,.663,.379)*visible*(.84*exp(-focus*22.)+.39*exp(-focus*6.));
	col+=vec3(1.,.84,.55)*exp(-abs(q.y-disc.y)*166.)*exp(-abs(q.x-disc.x)*4.)*.37*sunset;
	return col;
}

void fragment(){
	vec2 q=(UV-.5)*vec2(aspect,-1.);
	vec3 rgb;
	if(seconds<17.)rgb=chromosphere(q,seconds);
	else rgb=globe(q,seconds-17.);
	COLOR=vec4(max(vec3(0.),rgb),1.);
}
