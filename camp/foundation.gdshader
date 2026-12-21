shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled,depth_draw_never;
void fragment(){
 float r=length((UV-.5)*2.);
 ALBEDO=vec3(.045,.028,.017);
 ALPHA=(1.-smoothstep(.08,1.,r))*.54;
}
