shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform vec3 high_color : source_color;
uniform vec3 low_color : source_color;
uniform vec3 cloud_color : source_color;
uniform vec3 sun_color : source_color;
uniform float moon;
uniform float phase;
varying vec3 pos;
void vertex(){
	pos = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float hash21(vec2 p){
	vec3 a = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float field(vec2 p){
	vec2 u = fract(p);
	u = u*u*(3.-2.*u);
	vec2 b = floor(p);
	return mix(mix(hash21(b),hash21(b+vec2(1,0)),u.x),mix(hash21(b+vec2(0,1)),hash21(b+1.),u.x),u.y);
}
float hill(float x, float offset){
	float rough=field(vec2(x*.37,offset))*.324+field(vec2(x*1.7,offset))*.125
		+field(vec2(x*6.,offset))*.064+field(vec2(x*17.,offset))*.049;
	float shape=.64+.62*sin(.259*x+offset)+.362*cos(.523*x+2.*offset);
	return -5.92+shape+rough;
}
void fragment(){
	float a=6.2831853*phase;
	vec2 q=pos.xy*vec2(.117,.376)+vec2(.206*sin(a),.065*cos(a));
	float mist=field(q)*.53+field(q*2.48)*.22+field(q*4.9)*.131+field(q*10.2)*.081+field(q*21.)*.038;
	float veil=smoothstep(.438,.809,mist);
	vec3 grad=mix(low_color,high_color,smoothstep(-6.2,5.6,pos.y));
	grad=mix(grad,cloud_color,veil*.668);
	vec2 d=pos.xy-vec2(4.943,-3.941);
	float halo=exp(-length(d)*.369);
	float disk=1.-smoothstep(.678,.722,length(d));
	disk*=mix(1.,smoothstep(.683,.72,length(d-vec2(.378,.214))),moon);
	grad+=sun_color*(.452*halo+disk*(1.68-.6*moon))*(1.-veil*.68);
	vec3 distant=mix(vec3(.19,.285,.287),vec3(.026,.053,.121),moon);
	float ridge=hill(pos.x,3.4)+.354;
	grad=mix(grad,mix(low_color,distant,.679),.81*(1.-smoothstep(ridge-.07,ridge+.07,pos.y)));
	float near_ridge=hill(pos.x,5.3)-.36;
	grad=mix(grad,distant*.705+.112*low_color,.907*(1.-smoothstep(near_ridge-.04,near_ridge+.046,pos.y)));
	ALBEDO=grad;
}
