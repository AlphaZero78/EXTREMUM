shader_type canvas_item;
render_mode unshaded;
uniform sampler2D view_image : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D chart : repeat_disable, filter_linear;
uniform vec3 eye;
uniform vec3 top_left;
uniform vec3 dx;
uniform vec3 dy;
uniform sampler2D seam_map : repeat_disable, filter_linear;
uniform float geology=0.;
uniform float wind_mix=0.;
uniform float coverage=0.;
uniform bool reduced=false;
uniform float arrow_clock=0.;
uniform vec2 paper=vec2(1600.,900.);
uniform float gauge=40.;
uniform vec3 columns;
uniform vec3 rows;
uniform vec3 ahead;
float line_distance(vec2 p,vec2 start,vec2 end){
	vec2 v=end-start;
	float k=clamp(dot(p-start,v)/max(.0001,dot(v,v)),.0,1.);
	return length(p-start-v*k);
}
// The world direction comes from the same cells used by the graph and
// the hover reading. Project its differential into the *current* camera.
vec3 vane(vec3 image,vec2 screen){
	vec2 pix=screen*paper;
	vec2 id=floor(pix/gauge);
	vec2 jitter=vec2(sin(dot(id,vec2(4.224,.951))),cos(dot(id,vec2(.762,2.485))))*.067;
	vec2 center=(id+vec2(.5)+jitter)*gauge;
	vec2 uv=center/paper;
	vec3 ray=top_left+dx*uv.x+dy*uv.y;
	vec2 hit=eye.xz-ray.xz*eye.y/min(-.002,ray.y);
	vec2 sample1=(hit*.5+vec2(53.5,21.5))/vec2(107.,62.);
	vec4 air=textureLod(chart,sample1,0.);
	vec3 velocity=vec3(air.b-.5,.0,air.a-.5)*36.;
	vec3 tangent=velocity-ray*dot(velocity,ahead)/max(.001,dot(ray,ahead));
	vec2 dir=vec2(dot(tangent,columns),dot(tangent,rows));
	dir/=max(.0001,length(dir));
	float cycle=fract(.64*id.x+.372*id.y+arrow_clock*(.345+.46*air.r));
	float opacity=(.291+.53*sin(3.141593*cycle))*smoothstep(.0,.79,length(velocity));
	float length1=min(6.91+14.1*air.r,gauge*.507);
	vec2 p=pix-center;
	vec2 arrow=vec2(dot(p,dir)-(cycle-.5)*gauge*.341,dot(p,vec2(-dir.y,dir.x)));
	float tip=length1*.5;
	float stem=line_distance(arrow,vec2(-tip,0.),vec2(tip,.0));
	float feather=line_distance(vec2(arrow.x,abs(arrow.y)),vec2(tip,.0),vec2(tip-4.38,2.77));
	float sdf=min(stem,feather);
	float inside=step(.0,min(sample1.x,sample1.y))*step(max(sample1.x,sample1.y),1.);
	float hud=smoothstep(63.,94.,center.y)*(1.-smoothstep(paper.y-129.,paper.y-81.,center.y));
	float edge=smoothstep(.15,.86,coverage)*smoothstep(.09,.95,wind_mix);
	float alpha=inside*hud*opacity*edge;
	vec3 tint=mix(vec3(1.,.989,.916),vec3(.173,.086,.179),smoothstep(.574,.771,air.r));
	image*=1.-.214*(1.-smoothstep(.511,2.57,sdf))*alpha;
	return mix(image,tint,alpha*(1.-smoothstep(.29,1.431,sdf)));
}

vec3 gradient(float n) {
	vec3 v = mix(vec3(.096,.114,.277),vec3(.171,.351,.719),smoothstep(.0,.246,n));
	v=mix(v,vec3(.151,.68,.837),smoothstep(.146,.42,n));
	v=mix(v,vec3(.772,.821,.73),smoothstep(.365,.571,n));
	v=mix(v,vec3(.956,.678,.293),smoothstep(.526,.673,n));
	v=mix(v,vec3(.914,.317,.157),smoothstep(.661,.89,n));
	return mix(v,vec3(1.,.817,.516),smoothstep(.881,1.,n));
}
vec3 mine_lens(vec3 scene,vec2 cell,vec2 metres){
	float light=dot(scene,vec3(.213,.715,.072));
	float fuel=texture(seam_map,cell).r;
	float inside=step(0.,min(cell.x,cell.y))*step(max(cell.x,cell.y),1.);
	float edge=inside*smoothstep(.002,.098,fuel);
	vec3 dark=vec3(.032,.047,.083)+light*vec3(.49,.549,.626)+scene*.11;
	vec3 rock=mix(vec3(.173,.35,.57),vec3(.344,.698,.879),smoothstep(.10,.32,fuel));
	rock=mix(rock,vec3(.979,.632,.22),smoothstep(.32,.56,fuel));
	rock=mix(rock,vec3(.936,.255,.076),smoothstep(.56,.78,fuel));
	rock=mix(rock,vec3(1.,.635,.412),smoothstep(.8,1.,fuel));
	float d=min(min(abs(fuel-.12),abs(fuel-.32)),min(abs(fuel-.56),abs(fuel-.76)));
	float rings=1.-smoothstep(.23,1.27,d/max(.0013,fwidth(fuel)));
	float hatch=(1.-smoothstep(.32,.43,abs(fract(dot(metres,vec2(.63,.63)))-.5)))*.057;
	vec3 survey=rock*(.65+.43*light-hatch)+scene*.21;
	survey=mix(survey,vec3(1.,.893,.703),rings*.69);
	return mix(dark,survey,.93*edge);
}
void fragment(){
	vec3 dir=top_left+dx*UV.x+dy*UV.y;
	vec2 p=eye.xz-dir.xz*eye.y/min(-.002,dir.y);
	vec2 cell=(p*.5+vec2(53.5,21.5))/vec2(107.,62.);
	vec4 reading=texture(chart,cell);
	float speed=reading.r;
	float temp=reading.g;
	float mask=1.-smoothstep(.0,.12,max(abs(cell.x-.5),abs(cell.y-.5))-.51);
	vec3 scene=textureLod(view_image,SCREEN_UV,.0).rgb;
	float light=dot(scene,vec3(.213,.715,.072));
	vec3 tint=mix(gradient(temp),gradient(speed),wind_mix);
	vec3 colour=tint*(.47+.744*light)+scene*.199;
	// Thin, anti-aliased contours in the high-contrast areas.
	float z=mix(temp*9.,speed*8.,wind_mix);
	float line=abs(fract(z+.5)-.5)/max(.005,fwidth(z));
	float edges=(1.-smoothstep(.16,1.16,line))*smoothstep(.003,.015,fwidth(z));
	colour+=edges*vec3(.041,.063,.058)*(1.-4.*wind_mix*(1.-wind_mix));
	vec3 below=mix(vec3(.04,.08,.151)+scene*.48,colour,.92*mask);
	if(wind_mix>.01)below=vane(below,UV);
	if(geology>.001)below=mix(below,mine_lens(scene,cell,p),geology);
	float delay=reduced?.0:.177*length((UV-.5)*vec2(1.4,.97));
	COLOR=vec4(below,smoothstep(delay,1.-.16+delay,coverage));
}
