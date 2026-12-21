shader_type canvas_item;
float hash(vec2 p){
	vec3 p3=fract(p.xyx*vec3(.1031,.1030,.0973));
	p3+=dot(p3,p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}
float noise(vec2 p){
	vec2 q=floor(p);
	vec2 v=fract(p); v=v*v*(3.-2.*v);
	return mix(mix(hash(q),hash(q+vec2(1,0)),v.x),mix(hash(q+vec2(0,1)),hash(q+vec2(1,1)),v.x),v.y);
}
void fragment(){
	vec2 uv=UV;
	vec2 p=vec2(uv.x*5.2,uv.y*3.83);
	float valley=abs(uv.x-0.49+0.09*sin(uv.y*9.4));
	float elev=0.63*noise(p)+0.248*noise(p*2.)+0.098*noise(p*4.)+0.031*noise(p*11.)+valley*0.55;
	float h=abs(fract(elev*24.)-0.5);
	float contour=(1.-smoothstep(0.01,0.07,h))*0.49;
	float highlight=clamp(0.36+dFdx(elev)*34.+dFdy(elev)*52.,0.,1.);
	vec3 paper=mix(vec3(0.065,0.066,0.08),vec3(0.29,0.30,0.345),elev*0.64+0.48*highlight);
	paper+=vec3(0.199,0.201,0.23)*contour;
	paper+=vec3(hash(uv)*0.051);
	vec2 grid=abs(fract(uv*vec2(13.,9.))-0.5);
	float meridian=1.-smoothstep(0.005,0.019,min(grid.x,grid.y));
	COLOR=vec4(paper+vec3(0.067,0.067,0.073)*meridian,1.);
}
