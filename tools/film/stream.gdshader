shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D scenery : hint_screen_texture, repeat_disable, filter_linear;
uniform float seconds;
varying float drop;
varying float ripple;
varying vec3 object_n;

void vertex() {
	VERTEX.y-=.23;
	float y=clamp(-VERTEX.y/.46,0.,1.);
	float t=sqrt(y)*.308;
	float emission=seconds-t;
	float surge=.81+.25*cos(4.1887902*(emission-.835));
	float angle=atan(VERTEX.z,VERTEX.x);
	float surface=sin(117.*emission+3.*angle)+.43*cos(188.*emission+5.*angle)+.52*cos(61.*emission-2.*angle);
	float radius=(.022-.009*sqrt(y))*surge*(1.+(.062+.061*y)*surface);
	VERTEX.xz=vec2(cos(angle),sin(angle))*radius;
	VERTEX.x+=.00237*sin(emission*46.7)*y;
	VERTEX.z-=.019*y;
	drop=y;
	ripple=surface;
	object_n=vec3(cos(angle),.17*surface,sin(angle));
}
void fragment(){
	vec3 norm=normalize((VIEW_MATRIX*MODEL_MATRIX*vec4(object_n,.0)).xyz);
	float rim=pow(1.-abs(norm.z),3.);
	vec2 uv=SCREEN_UV+norm.xy*vec2(.018,.023)+ripple*.002;
	vec3 reflected=texture(scenery,uv).rgb;
	float strip=pow(clamp(1.-abs(norm.x-.346+.37*ripple),.0,1.),15.);
	float strip2=pow(clamp(1.-abs(norm.x+.49-.19*ripple),.0,1.),13.);
	ALBEDO=reflected*vec3(.67,.854,.938)+vec3(.043,.087,.115)+vec3(.56,.65,.66)*rim+vec3(1.,1.04,1.13)*(strip+.42*strip2);
	ALPHA=.91;
}
