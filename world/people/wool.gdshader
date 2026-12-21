shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// UV is in local metres. Alpha selects the dyed material for this face.
uniform sampler2D grit : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float frosting=0.0;
uniform float gale=0.0;
uniform float night=0.0;
instance uniform vec4 dye : instance_index(0) = vec4(1.,1.,1.,0.);
varying vec3 normal_world;
varying float range_m;
varying float fabric;
varying vec3 pigment;
void vertex(){
	normal_world=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	range_m=length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz);
	fabric=floor(16.0*COLOR.a);
	pigment=pow(max(COLOR.rgb,vec3(0.001)),vec3(2.05));
}
void fragment(){
	int k=int(fabric+.5);
	bool skin=k==1;
	bool brass=k==3;
	bool glass=k==5;
	bool tweed=k==0||k==4||k==6||(k>=12&&k<15);
	bool fur=k==6||k==7;
	vec3 col=pigment;
	if (tweed)col*=dye.rgb;
	float metal=brass?.74:(k==9?.33:0.);
	float rough=skin?.64:(brass?.42:(glass?.39:(k==2?.52:.9)));
	float near=1.-smoothstep(5.,16.,range_m);
	vec3 flicker=texture(grit,UV*4.73+vec2(dye.w,.067)).rgb;
	vec3 stain=texture(grit,UV*vec2(.48,1.57)+vec2(.0,dye.w)).rgb;
	float grain=dot(flicker,vec3(.42,.38,.2));
	// Warp and weft are in garment metres. Fade each frequency separately
	// as a pixel grows, so neighbouring seats do not shimmer in motion.
	float relief=0.;
	float footprint=max(length(dFdx(UV)),length(dFdy(UV)));
	float fine=1.-smoothstep(.00042,.00141,footprint);
	float coarse=1.-smoothstep(.00118,.00359,footprint);
	if(tweed || k==2 || k==8 || brass || k==9){
		vec2 thread_uv=UV+vec2(.176*dye.w,.031*dye.w);
		float nap=texture(grit,thread_uv*vec2(23.6,15.1)).r-.5;
		float fleck=texture(grit,thread_uv*vec2(46.1,57.3)+vec2(.43,.31)).r-.5;
		float worn=texture(grit,thread_uv*vec2(1.84,.936)+vec2(.16,.87)).r-.5;
		float lint=smoothstep(.179,.42,nap*.64+fleck*.87);
		if(tweed){
			float pattern=0.;
			float fibre=0.;
			vec2 uv=UV+vec2(.00013*nap,.00014*fleck);
			if(k==4 || k==13){
				// Paired loops returning in a shallow V across the wale.
				vec2 a=uv*(k==13?vec2(1238.,2105.):vec2(1418.,2337.));
				float rib=cos(a.x+.13*sin(a.y));
				float knit=sin(a.y+2.21*abs(sin(a.x*.5)));
				float cord=sin(3.*a.x+1.3*cos(a.y));
				pattern=coarse*(.096*rib+.076*knit)+fine*(.067*cord+.043*rib*knit);
				fibre=.000137*coarse*(.66*rib+.39*knit)+.000036*fine*cord;
			}else if(k==0 || k==14){
				// A twill diagonally alternates every few threads.
				float change=smoothstep(-.2,.2,sin(uv.x*282.));
				float grain_a=sin(dot(uv,vec2(2398.,1880.)));
				float grain_b=sin(dot(uv,vec2(2353.,-1879.)));
				float twill=mix(grain_a,grain_b,k==14?change:.16);
				pattern=.085*fine*twill+.031*coarse*cos(uv.x*1190.);
				fibre=.000063*fine*twill+.000018*coarse*cos(uv.x*1190.);
			}else if(k==12){
				float canvas=sin(uv.x*3064.)*cos(uv.y*3458.);
				pattern=.119*fine*canvas+.029*coarse*sin(dot(uv,vec2(1536.,813.)));
				fibre=.000041*fine*canvas;
			}
			float grey=dot(col,vec3(.299,.587,.114));
			col=mix(col,vec3(grey),.081);
			col*=.976+.21*(stain.r-.5)+.125*worn+near*(.25*(grain-.5)+.33*nap+.24*fleck+pattern);
			col+=vec3(.032,.029,.022)*lint*near*(.52+coarse);
			rough=clamp(.873+.071*worn+.082*nap,.74,.987);
			relief=fibre+.000194*nap+.000116*fleck;
		}
		if(k==2||k==8){
			float grain_skin=.39*nap+.31*fleck+.21*(grain-.5);
			float rub=smoothstep(.068,.37,.45*worn+.58*(stain.r-.5)+.31*nap);
			col*=.981+.25*worn+.21*(stain.r-.5)+near*grain_skin;
			col+=vec3(.021,.013,.008)*rub*near;
			rough+=(k==8?.041:.068)+.19*nap+.094*fleck-.173*rub;
			relief=.00024*nap+.00014*fleck;
		}
		if(brass||k==9){
			float tarnish=smoothstep(.06,.348,.6*worn+.71*nap+.43*fleck);
			col*=1.+.19*worn-.21*tarnish;
			rough+=.198*tarnish+.141*nap;
			relief=.000052*nap;
		}
	}
	if(fur){
		float strands=sin(UV.x*1600.+sin(49.*UV.y)+6.*flicker.r);
		col*=.84+grain*.31+near*(.48*(flicker.b-.5)+.08*strands*coarse);
	}
	if(skin){
		float pores=texture(grit,UV*11.6+vec2(.53,dye.w)).g;
		col*=.973+grain*.054+near*(pores-.5)*.068;
		col.r+=near*.009*(stain.r-.53);
		rough+=near*(pores-.5)*.093;
		relief=.000061*(pores-.5);
	}
	float crystal=0.;
	if(tweed||fur||k==2||k==9){
		float frost=texture(grit,UV*vec2(27.6,31.7)+vec2(.0,dye.w)).b;
		float fall=smoothstep(.267,.956,normal_world.y+.181*(stain.g-.55));
		float cold=smoothstep(.07,.88,frosting);
		float snowflake=smoothstep(.67,.792,.61*frost+.39*grain);
		float dust=.46*smoothstep(.48,.87,.76*grain+.24*stain.r)+.43*snowflake;
		crystal=fall*dust*cold*(.363+gale*.364);
		col=mix(col,vec3(.503,.592,.647),crystal);
		relief+=.00047*crystal;
	}
	vec3 n=normalize(NORMAL);
	if(near>.0 && !glass){
		float scale=tweed?.047:(fur?.14:(brass?.013:(skin?.019:.045)));
		n=normalize(n+vec3(flicker.r-.5,flicker.b-.5,0.)*scale*near);
	}
	// Screen-space surface gradient from the cloth height field. The
	// tangent frame comes from the animated surface, so a bent elbow
	// carries the woven detail around the arm with no extra vertex data.
	vec3 dpdx=dFdx(VERTEX);
	vec3 dpdy=dFdy(VERTEX);
	vec3 r1=cross(dpdy,n);
	vec3 r2=cross(n,dpdx);
	float determinant_s=dot(dpdx,r1);
	vec3 gradient=(r1*dFdx(relief)+r2*dFdy(relief))*sign(determinant_s)/max(abs(determinant_s),.000000015);
	if(tweed||k==2||k==8||brass||k==9||skin){
		n=normalize(n-near*gradient/(1.+3.1*length(gradient)));
	}
	NORMAL=n;
	ROUGHNESS=clamp(rough+.12*crystal,.14,1.);
	METALLIC=metal;
	ALBEDO=col;
	SPECULAR=glass?.128:(skin?.21:(tweed?.139:.39));
	RIM=fur?.226:(tweed?.103:.037);
	RIM_TINT=.56;
	// Reflected snow opens the shadows beneath the brim and chin.
	float fill=near*max(.0,n.z)*(.55+.45*max(.0,n.y));
	EMISSION=col*((skin?.026:.028)+(skin?.036:.024)*fill)*(1.-.31*night);
	if(skin) EMISSION+=vec3(.0035,.0017,.0012)*near;
	if(k==10) EMISSION+=col*(1.15+night*1.75);
	if(k==5) EMISSION+=vec3(.01,.013,.016);
}
