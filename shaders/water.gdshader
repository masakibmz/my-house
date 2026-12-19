shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_always;
uniform sampler2D scene : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform vec3 shallow : source_color;
uniform vec3 deep_color : source_color;
uniform vec3 spark : source_color;
uniform float night;
uniform float phase;
varying vec3 pos;
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	VERTEX.z -= max(0.,-pos.z-4.)*.086;
}
float rnd(vec2 p){
	vec3 a = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float field(vec2 p){
	vec2 u=fract(p), b=floor(p);
	u=u*u*(3.-2.*u);
	return mix(mix(rnd(b),rnd(b+vec2(1,0)),u.x),mix(rnd(b+vec2(0,1)),rnd(b+1.),u.x),u.y);
}
void fragment(){
	float a = phase*6.28318530718;
	vec2 p = pos.xz;
	vec2 offset=vec2(cos(a*2.),sin(a*2.));
	float coarse=field(p*vec2(2.6,5.)+offset);
	float ripple=field(p*vec2(5.5,11.)-offset+coarse*1.27);
	float detail=field(p*vec2(22.3,44.6)+vec2(sin(a*3.),cos(3.*a))+2.3*ripple);
	float waves=.42*coarse+.33*ripple+.25*detail;
	float flicker=sin(a*3.+p.x*12.+p.y*19.+coarse*12.);
	float glint=smoothstep(.737,.963,.45*detail+.32*ripple+.23*coarse+.124*flicker);
	vec3 sea=mix(deep_color,shallow,.14+.54*waves+.094*flicker);
	if(p.y>1.78){
		vec4 edge=PROJECTION_MATRIX*VIEW_MATRIX*vec4(pos.x,-.552,1.89,1.);
		float waterline=.5+.5*edge.y/edge.w;
		vec2 uv=vec2(SCREEN_UV.x,waterline-(SCREEN_UV.y-waterline)*2.09);
		float shift=mix(.19,1.,smoothstep(1.8,3.81,p.y));
		uv+=vec2((ripple-.5)*.018+(detail-.5)*.012,(waves-.5)*.096+.0043*flicker)
			*vec2(PROJECTION_MATRIX[0][0]/2.88,abs(PROJECTION_MATRIX[1][1])/5.14)*shift;
		vec3 reflected=textureLod(scene,clamp(uv,vec2(.001),vec2(.999)),.71).rgb;
		float fresnel=1.-smoothstep(2.,8.5,p.y);
		sea=mix(sea,reflected,.17+.143*fresnel+.314*night);
		sea+=reflected*night*(.14+.36*detail);
		sea*=.73+.27*smoothstep(1.91,2.46,p.y);
	} else {
		sea=mix(sea,mix(vec3(.16,.353,.413),deep_color,.28)*(1.-.92*night),smoothstep(5.,36.,-p.y)*.77);
	}
	float bay=1.-smoothstep(-5.,1.8,p.y);
	float path=exp(-pow(abs(p.x-(21.3-p.y)*.067)/(.515+.465*coarse),2.));
	float shine=bay*path;
	sea+=spark*(.026*detail+glint*(.651+1.73*coarse+shine*3.)+shine*(.066+.168*detail))*(1.-.88*night);
	ALBEDO=sea;
}
