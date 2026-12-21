shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never,shadows_disabled;
uniform sampler2D grit:repeat_enable,filter_linear_mipmap;
uniform float soot=0.0;
uniform float intensity=0.5;
uniform float wind=0.6;
uniform vec2 heading=vec2(1.,-.155);
uniform float night=0.0;
uniform float breadth=1.0;
uniform float chimney_seed=.0;
uniform float dawn=.0;
uniform float jet=.0;
uniform float age=1.;
uniform float span=30.;
varying float vanish;
varying float tag;
varying float roll;
varying float low;
varying float rim;
varying vec2 particleuv;
void vertex(){
	float id=float(INSTANCE_ID);
	float freq=fract((id+chimney_seed)*.6184);
	float life=fract(TIME*(.089+jet*.056)+id/span+freq*.019+chimney_seed*.533);
	vec3 center=MODEL_MATRIX[3].xyz;
	float lift=life*(17.9+freq*3.7);
	// Shape the *source* over time. The same eddy moves up through
	// successive puffs rather than a tube of independently orbiting discs.
	float packet=TIME-life*(10.2-jet*3.1)+chimney_seed*46.;
	float pulse=sin(packet*2.12)+.437*sin(packet*4.53);
	float curl=sin(packet*1.36+life*4.6);
	float reach=(1.-exp(-life*7.2));
	float side=(pulse*.66+curl*.91)*reach+life*(freq-.5)*4.;
	vec2 along=normalize(heading+vec2(.00001));
	vec2 across=vec2(-along.y,along.x);
	center.xz+=across*side*breadth;
	center.xz+=along*wind*(life*(2.38+life*(31.+7.4*curl)))*breadth;
	center.x-=jet*life*(21.+life*11.6);
	center.y+=breadth*(lift+pulse*life*.881);
	vec2 uv=VERTEX.xy;
	float spin=freq*6.28+TIME*(.061+.018*freq)+.263*curl;
	mat2 turn=mat2(vec2(cos(spin),sin(spin)),vec2(-sin(spin),cos(spin)));
	float scale=breadth*(1.69+1.57*reach+life*(11.36+6.51*freq));
	vec2 puff=turn*uv*scale*vec2(1.+.184*life,1.12);
	POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(center,1.)+vec4(puff,0.,0.));
	float view_distance=distance(CAMERA_POSITION_WORLD,center);
	float far_view=smoothstep(71.,186.,view_distance);
	vanish=smoothstep(.0,.045,life)*pow(1.-life,1.33)*(1.-.53*far_view)*smoothstep(.163,1.,view_distance);
	vanish*=smoothstep(life-.1,life+.097,age);
	vanish*=.848+.191*pulse+.24*jet;
	tag=freq+chimney_seed;
	particleuv=UV;
	roll=life;
	low=clamp(.86-life*2.38,.0,.83);
	rim=clamp(.468-puff.y/(scale+.001),.0,1.);
}
void fragment(){
	vec2 p=particleuv-.5;
	float d=length(p);
	vec2 shift=vec2(tag,-TIME*.018-tag*.676);
	vec3 swirl=texture(grit,p*vec2(.231,.311)+shift).rgb;
	vec3 eddy=texture(grit,p*.506+swirl.rg*.111+shift*.847).rgb;
	float gas=.43*swirl.r+.24*swirl.g+.214*eddy.r+.116*eddy.g;
	float shape=d+(gas-.471)*.386;
	float edge=1.-smoothstep(.024,.524,shape);
	vec3 clean=vec3(.467,.545,.631);
	vec3 cinder=vec3(.071,.086,.102);
	vec3 col=mix(clean,cinder,clamp(soot*(1.22-roll*.64),.0,.998));
	col*=.563+.621*rim+.39*gas;
	col+=vec3(.266,.167,.101)*dawn*(.261+rim)*(1.-soot*.69);
	col*=mix(vec3(1.),vec3(.127,.203,.298),night);
	// Warm light under the smoke falls off within a few metres.
	col+=vec3(.049,.025,.009)*night*low*(1.-soot*.53);
	ALBEDO=col;
	ALPHA=edge*vanish*intensity*(.143+.77*gas)*(.79+.25*eddy.r);
}
