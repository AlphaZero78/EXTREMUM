shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// The desk is indoors. The actors' hands, leather, enamel and printed
// matter use one material. No outdoor weather uniforms are sampled.
uniform sampler2D grit : repeat_enable, filter_linear_mipmap_anisotropic;
instance uniform vec4 dye : instance_index(0) = vec4(1.,1.,1.,0.);
instance uniform vec3 thumb_axis : instance_index(5) = vec3(0.,0.,0.);
instance uniform vec2 contact : instance_index(6)=vec2(0.);
varying vec3 bind_position;
varying float distance_m;
varying float channel;
varying vec3 pigment;

void vertex(){
	bind_position=VERTEX;
	if(UV2.y<-.5){
		float opening=UV2.x;
		float flex=smoothstep(.09,.98,opening>0.?opening:-opening*3.125);
		VERTEX+=opening*mix(.42,1.,flex)*thumb_axis;
	}
	distance_m=length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz);
	channel=floor(COLOR.a*16.);
	pigment=pow(max(COLOR.rgb,vec3(.001)),vec3(2.11));
}

void fragment(){
	int k=int(channel+.5);
	bool skin=k==1;
	bool brass=k==3;
	bool hair=k==7;
	bool knit=k==4;
	bool cloth=k==0||knit||k==6||k>=12&&k<15;
	bool hand_skin=skin&&UV.x>5.18&&UV.x<7.37;
	bool nail=hand_skin&&UV.x>6.36;
	bool enamel=k==9;
	bool hide=k==2;
	float near=1.-smoothstep(4.,10.,distance_m);
	float roughness=skin?.616:(cloth?.93:(brass?.37:(hide?.53:(enamel?.345:.79))));
	vec3 pattern=texture(grit,UV*vec2(.81,1.39)+vec2(.0,dye.w)).rgb;
	vec3 speck=texture(grit,UV*5.28+vec2(.0,dye.w)).rgb;
	vec3 col=pigment;
	float height_m=.0;
	float footprint=max(length(dFdx(UV)),length(dFdy(UV)));
	float yarn=1.-smoothstep(.00048,.00141,footprint);
	float grain=dot(speck,vec3(.42,.41,.17))-.5;
	if(cloth){
		col*=dye.rgb;
		// A coarse woollen twill for service jackets, ribbing at the bands
		// and a second, much finer weave for rolled cotton shirt fronts.
		vec3 fleck=texture(grit,UV*vec2(1.39,4.87)+vec2(.0,dye.w)).rgb;
		vec3 rub=texture(grit,UV*vec2(.186,.351)+vec2(.21,dye.w)).rgb;
		float weave=1.-smoothstep(.00093,.0021,footprint);
		float pile=texture(grit,UV*vec2(21.1,24.7)+vec2(.01,dye.w)).g-.5;
		float lint=texture(grit,UV*vec2(51.8,28.1)).b-.5;
		float drift=.647*(fleck.g-.5)+.24*sin(77.*UV.y);
		float twill=sin(dot(UV,vec2(2751.,-2036.))+drift);
		float weft=cos(dot(UV,vec2(914.,2560.))+.413*twill+1.13*speck.b);
		float thread=(.084*twill+.061*weft)*yarn;
		float rib=sin(UV.x*1306.+.51*sin(2316.*UV.y));
		float loop=cos(UV.y*1860.+2.29*abs(sin(UV.x*617.)));
		float bar=cos(841.*UV.x+7.4*pattern.r+1.16*speck.r);
		if(knit)thread=.141*rib+.092*loop+.049*loop*rib;
		else thread+=.018*bar;
		height_m=.000123*pile+.000072*lint+.000408*thread*weave;
		float stain=.084*smoothstep(.35,.85,rub.r+.047*speck.r);
		float bleach=.065*smoothstep(.41,.78,rub.b+.21*pattern.b);
		float nep=smoothstep(.66,.85,fleck.b)*smoothstep(.59,.8,speck.g);
		col*=.876+.213*pattern.r+near*(.397*grain+thread*weave+.065*(fleck.g-.5));
		col*=1.-stain+bleach;
		float worn=smoothstep(.29,.75,.8*rub.b+.4*pile+.28*speck.g);
		col=mix(col,vec3(dot(col,vec3(.25,.63,.12))),.082+.051*worn);
		col*=.977+near*(.24*pile+.21*lint);
		col+=near*(.55*nep+.29*worn+smoothstep(.23,.41,pile+.69*lint))*vec3(.017,.014,.012);
		roughness-=.067*pattern.g+.071*stain+.057*worn-.113*pile;
	}
	if(hair){
		float strand=sin(UV.x*2027.+7.4*speck.b+UV.y*151.);
		col*=.87+pattern.g*.23+near*(.32*grain+.056*strand);
		roughness=.553+.085*grain;
	}
	if(brass||enamel||hide){
		col*=.882+.246*pattern.b+.19*grain*near;
		float scuff=texture(grit,UV*vec2(30.,53.)+vec2(.37,.91)).r-.5;
		roughness+=.143*grain*near+.129*scuff;
		height_m=(hide?.000248:.000044)*scuff;
	}
	if(skin){
		float pores=texture(grit,UV*12.47+vec2(.56,dye.w)).r-.5;
		col*=1.+near*(.061*grain+.055*pores);
		col.r+=.008*(pattern.r-.5)*near;
		roughness+=.10*pores*near;
		if(hand_skin){
			float crease=texture(grit,UV*vec2(19.83,27.61)).r-.5;
			float blush=texture(grit,UV*vec2(1.48,2.62)).g-.5;
			col*=vec3(.964,.925,.885)+near*(.079*crease+.034*blush);
			col.r+=near*.028*blush;
			roughness=nail?.447:.616+.107*crease;
			height_m=.000052*crease+.000029*pores;
		}
	}
	vec3 n=normalize(NORMAL);
	// Differential of the cloth height in metres on the *posed* surface.
	vec3 dx=dFdx(VERTEX);
	vec3 dy=dFdy(VERTEX);
	vec3 t=cross(dy,n);
	float det=dot(dx,t);
	vec3 grad=(t*dFdx(height_m)+cross(n,dx)*dFdy(height_m))*sign(det)/max(abs(det),1.8e-8);
	n=normalize(n-near*grad/(1.+3.48*length(grad)));
	if(contact.x+contact.y>.0){
		vec2 p=bind_position.xz;
		float a=length((p-vec2(.033,-.037))*vec2(1.,.82));
		float b=length((p-vec2(-.033,.037))*vec2(1.,.82));
		float close_a=contact.x*(1.-smoothstep(.005,.017,a));
		float close_b=contact.y*(1.-smoothstep(.005,.017,b));
		float occlusion=clamp(close_a+close_b,.0,1.);
		col*=1.-.31*occlusion;
		AO=1.-occlusion*.68;
	}
	NORMAL=n;
	ALBEDO=col;
	METALLIC=brass?.68:(enamel?.33:.0);
	SPECULAR=nail?.39:(skin?.217:(hair?.328:(cloth?.17:.40)));
	ROUGHNESS=clamp(roughness,.19,1.);
	RIM=cloth?.084:(hair?.181:.021);
	RIM_TINT=.63;
	float bounce=near*max(.0,n.z)*(.48+.52*max(.0,n.y));
	EMISSION=col*((skin?.016:.019)+(skin?.021:.016)*bounce);
	if(skin)EMISSION+=vec3(.003,.0015,.0009)*near;
	if(k==5)EMISSION+=vec3(.004,.007,.011);
}
