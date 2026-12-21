shader_type canvas_item;
render_mode unshaded;
uniform float progress=0.;
uniform float still=0.0;
void fragment(){
	vec4 last=texture(TEXTURE,UV);
	float u=progress;
	// A brief overlap at changes of camera, no deformation or zoom of the old image.
	float delay=(UV.y*.15+UV.x*.07)*(1.-still);
	float v=smoothstep(delay,.94+.23*delay,u);
	float fall=4.*v*(1.-v)*(1.-still);
	COLOR=vec4(last.rgb*(1.-fall*.175),1.-v);
}
