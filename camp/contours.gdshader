shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled, fog_disabled;
uniform sampler2D relief:filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D rock:filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D borders:filter_nearest,repeat_disable;
// x exploration, y current/hover, z settlement or access type, w in motion
uniform vec4 districts[21];
uniform float light_angle=0.;
uniform float thaw=.35;
uniform float gale=.12;
uniform float twilight=.0;
uniform float clock=0.;
uniform float scales=1.;
uniform vec2 overlay=vec2(0.);
uniform vec4 basin=vec4(0.);
uniform float coast=0.;
varying vec3 local;
float hash(vec2 st) {
	vec3 p=fract(vec3(st.xyx)*vec3(.1499,.1713,.1107));
	p+=dot(p,p.yzx+39.33);
	return fract((p.x+p.y)*p.z);
}
float fb(vec2 p) {
	vec2 f=fract(p),i=floor(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0)),f.x),
		mix(hash(i+vec2(0.,1)),hash(i+vec2(1.)),f.x),f.y);
}
float cloud(vec2 p) {
	mat2 turn=mat2(vec2(.75,.67),vec2(-.67,.75));
	return fb(p)*.51+fb(turn*p*2.36)*.28+fb(p*5.99)*.137+fb(turn*p*16.22)*.072;
}
void vertex() {
	UV=vec2(.5)+VERTEX.xz/vec2(2304.,1536.);
	VERTEX.y=textureLod(relief,UV,0.).r*182.;
	local=VERTEX+vec3(820.,0.,520.);
	if(basin.w>.0) {
		// A shallow approach cut in the near-field mesh leaves the
		// reception buildings visible at the lower camera angle.
		vec2 q=local.xz-basin.xz;
		float d=length(q);
		float side=smoothstep(24.,56.,d);
		float front=smoothstep(-8.,5.,q.y);
		float tracks=(1.-smoothstep(4.,13.,abs(q.x)))*front;
		float close_flat=basin.y+.66+max(.0,d-14.)*.092+sin(q.x*.35)*.22;
		float height=mix(close_flat,local.y,side);
		float limit=basin.y+2.6+max(0.,q.y)*.26+abs(q.x)*.29;
		height=mix(height,min(height,limit),front);
		float bank=fb(q*.146)*1.83+fb(q*.36)*.88+.48*fb(q*.813);
		height+=smoothstep(13.,23.,d)*(bank-1.13);
		height=mix(height,basin.y+.66,tracks);
		if(coast>.5)height=mix(height,basin.y+.17,smoothstep(8.,20.,q.y));
		VERTEX.y=mix(VERTEX.y,height,basin.w);
		local.y=VERTEX.y;
	}
}
void fragment() {
	vec2 p=local.xz;
	vec4 topo=texture(relief,UV);
	vec4 stone=texture(rock,UV);
	vec4 region=texture(borders,UV);
	int id=clamp(int(region.r*255.+.5),0,20);
	int near_id=clamp(int(region.g*255.+.5),0,20);
	vec4 a=districts[id];
	vec4 b=districts[near_id];
	float farness=region.b*85.;
	float edgemix=.5+.5*smoothstep(.0,23.,farness);
	float level=mix(b.x,a.x,edgemix);
	float detail=smoothstep(.02,.93,level);
	float height=topo.r*182.;
	vec2 grad=tan(clamp((stone.xy-.5)*3.1415926,vec2(-1.44),vec2(1.44)));
	float crag=length(grad);
	vec3 normal=normalize(vec3(-grad.x,1.,-grad.y));
	vec3 sky=normalize(vec3(-.883+.15*light_angle,.51,-.514+.08*light_angle));
	float sun=clamp(.19+.91*dot(sky,normal),0.,1.)*(1.-.92*topo.b);
	float mineral=smoothstep(.26,1.65,crag+stone.a*.61-.48+(1.-topo.g)*.14);
	float quartz=smoothstep(.06,.91,stone.a);
	float glitter=fb(p*1.7);
	float lines=abs(fract(height*.194+.027*stone.a)-.5);
	float ink=(1.-smoothstep(.01,.016+fwidth(height)*.11,lines))*(1.-smoothstep(.09,.63,fwidth(height)));
	float exposure=1.-smoothstep(.38,1.,topo.g);
	float snow=clamp(.122+(1.-mineral)*(.85+height*.0015)+.119*(quartz-.5),.0,1.);
	snow-=thaw*.276*(1.-smoothstep(7.,45.,height))*(1.-smoothstep(.41,.65,stone.a));
	vec3 shade=mix(vec3(.105,.15,.211),vec3(.405,.509,.61),snow);
	vec3 chalk=mix(vec3(.392,.34,.31),vec3(.958,.949,.89),snow);
	vec3 c=mix(shade,chalk,sun);
	c*=mix(.516,1.171,topo.g)+.158*(quartz-.5);
	c+=.054*glitter;
	float trees=pow(stone.b,.72)*(.63+.36*fb(p*.94));
	c=mix(c,vec3(.12,.17,.205)+vec3(.18,.19,.19)*sun,trees*.89);
	float ice=smoothstep(.38,.52,topo.a);
	float sheets=cloud(p*.125);
	vec3 stream=mix(vec3(.126,.246,.33),vec3(.54,.73,.795),.27+sheets*.43+.27*(1.-thaw));
	stream+=pow(max(.0,(sheets-.4)*1.5),2.)*.175;
	stream+=vec3(.23,.23,.209)*(1.-smoothstep(.54,.72,topo.a));
	stream*=1.-.406*topo.b;
	c=mix(c,stream,ice);
	c*=1.-ink*.094;
	float shadow=cloud((p+vec2(clock*2.01,-clock*.77))*.00447);
	c*=.886+.168*smoothstep(.34,.74,shadow);
	vec2 wind=vec2(clock*6.2,clock*-1.8);
	vec2 fog_uv=(p+wind)*vec2(.007,.0125);
	float banks=cloud(fog_uv+vec2(.0,shadow*.921));
	float shroud=clamp(1.-level+.33*(banks-.5),.0,1.);
	float white=clamp(.18+topo.g*.44+.39*banks+.12*shadow,.0,1.);
	vec3 graphite=mix(vec3(.175,.217,.286),vec3(.718,.784,.824),white);
	graphite+=.10*(shadow-.5);
	// Beyond the surveyed passes the altitude lines remain under a moving veil.
	// Adjacent areas keep their mountains and only a faint graticule.
	float prior=1.-smoothstep(.075,.39,level);
	c=mix(c,c*.52+graphite*.477,shroud);
	c=mix(c,graphite,prior*(.76-.22*clamp(height*.018,0.,1.)));
	float bands=smoothstep(.403,.917,banks);
	c=mix(c,vec3(.917,.94,.96),shroud*(.078+bands*.68)+.24*gale*bands);
	vec2 line=abs(fract((p+vec2(4.,5.))*.02174)-.5);
	vec2 edge=fwidth(p*.02174);
	float grid=1.-smoothstep(.001,.96,min(line.x/edge.x,line.y/edge.y));
	c*=1.-grid*(.044+.064*prior);
	float front=max(a.x,b.x);
	float pix=max(.42,scales);
	float bd=1.-smoothstep(.3/pix,1.17/pix,farness);
	float edge_show=clamp(.28*front+.20*abs(a.x-b.x)+.61*max(a.y,b.y),0.,1.);
	float pathline=step(.36,fract(p.x*.046+p.y*.055));
	c=mix(c,vec3(.112,.146,.20),bd*edge_show*(.6+.39*pathline));
	c+=vec3(.066,.034,-.011)*a.y;
	c=mix(c,vec3(.98,.79,.53),bd*max(a.y,b.y)*.89);
	c=mix(c,vec3(.95,.752,.427),a.y*.373*exp(-farness*.11));
	c=mix(c,vec3(.87,.347,.184),.06*max(a.z,0.)+.39*bd*abs(a.z-b.z)*step(.02,front));
	// Project municipal status onto the surveyed basin instead of a hex grid.
	float theme=overlay.x+overlay.y;
	float involved=abs(a.w);
	vec3 tint=mix(vec3(.20,.40,.62),vec3(.96,.694,.348),smoothstep(.20,.48,a.w));
	if(a.w<-.5)tint=vec3(.25,.655,.837);
	tint=mix(tint,vec3(.81,.311,.178),smoothstep(.51,.81,a.w));
	float focus=clamp(smoothstep(.03,.24,involved)+a.y,0.,1.);
	float stripe=.5+.5*sin((p.x-p.y)*.67);
	float danger=smoothstep(.81,.97,a.w)*(.052+.087*stripe);
	float olive=.07+.11*involved+.24*exp(-farness*.052)+danger;
	c=mix(c,c*.75,theme*(1.-focus)*.82);
	c=mix(c,tint,theme*focus*olive);
	c=mix(c,tint*1.075,theme*bd*focus*.88);
	float hush=1.-smoothstep(.55,.89,level);
	c=mix(c,vec3(.092,.124,.174),.039*(1.+hush)+.124*twilight);
	c+=vec3(.013,.017,.021)*fb(p*3.);
	if(scales>2.) {
		float drift=fb(p*vec2(.94,2.27)+vec2(.0,shadow*7.))-.5;
		float flakes=fb(p*4.97)-.5;
		float slivers=smoothstep(.65,1.,fb(p*vec2(.56,1.69)+grad*.7));
		c+=(drift*.101+.068*flakes+slivers*.046)*smoothstep(2.,9.,scales);
	}
	if(basin.w>.001){
		vec2 q=local.xz-basin.xz;
		float d=length(q);
		float radial=smoothstep(13.,50.,d);
		float foreground=smoothstep(-4.,12.,q.y);
		float streaks=fb(q*vec2(.77,.112)+wind*.004);
		float windward=fb(q*.217)*.54+fb(q*1.56)*.275+fb(q*3.36)*.185;
		float face=clamp(dot(normalize(cross(dFdx(local),dFdy(local)))*vec3(.85,1.,.85),vec3(-.69,.62,.18)),0.,1.);
		float flakes=fb(q*6.063);
		float frost=clamp(.327+face*.36+windward*.32+streaks*.12+.115*(flakes-.5)-topo.b*.116,.08,1.);
		vec3 chalky=mix(vec3(.253,.342,.436),vec3(.952,.939,.901),frost);
		float grime=1.-smoothstep(11.,27.,d+3.*(windward-.53));
		chalky*=1.-grime*.31;
		float lane=1.-smoothstep(3.,6.+windward*1.44,abs(q.x-.63*sin(.18*q.y)));
		chalky*=1.-lane*foreground*(.124+.16*windward);
		chalky*=.88+.212*min(1.,shadow);
		chalky+=vec3(.06,.048,.03)*smoothstep(.53,.68,windward);
		vec3 slate=mix(c*vec3(.75,.932,.99),chalky,.326);
		slate=mix(slate,chalky,foreground*.7);
		vec3 near_map=mix(chalky,slate,radial);
		if(coast>.5) {
			float cover=smoothstep(12.,16.,q.y+2.*windward);
			float froth=smoothstep(.48,.744,windward+.127*(fb(q*vec2(.17,.92)+clock*.18)-.46));
			vec3 tide=mix(vec3(.135,.235,.294),vec3(.286,.417,.486),windward);
			tide=mix(tide,vec3(.788,.844,.86),froth);
			near_map=mix(near_map,tide,cover);
		}
		float ao=(1.-smoothstep(2.,8.,abs(d-15.)))*.29;
		near_map*=1.-ao;
		near_map*=1.-.26*twilight;
		c=mix(c,near_map,basin.w);
	}
	ALBEDO=pow(max(c,vec3(.001)),vec3(2.18));
}
void light(){
	DIFFUSE_LIGHT+=mix(1.,.39+.61*ATTENUATION,basin.w)*vec3(1.);
}
