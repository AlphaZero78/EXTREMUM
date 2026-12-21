shader_type canvas_item;
render_mode unshaded;
uniform sampler2D raw_plate:hint_screen_texture, filter_linear, repeat_disable;
uniform float seconds;
uniform float density;
uniform float warmth;
uniform float aperture;
uniform float visibility;
uniform float grain;
uniform bool sample_bars;
float hash(vec2 p){
	vec3 q=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void fragment(){
	vec2 uv=SCREEN_UV;
	vec2 xy=(uv-.5)*vec2(1.53,1.1);
	float d=dot(xy,xy);
	vec2 offset=(uv-.5)*d*.00166;
	vec3 plate=texture(raw_plate,uv).rgb;
	plate.r=texture(raw_plate,uv+offset).r;
	plate.b=texture(raw_plate,uv-offset).b;
	float L=dot(plate,vec3(.246,.667,.087));
	vec3 toe=mix(vec3(.009,.012,.018),vec3(.031,.044,.062),density);
	vec3 curve=pow(max(plate,vec3(.0)),vec3(1.084-density*.06))*(1.04+.06*aperture);
	curve=mix(vec3(L*.94),curve,1.036-.112*density);
	curve+=toe*(1.-smoothstep(.014,.235,L));
	curve+=vec3(.074,.011,-.065)*warmth*L;
	curve*=max(.24,1.-d*(.37+.13*density));
	float dirt=hash(floor(FRAGCOORD.xy)+floor(seconds*30.+.02)*vec2(.417,1.37))-.5;
	curve+=dirt*grain*(1.-.43*L);
	curve=clamp(curve,.0,1.)*visibility;
	if(sample_bars && abs(uv.y-.5)>.37778)curve=vec3(.0);
	COLOR=vec4(curve,1.);
}
