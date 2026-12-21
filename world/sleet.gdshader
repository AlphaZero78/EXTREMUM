shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;
uniform float amount=1.0;
uniform float wind=1.0;
uniform vec2 heading=vec2(1.,.2);
uniform float dark=0.0;
varying float fade;
float hash(float p){
	vec3 a=fract(vec3(p,p+0.715,p+0.142)*vec3(0.1031,0.103,0.0973));
	a+=dot(a,a.zxy+33.33);
	return fract((a.x+a.y)*a.z);
}
void vertex(){
	float id=float(INSTANCE_ID);
	float x=hash(id+634.02);
	float y=hash(id+14492.7);
	float z=hash(id+874.74);
	float s=hash(id+42273.31);
	vec3 dim=vec3(158.,87.,158.);
	vec3 center=MODEL_MATRIX[3].xyz;
	vec2 drift=heading*(2.45+2.1*s)*wind;
	vec3 motion=TIME*vec3(drift.x,-(2.5+3.*x),drift.y);
	vec3 pos=mod(vec3(x,y,z)*dim-center+motion,dim)+center-dim*0.5;
	pos+=vec3(cos(id+TIME*1.7),0.0,sin(id+TIME*1.1))*0.59;
	float dist=length(pos-CAMERA_POSITION_WORLD);
	float size=(.018+.053*s)*(1.0+min(dist*0.007,1.43));
	vec2 uv=VERTEX.xy;
	uv.x-=uv.y*wind*0.6*dot(heading,INV_VIEW_MATRIX[0].xz);
	vec4 v=VIEW_MATRIX*vec4(pos,1.);
	POSITION=PROJECTION_MATRIX*(v+vec4(uv*size,0.,0.));
	fade=amount*(.321+s*.641)*smoothstep(1.8,8.,dist)*(1.0-smoothstep(58.,97.,length(pos-center)));
}
void fragment(){
	ALBEDO=vec3(1.,1.08,1.12)*(1.23-0.71*dark);
	ALPHA=fade*(1.-smoothstep(0.19,0.50,distance(UV,vec2(0.5))));
}
