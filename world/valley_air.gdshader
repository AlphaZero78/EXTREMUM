shader_type fog;
// A real density field in town coordinates. Low bank mist is advected
// along the river, while a thinner and faster layer moves above the roofs.
uniform sampler2D grit : repeat_enable, filter_linear_mipmap;
uniform float storm=.2;
uniform float night=.2;
uniform float drift=.6;
uniform bool inversion=false;
uniform float dawn=.0;
uniform vec2 heading=vec2(1.,-.22);
void fog(){
	vec3 p=WORLD_POSITION;
	float t=TIME*(.17+drift*.48);
	vec2 wind=heading*t;
	vec2 q=(p.xz-wind)*vec2(.0069,.0128);
	vec3 low=textureLod(grit,q+p.y*.00194,1.).rgb;
	vec3 high=textureLod(grit,(p.xz-wind*1.8)*.0043+low.bg*.036+p.y*.0018,1.7).rgb;
	float edge=1.-smoothstep(.69,.995,max(abs(UVW.x-.5),abs(UVW.z-.5))*2.);
	float cap=1.-smoothstep(.67,.98,UVW.y);
	float bottom=smoothstep(.0,.163,UVW.y);
	float band=1.-smoothstep(1.3,9.1+.92*storm,p.y+(low.r-.51)*5.);
	float foot=exp(-abs(p.y-3.7)*.14);
	float ravine=exp(-.0019*pow(abs(p.x-49.2+.115*p.z-2.37*sin(p.z*.043)),2.));
	float fog_a=smoothstep(.217,.833,.72*low.r+.28*low.g);
	float fog_b=smoothstep(.28,.76,.78*high.r+.22*high.g);
	float drift_low=band*(.00041+.0021*fog_a+storm*.0018)+.00153*ravine*foot*fog_b;
	float drift_high=(.00043+.00137*storm)*(.176+fog_b)*(1.-.76*band);
	DENSITY=(drift_low+drift_high)*edge*cap*bottom;
	if(inversion){
		// Cold hollows along the banks hold vapour after the higher streets clear.
		vec2 across=vec2(-heading.y,heading.x);
		vec2 uv=vec2(dot(p.xz,heading)-t*1.2,dot(p.xz,across))*vec2(.00237,.00649);
		float veins=textureLod(grit,uv+vec2(low.r*.081,p.y*.013),1.16).r;
		float frost=smoothstep(.364,.676,veins*.53+low.r*.22+high.g*.25);
		float crawl=exp(-abs(p.y+.48-low.g*1.38)*.741)*frost;
		float pocket=exp(-.00473*pow(abs(p.x-49.2+.115*p.z-2.37*sin(p.z*.043)),2.));
		float ground=.0042*crawl*(.73+storm+.57*dawn)+.014*pocket*exp(-abs(p.y+.415)*.72)*(.173+.89*fog_a);
		float soft=(.00063+.00081*dawn+.0028*storm)*(.88+fog_b)*(.18+.43*band+.51*frost);
		float eaves=exp(-abs(p.z+53.)*.094)*exp(-abs(p.y-3.44)*.129);
		float scatter=(.00042+.00219*dawn+.0015*storm)*(.221+1.43*frost)*eaves;
		DENSITY=(ground+soft+scatter)*edge*cap*bottom;
	}
	ALBEDO=mix(vec3(.794,.855,.913),vec3(.59,.715,.812),night);
	EMISSION=vec3(.013,.018,.024)*mix(1.,.24,night);
}
