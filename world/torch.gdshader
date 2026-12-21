shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec4 tint : source_color=vec4(1.,0.51,0.142,1.);
uniform float power=1.0;
void vertex(){
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
	float d=length(UV-vec2(0.5))*2.0;
	float a=pow(max(0.,1.-d),3.36)*.358+.479*exp(-127.*d*d);
	ALBEDO=tint.rgb;
	float close=smoothstep(1.36,13.2,length((VIEW_MATRIX*MODEL_MATRIX)[3].xyz));
	float fire=tint.g<.25?.67:1.;
	ALPHA=a*power*(.185+.579*close)*fire;
}
