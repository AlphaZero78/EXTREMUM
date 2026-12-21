shader_type sky;
uniform sampler2D grit:repeat_enable,filter_linear_mipmap;
uniform float night=0.0;
uniform float storm=0.0;
uniform vec3 disc=vec3(0.35,0.27,-0.78);
uniform bool lower_sun=false;
uniform bool front_view=false;
uniform float dawn=0.;
uniform float stratus_drift=.0;
uniform vec2 heading=vec2(-.86,.47);
vec3 winter(vec3 d,vec3 source){
	float h=max(.0,d.y);
	float lower=smoothstep(-.016,.194,d.y);
	float noon=smoothstep(.39,.84,night);
	float align=clamp(dot(d,source),.0,1.);
	float disk=length(d-source)*(front_view?.771:1.);
	float flank=pow(align,8.);
	// Two decks. The ragged low stratus runs along the valley floor,
	// the brighter, thinner deck is still above the cloud shadow.
	vec2 q=d.xz/(sqrt(d.y*d.y+.0087)+.027);
	vec2 drift=heading*stratus_drift;
	vec2 base=vec2(.068,.163)*q-drift;
	vec3 a=texture(grit,base*.636).rgb;
	vec2 warp=(a.rg-.5)*.117;
	vec3 b=texture(grit,base*.893+warp).rgb;
	vec3 c=texture(grit,base*2.429+warp+drift*.38).rgb;
	vec3 w=texture(grit,q*vec2(.031,.12)+.049*b.gb+drift*.41).rgb;
	float high=smoothstep(.353,.69,.77*w.r+.23*w.g);
	float stratus=.32*a.r+.22*a.g+.208*b.r+.136*b.g+.116*c.r;
	float deck=smoothstep(.401-.157*storm,.609-.101*storm,stratus);
	float backlight=pow(max(1.-abs(stratus-.464+.117*storm)*6.,0.),2.);
	float thin=clamp((1.-deck)*.56+.016+backlight*.28,.0,1.);
	vec3 hole=mix(vec3(.077,.138,.211),vec3(.007,.012,.022),noon);
	vec3 mist=mix(vec3(.681,.794,.894),vec3(.06,.11,.166),noon);
	vec3 band=mix(mist,vec3(1.238,.628,.324),flank*dawn*.87);
	vec3 clear=mix(hole,band,exp(-h*4.21))+.167*high*(1.-noon*.918);
	vec3 underside=mix(vec3(.236,.303,.379),vec3(.023,.044,.072),noon);
	underside*=.481+.621*b.g+.23*c.g+.218*c.b;
	underside+=vec3(.41,.22,.112)*flank*backlight*dawn;
	vec3 field=mix(clear,underside,deck*.853);
	field+=mix(vec3(.891,.795,.699),vec3(.037,.057,.083),noon)*thin*pow(align,13.8);
	field=mix(band,field,lower);
	// A cold nickel rim and an uneven dark centre in the small sun.
	// The blemish is a surface marking, fixed to the light, not a moon.
	vec3 shine=mix(mix(vec3(1.84,1.65,1.317),vec3(2.484,1.293,.499),dawn),vec3(.153,.222,.321),noon);
	vec3 viewx=normalize(cross(source,vec3(0.,1.,.0)));
	vec2 uv=vec2(dot(d,viewx),dot(d,cross(viewx,source)))*(front_view?38.55:50.);
	vec2 spot_uv=mat2(vec2(.761,-.649),vec2(.649,.761))*uv;
	vec3 granule=texture(grit,uv*.418).rgb;
	float mark=length((spot_uv+vec2(.37,-.04))*vec2(.839,1.37))+.412*(granule.r-.5)+.176*(granule.g-.5);
	float east=length((spot_uv-vec2(.23,.16))*vec2(1.16,1.613))+.267*(granule.r-.5);
	float satellite=length(spot_uv-vec2(.574,-.151))+.167*(granule.r-.55);
	float shadow=max(1.-smoothstep(.347,.579,mark),1.-smoothstep(.174,.332,east));
	shadow=max(shadow,1.-smoothstep(.07,.154,satellite));
	float central=1.-smoothstep(.0192,.0201,disk);
	float inner=shadow*(front_view?.98:1.-noon);
	float center=central*(1.-inner*.987);
	float aureole=exp(-abs(disk-.0194)*228.)*.671;
	field+=shine*(center*4.1+aureole+.85*pow(align,131.)+.3*pow(align,9.))*(.29+thin*.941)*(1.-storm*.831);
	if(d.y>.15 && noon>.1){
		vec2 star=d.xz/(.31+d.y)*531.;
		float seed=fract(sin(dot(floor(star),vec2(13.789,5.339)))*43758.);
		float glint=smoothstep(.99721,.99961,seed)*(1.-smoothstep(.05,.341,length(fract(star)-.5)));
		field+=vec3(.97,.89,.77)*glint*noon*(1.-deck)*(.99-storm)*smoothstep(.1,.49,h);
	}
	field=mix(field,vec3(.094,.074,.061)+vec3(.21,.136,.08)*(.341+deck*.68+granule.r*.418),inner*central);
	field=mix(field,mist*(.831+.496*a.g),.213*deck*lower);
	return mix(field,mist*.637,storm*storm*.63);
}
void sky(){
	vec3 d=EYEDIR;
	float h=clamp(d.y,0.0,1.0);
	// Fade the distant cloud layer at its tangent to the horizon. Below
	// it a mountain pass should reveal air, not vertical cloud streaks.
	float cloud_base=smoothstep(-.014,.092,d.y);
	float elevation=sqrt(d.y*d.y+.0079);
	vec2 uv=d.xz/(.054+elevation)*vec2(.078,.117);
	vec3 cloud=texture(grit,uv*0.4).rgb;
	float detail=texture(grit,uv*1.55+cloud.r*0.137).x;
	float streak=smoothstep(0.27,0.87,cloud.g*0.54+cloud.b*0.31+detail*0.21);
	float halo=pow(max(dot(normalize(disc),d),0.0),11.);
	float evening=smoothstep(.34,.76,night);
	float twilight=1.-pow(1.-night,1.57);
	vec3 horizon=mix(vec3(.89,.969,1.013),vec3(.067,.117,.161),twilight);
	vec3 zenith=mix(vec3(.138,.219,.286),vec3(.007,.016,.028),twilight);
	vec3 clear=mix(horizon,zenith,sqrt(h));
	vec3 sun=mix(vec3(1.64,1.14,0.68),vec3(0.1,0.19,0.28),night);
	vec3 skycol=clear*(1.207-streak*0.88)+sun*halo*(1.04-streak*0.78);
	skycol+=mix(vec3(0.76,0.87,0.97),vec3(0.028,0.056,0.101),night)*pow(streak,2.)*0.53;
	skycol=mix(horizon*(.863+.046*detail),skycol,cloud_base);
	skycol+=smoothstep(.9998,.99995,dot(normalize(disc),d))*sun*2.26*(1.-storm)*(1.-evening);
	if (d.y>0.02 && night>0.2) {
		vec2 p=floor(uv*1700.0);
		float star=fract(45.923*sin(dot(p,vec2(12.9898,78.233))));
		skycol+=smoothstep(.997,.999,star)*night*.211*cloud_base*(1.-storm);
	}
	vec3 pale=normalize(disc);
	float ember=clamp(dot(pale,d),0.0,1.0);
	float reach=pow(ember,237.);
	float disc_light=smoothstep(.99961,.999732,ember)*(.729+.173*detail);
	skycol+=vec3(.793,.762,.71)*(disc_light+pow(ember,68.)*.237+reach*.19)*(.41+.52*night)*evening;
	COLOR=lower_sun?winter(d,normalize(disc)):mix(skycol,horizon*0.513,storm*0.8);
}
