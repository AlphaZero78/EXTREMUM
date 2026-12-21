shader_type spatial;
render_mode cull_back, depth_draw_never,blend_mix;
uniform sampler2D grit: repeat_enable,filter_linear_mipmap;
uniform float frost=0.5;
varying vec3 local;
void vertex() {local=VERTEX;}
void fragment(){
	float opaque=texture(grit,local.xz*0.054).g*frost;
	float edge=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.);
	ALBEDO=vec3(0.33,0.55,0.65)+opaque*0.38;
	ROUGHNESS=0.27+opaque*0.47;
	METALLIC=0.22;
	ALPHA=clamp(0.14+edge*0.39+0.24*opaque,0.0,0.76);
}
