shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D grit : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float snow=0.9;
uniform bool resettling=false;
uniform vec2 streaming=vec2(-.88,.453);
uniform float horizon=.0;
uniform vec3 slant=vec3(.7,.3,-.6);
uniform float plot_grid=0.;
uniform float temperature_lens=0.;
uniform sampler2D footways: filter_linear,repeat_disable;
uniform sampler2D last_path: filter_linear,repeat_disable;
uniform float passage=1.;

uniform float dark=0.0;
varying vec3 pos;
varying vec3 up;
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	up=NORMAL;
}
float hash(vec2 p){
	vec3 p3=fract(p.xyx*vec3(.1031,.1030,.0973));
	p3+=dot(p3,p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}
float strip(float coord,float edge,float softness){return 1.-smoothstep(edge,edge+softness,abs(coord));}
float joints(vec2 uv,float width){
	vec2 a=abs(fract(uv)-0.5);
	vec2 aa=clamp(fwidth(uv)*0.62,vec2(0.002),vec2(0.5));
	vec2 q=smoothstep(vec2(0.5-width)-aa,vec2(0.5-width)+aa,a);
	return max(q.x,q.y)*(1.-smoothstep(0.17,1.12,length(aa)));
}
void fragment(){
	vec2 w=pos.xz;
	vec3 a=texture(grit,w*0.013+pos.y*0.0021).rgb;
	vec3 b=texture(grit,w*0.084).rgb;
	vec3 d=texture(grit,w*0.319).rgb;
	vec3 g=texture(grit,w*1.86).rgb;
	float range=length(VERTEX);
	float close=1.-smoothstep(26.,130.,range);
	float shade=.59+.247*a.g+.206*b.r+.183*d.b;
	float ax=min(min(abs(pos.x),abs(pos.x+19.)),min(abs(pos.x+53.),abs(pos.x+71.)));
	ax=min(ax,min(min(abs(pos.x+89.),abs(pos.x-28.)),min(abs(pos.x-76.),abs(pos.x-96.))));
	float az=min(min(abs(pos.z+41.),abs(pos.z+23.)),min(abs(pos.z),abs(pos.z-21.)));
	az=min(az,min(abs(pos.z-39.),min(abs(pos.z-57.),abs(pos.z-77.))));
	float dist=min(ax,az);
	float arterial=min(abs(pos.z),abs(pos.z-39.));
	float edge=max(abs(pos.x)/113.,abs(pos.z)/85.);
	float developed=(resettling?0.:1.)*(1.-smoothstep(.986,1.032,edge));
	float laneWidth=2.01+(1.-smoothstep(3.,3.3,arterial))*0.38;
	float road=(1.-smoothstep(laneWidth-0.17,laneWidth+0.28,dist+(d.b-0.5)*0.34))*developed;
	float path=(1.-smoothstep(3.18,3.45,dist))*(1.-road)*developed;
	float verge=strip(dist-laneWidth,0.085,0.12)*developed;
	float ruts=max(strip(ax-1.01+(a.g-0.5)*0.22,0.095,0.089),strip(az-1.01+(a.r-0.5)*0.26,0.085,0.089))*developed;
	vec2 along=(ax<az?vec2(pos.z,ax):vec2(pos.x,az));
	float diagonals=along.x*6.43+along.y*2.9;
	float tread=(.5+.5*cos(6.283*diagonals))*(1.-smoothstep(.29,.97,fwidth(diagonals)));
	// Wind scours alternating ridges in the lee of the road. Two frequency
	// bands follow the local sastrugi rather than repeating a flat noise map.
	vec2 breeze=mat2(vec2(.947,.321),vec2(-.321,.947))*w;
	vec3 windbed=texture(grit,breeze*vec2(.014,.092)+.068*b.rg).rgb;
	float hummock=smoothstep(.22,.74,.59*windbed.r+.41*b.g);
	float ripple=sin(breeze.y*5.64+3.11*windbed.r+1.24*b.b);
	float lip=strip(dist-laneWidth-.38+.317*(d.g-.5),.188,.425)*developed;
	vec2 flags=vec2(along.x*1.23,along.y*2.04);
	flags.x+=.5*mod(floor(flags.y),2.);
	float joint=joints(flags+d.rb*.009,0.026);
	float brick=hash(floor(flags));
	float crack=strip(d.y*0.48+b.x*0.35+g.r*0.17-.472,0.001,.005);
	float track=1.-smoothstep(1.86,2.34,min(abs(pos.z+54.),abs(pos.z+59.)));
	float rock=smoothstep(.043,.337,1.-up.y+b.g*.33-.164+a.b*.066);
	float drift=a.r*.51+b.b*.25+d.g*.24;
	float peak=clamp(pos.y*.006+.0,0.,.91);
	float depth=clamp(snow*1.04+peak+(drift-.52)*1.33+.154*(hummock-.5)+lip*.228*snow,0.,1.);
	float fill=smoothstep(0.052,.56,depth-.84*rock-.75*road-.35*ruts-.35*path-.56*track);
	float stones=b.g*.46+d.b*.54;
	vec3 mud=mix(vec3(.035,.038,.04),vec3(.121,.115,.097),stones);
	vec3 grass=mix(vec3(.073,.072,.048),vec3(.204,.183,.124),a.b);
	vec2 cliffUV=vec2(pos.x+pos.z,pos.y*2.7+pos.z*.157+pos.x*.103);
	vec3 strata=texture(grit,cliffUV*.027).rgb;
	vec3 slate=mix(vec3(.024,.042,.056),vec3(.218,.243,.255),.61*stones+.37*strata.g);
	float seam=.5+.5*sin(pos.y*1.39+pos.z*.173+pos.x*.126+3.3*strata.g+.59*b.r);
	float sweep=texture(grit,w*vec2(.0032,.0041)+vec2(pos.y*.0012,-.11)).g;
	float height_band=smoothstep(6.,44.,pos.y);
	// Coarse striation remains at landscape distance where gravel and
	// detail normals have already faded. Let snow settle in the gullies.
	float ridge=smoothstep(.26,.63,strata.r+.17*(b.g-.5));
	fill*=1.-.314*height_band*ridge*rock;
	shade*=1.+.247*(sweep-.47)+.117*height_band*(strata.g-.5);
	slate*=.86+.16*seam+.07*a.g;
	slate*=mix(.76,1.11,smoothstep(.28,.61,strata.b));
	vec3 base=mix(mix(grass,mud,road),slate,rock);
	vec3 slabs=vec3(.147,.149,.141)*(0.73+.42*brick+.18*(b.r-.5))*(1.-.54*joint*close);
	base=mix(base,slabs,path*(0.69+.31*close));
	base*=1.-road*(0.14+.27*close)*crack;
	base=mix(base,vec3(.031,.038,.044)*(.49+b.g+d.r*.6),developed*track);
	float patchiness=smoothstep(.32,.64,d.g*.54+g.r*.46);
	float snow_val=.19+.33*a.b+.28*b.r+.20*d.b;
	vec3 slush=mix(vec3(.163,.19,.228),vec3(.738,.815,.863),snow_val);
	slush*=.943+.114*hummock+.023*ripple*close;
	float dirty=road*.181+path*.14+verge*.125;
	slush=mix(slush,vec3(.172,.154,.125),dirty*(.32+1.1*d.r));
	vec3 color=mix(base,slush,fill)*shade;
	color=mix(color,vec3(.038,.036,.032)*(1.+b.r),ruts*(.51+.12*tread*close));
	color*=1.-.27*verge;
	// Alternating boot treads appear only on the footway, in snow.
	vec2 boot=vec2(along.x*1.53,along.y-laneWidth-0.56);
	float alternate=mod(floor(boot.x),2.)-.5;
	float stride=hash(vec2(floor(boot.x),floor((ax<az?pos.x:pos.z)*.1+.5)));
	boot.y+=.196*alternate+.38*(a.g-.5)+.042*(stride-.5);
	boot.x=(fract(boot.x)-.5)*.65+.064*(stride-.5);
	boot.x+=boot.y*(.17*alternate+.09*stride);
	float toe=length((boot-vec2(.045,0.))*vec2(10.07,17.42));
	float heel=length((boot+vec2(.091,.0))*vec2(17.8,20.94));
	float stamp=min(toe,heel);
	float footprint=(1.-smoothstep(.84,1.129,stamp))*path*fill*close*smoothstep(.285,.603,b.r);
	float lugs=cos(143.*boot.x+40.*abs(boot.y))*(1.-smoothstep(8.,24.,range));
	color*=1.-footprint*(.391+.074*lugs);
	float snowcrust=pow(max(.0,(g.b-.38)*1.6),6.);
	color+=vec3(.231,.272,.298)*fill*snowcrust*close*(1.-dark*.782);
	color*=.815+.235*d.r+.134*(g.g-.5);
	float haze=smoothstep(117.,488.,length(CAMERA_POSITION_WORLD-pos))*.728;
	float wind_bump=.0;
	float glaze=.0;
	float traffic=mix(.46,1.,COLOR.g);
	if(resettling){
		traffic=1.0;
		vec2 plot=(w*.5+vec2(53.625,21.625))/vec2(107.,62.);
		vec4 survey=texture(footways,plot);
		vec2 tremor=(a.gr-.5)*.029+(b.gr-.5)*.009+(d.gr-.5)*.0038;
		survey.g=texture(footways,plot+tremor).g;
		if(passage<.998){
			vec4 prev=texture(last_path,plot);
			prev.g=texture(last_path,plot+tremor).g;
			survey=mix(prev,survey,passage);
		}
		float mark=step(.0,plot.x)*step(.0,plot.y)*step(plot.x,1.)*step(plot.y,1.);
		float boots=smoothstep(.113,.94,survey.r+(.5-b.b)*.203)*mark;
		float beds=smoothstep(.147,.994,survey.g+(.5-a.b)*.12+(.5-b.r)*.197)*mark;
		// Packed silver snow in the open, oxide-rich silt where snow has been
		// cleared. Scale of the banks stays in metres through all zoom levels.
		vec2 crosswind=vec2(-.842,.539);
		vec2 wind_uv=vec2(dot(w,crosswind),dot(w,vec2(-crosswind.y,crosswind.x)));
		vec3 broad=texture(grit,w*vec2(.00471,.00614)+vec2(.271,.372)).rgb;
		vec3 coarse=texture(grit,wind_uv*vec2(.009,.035)+broad.gb*.097).rgb;
		vec3 slip=texture(grit,wind_uv*vec2(.016,.081)+coarse.rr*vec2(.016,.054)).rgb;
		vec3 flakes=texture(grit,wind_uv*vec2(.067,.267)+slip.rg*.026).rgb;
		float fold=coarse.r*.53+slip.r*.29+broad.r*.11+slip.g*.07;
		float lean=smoothstep(.359,.64,fold);
		float scud=smoothstep(.328,.651,.43*coarse.g+.311*slip.g+.19*slip.r+.069*flakes.r);
		float teeth=smoothstep(.36,.77,.53*slip.r+.47*flakes.r);
		float crest=pow(smoothstep(.212,.823,slip.r),2.);
		float lip_shadow=(1.-smoothstep(.0,.121,abs(fold-.421)))*(.42+.58*coarse.g);
		float dust=smoothstep(.618,.801,.352*b.g+.29*d.r+.22*g.r+.138*slip.g);
		float mottle=.211*(a.r-.5)+.122*(d.g-.5)+.063*(g.b-.5);
		float chipped=step(.69,d.b)*smoothstep(.41,.64,b.r)*smoothstep(.56,.74,g.g);
		float pack=smoothstep(.132,.653,snow+.717*(broad.r-.457)+.312*(coarse.r-.529)+.144*(coarse.g-.5)+mottle*.39);
		float bank_x=49.2-.115*w.y+2.37*sin(.043*w.y);
		float half_river=7.46+1.4*sin(.121*w.y+1.2)+1.12*sin(.055*w.y+.79);
		float shore=abs(w.x-bank_x)-half_river;
		float shore_blend=1.-smoothstep(.54,3.661,shore+1.89*(b.g-.5));
		float scour=smoothstep(-1.08,-.26,pos.y+(.5-b.g)*.381);
		vec3 stone=mix(vec3(.044,.048,.053),vec3(.146,.134,.112),smoothstep(.237,.633,.57*b.g+.26*d.r+.17*a.b));
		stone*=.873+.51*(d.b-.5)+.347*(g.g-.5);
		stone=mix(stone,vec3(.263,.237,.198),chipped*.61);
		vec3 snowlight=mix(vec3(.319,.403,.49),vec3(.721,.77,.849),.212+.287*lean+.219*scud+.168*broad.r);
		snowlight=mix(snowlight,vec3(.764,.818,.851),.173*crest+.134*teeth);
		snowlight*=.956+.204*mottle-lip_shadow*.079-.157*dust+.094*(flakes.b-.411)*close;
		vec3 crust=mix(stone,snowlight,pack);
		crust=mix(crust,mix(vec3(.036,.082,.115),vec3(.388,.511,.598),scour),shore_blend*(.453+.336*scour));
		// The last lorry reversed towards the baggage counter. The tyre
		// tracks diverge into the old road and disappear under fresh powder.
		float truck_axis=w.x+12.78+.181*(w.y+24.)+.0067*pow(abs(w.y+22.),2.);
		float service=abs(truck_axis+.096*(a.g-.5));
		float across=w.y-.94*sin(w.x*.045)+.909-.013*w.x;
		float lane=abs(across+.217*(a.g-.5));
		float route= (1.-smoothstep(18.,34.,abs(w.y+13.)))*smoothstep(-41.,-36.,w.y);
		float active_lane=(1.-smoothstep(32.,51.,abs(w.x+6.)))*(1.-smoothstep(.51,.714,broad.g));
		float tyre=(1.-smoothstep(.075,.198,abs(service-.869)+mottle*.49))*route;
		tyre=max(tyre,(1.-smoothstep(.079,.23,abs(lane-1.038)+mottle*.43))*active_lane);
		float load=max((1.-smoothstep(.911,1.531,service))*route,(1.-smoothstep(1.16,2.426,lane))*active_lane);
		float ragged=sin((w.y+truck_axis*.471*sign(truck_axis))*39.);
		tyre*=.37+.41*smoothstep(.232,.79,b.g+.181*flakes.r);
		tyre*=.32+.68*smoothstep(.18,.74,coarse.g*.714+.22*a.g);
		float slush=load*smoothstep(.291,.653,coarse.g*.46+.54*broad.r);
		float wall=smoothstep(.5,.97,survey.g)*mark;
		float heat=smoothstep(.41,.94,survey.b)*mark;
		float soot=smoothstep(.009,.551,beds+.272*mottle)*.73*mark;
		float trackbed=1.-smoothstep(1.39,3.04,min(abs(w.y+54.),abs(w.y+59.))+mottle*2.1);
		float split=.0;
		if(close>.01){
			float l=abs(service-.871);
			float pair=smoothstep(.128,.211,l)*(1.-smoothstep(.231,.332,l));
			split=pair*route*coarse.g*close;
		}
		float shove=clamp(max(boots*.692,max(beds*.539,slush*.364))+.12*soot+.077*heat,.0,1.);
		float torn=smoothstep(.217,.824,shove+.73*mottle+.17*(b.g-.5));
		float melted=clamp(tyre*(.773+.413*a.r+.146*ragged*close)+.702*torn+.094*boots+.063*shove,.0,1.);
		vec3 trample=mix(vec3(.19,.222,.251),vec3(.118,.111,.107),smoothstep(.19,.87,melted));
		trample=mix(trample,vec3(.113,.066,.039),.261*coarse.g+.194*soot);
		trample*=.76+.426*b.r+.349*(d.b-.5)+.482*(g.g-.5);
		vec3 trodden=mix(crust,vec3(.209,.227,.244),.417*shove+.27*tyre);
		vec3 under=mix(trodden,trample,melted);
		under+=snowlight*split*.193;
		under*=1.-.172*wall;
		// Alpha holds the fine route imprint. Solid white is unbroken ground.
		float indent=(1.-survey.a)*mark;
		under=mix(under,trample*.72,indent*(.29+.276*close));
		// A centre sample records a half-metre step. Infer the local track
		// from its neighbours so shoes and runner marks turn with the path.
		if(range<52. && boots>.01 && mark>.0){
			vec2 footprint_cell=floor(w*2.+.5);
			vec2 offset=w-footprint_cell*.5;
			ivec2 pixel=clamp(ivec2(footprint_cell)+ivec2(214,86),ivec2(1),ivec2(426,246));
			float at=1.-texelFetch(footways,pixel,0).a;
			float along_x=texelFetch(footways,pixel+ivec2(1,0),0).a+texelFetch(footways,pixel-ivec2(1,0),0).a;
			float along_y=texelFetch(footways,pixel+ivec2(0,1),0).a+texelFetch(footways,pixel-ivec2(0,1),0).a;
			float a1=texelFetch(footways,pixel+ivec2(1,1),0).a+texelFetch(footways,pixel-ivec2(1,1),0).a;
			float a2=texelFetch(footways,pixel+ivec2(-1,1),0).a+texelFetch(footways,pixel-ivec2(-1,1),0).a;
			float side=along_x<along_y?1.:0.;
			vec2 heading=vec2(side,1.-side);
			if(min(a1,a2)<min(along_x,along_y)-.032)heading=vec2(a1<a2?.707:-.707,.707);
			vec2 step_uv=vec2(dot(offset,heading),dot(offset,vec2(-heading.y,heading.x)));
			float flip_sign=mod(floor(dot(footprint_cell,heading)+.5),2.)-.5;
			float roll1=hash(footprint_cell);
			float runners=1.-smoothstep(.012,.043,abs(abs(step_uv.y)-.21));
			step_uv.y+=.177*flip_sign+.066*(roll1-.5);
			step_uv.x+=.053*(roll1-.5);
			float toeprint=length((step_uv-vec2(.047,.0))*vec2(10.32,18.91));
			float heelprint=length((step_uv+vec2(.087,.0))*vec2(17.64,21.63));
			float sole=min(toeprint,heelprint);
			float worn=smoothstep(.043,.311,at)*(.4+.6*boots)*(1.-smoothstep(19.,52.,range));
			float print1=(1.-smoothstep(.671,1.371,sole))*worn;
			float rim1=(1.-smoothstep(.0,.76,abs(sole-1.49)))*worn;
			runners*=worn*.289;
			under*=1.-.462*print1-.484*runners+.177*rim1;
			indent+=print1+ .83*runners-rim1*.187;
		}
		under=mix(under,stone*(.396+.317*d.r),trackbed*.903);
		float plateau=(1.-smoothstep(1.44,11.,abs(pos.y)))*(1.-smoothstep(1.20,1.59,edge));
		color=mix(color,under,plateau);
		float shore_line=(1.-smoothstep(.024,.16,abs(pos.y+1.027)));
		color+=vec3(.274,.33,.39)*shore_line*shore_blend*scour;
		vec3 eye=normalize(CAMERA_POSITION_WORLD-pos);
		float forward=pow(max(.0,dot(normalize(eye+slant),vec3(.0,1.,.0))),24.);
		float fleck=smoothstep(.71,.908,g.b+.08*flakes.r)*smoothstep(.38,.774,d.b);
		color+=vec3(.366,.453,.526)*fleck*(.37+forward*4.)*close*pack*(1.-dark*.93)*(1.-shove)*plateau;
		float pond=smoothstep(.309,.673,.56*coarse.g+.23*b.r+.209*d.g);
		glaze=clamp((.634*melted+.18*tyre+.11*heat+.186*shove)*(.44+.611*pond)+.38*shore_blend+split*.28,.0,1.)*plateau;
		wind_bump=plateau*(pack*(.035*lean+.012*scud+.0041*crest-.005*lip_shadow+.014*fold+.005*teeth-.005*dust)*(1.-shove)+.0041*(flakes.g-.5)-tyre*.017+.008*split-.013*indent+.006*chipped);
		float skiff=abs(dot(streaming,crosswind))*.17+.8;
		vec2 blowing=(wind_uv-vec2(dot(streaming,crosswind),dot(streaming,vec2(-crosswind.y,crosswind.x)))*TIME*1.76)*vec2(.0028,.107);
		float ice_dust=smoothstep(.53,.739,texture(grit,blowing+vec2(.112*broad.g,.036*coarse.r)).r);
		color+=plateau*pack*(1.-shove)*vec3(.027,.031,.034)*skiff*ice_dust*(.34+horizon);
		if(plot_grid>.0 && mark>.0){
			float gridline=joints(w*.5+vec2(.50),.016);
			color=mix(color,vec3(.51,.71,.99),gridline*.49*plot_grid);
		}
		if(temperature_lens>.0){
			heat=smoothstep(.0,.96,survey.b)*mark;
			vec3 cold=mix(vec3(.028,.092,.21),vec3(.049,.32,.51),heat*1.7);
			vec3 hot=mix(vec3(.61,.212,.066),vec3(1.,.547,.18),heat);
			color=mix(color,mix(cold,hot,smoothstep(.30,.65,heat))*(.74+.51*color.r),temperature_lens*.82);
		}
	}
	ALBEDO=mix(color*traffic,vec3(.262,.341,.399),haze);
	EMISSION=vec3(.132,.199,.254)*haze*(1.-dark*.82);
	ROUGHNESS=clamp(.89-road*(.11+.21*patchiness)-ruts*.22+(g.g-.5)*.17,.30,1.);
	SPECULAR=.229+.041*road-.087*fill;
	METALLIC=.009;
	if(resettling){
		SPECULAR=.177+.24*glaze;
		ROUGHNESS=clamp(.812-.541*glaze+.09*(b.g-.5),.181,.91);
		CLEARCOAT=.16*glaze;
		CLEARCOAT_ROUGHNESS=.30;
	}
	float bump=(g.b-.5)*.009+(d.g-.5)*.026+.03*b.r;
	bump+=path*(brick*.009-.019*joint)-footprint*.018-ruts*.02-.02*verge;
	bump+=fill*(.029*hummock+.0036*ripple+.047*lip-.00183*lugs*footprint);
	if(resettling)bump=.31*bump+wind_bump;
	vec3 u=dFdx(VERTEX), v=dFdy(VERTEX);
	vec3 rx=cross(v,NORMAL), ry=cross(NORMAL,u);
	float det=dot(u,rx);
	vec3 delta=sign(det)*(dFdx(bump)*rx+dFdy(bump)*ry)/max(.00000001,abs(det));
	NORMAL=normalize(NORMAL-delta*min(1.,.45/max(.001,length(delta)))*close);
}
