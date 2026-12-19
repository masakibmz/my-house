shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform float phase;
uniform float seed;
uniform float night;

float lattice(vec3 p){
	p=fract(p*.1031);
	p+=dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
float mist(vec3 p){
	vec3 b=floor(p), f=fract(p);
	f=f*f*(3.-2.*f);
	vec3 x=vec3(1,0,0), y=x.zxy, z=x.yzx;
	return mix(mix(mix(lattice(b),lattice(b+x),f.x),mix(lattice(b+y),lattice(b+x+y),f.x),f.y),
		mix(mix(lattice(b+z),lattice(b+x+z),f.x),mix(lattice(b+y+z),lattice(b+1.),f.x),f.y),f.z);
}
// Integrate a narrow rising column from back to front. Only the sample
// coordinates move, on a closed orbit in noise space, so no crossfade is needed.
void fragment(){
	float t = 6.2831853*phase;
	float h=1.-UV.y;
	float x=(UV.x-.5)*2.17+.417;
	float a=2.*t+seed-h*10.;
	float r=.053+.239*h;
	x-=h*(.733+.14*sin(a)+.092*cos(1.5*a+h*6.))+.043*sin(a)*smoothstep(.0,.31,h);
	vec3 p=vec3(x*3.61,h*3.96,seed);
	vec3 orbit=vec3(.56*sin(a),.59*cos(a),.237*sin(t+seed));
	float flow=mist(p+orbit);
	x+=r*(flow-.5)*2.34;
	float density=0.;
	for(int i=0;i<6;i++){
		float d=(float(i)-2.5)*.438;
		vec3 q=p+orbit+vec3(d*.28,-d*.14,d*.451);
		float f=mist(q+flow*.76)*.62+.27*mist(q*2.27)+.11*mist(q*5.1);
		density+=exp(-1.42*(x*x/(r*r)+d*d))*smoothstep(.16,.823,f);
	}
	float fade=(1.-smoothstep(.02,.98,h))*smoothstep(0.,.03,h)*smoothstep(.0,.1,UV.x);
	ALPHA=(1.-exp(-.301*density))*fade;
	ALBEDO=mix(vec3(1.,.908,.78),vec3(.325,.39,.5),night);
}
