shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform sampler2D street : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform float rain;
uniform float phase;
varying vec3 point;
void vertex(){
	point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float hash2(vec2 p){
	vec3 u=fract(p.xyx*vec3(.131,.117,.097));
	u+=dot(u,u.yzx+33.33);
	return fract((u.x+u.y)*u.z);
}
float field(vec2 p){
	vec2 a=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash2(a),hash2(a+vec2(1,0)),f.x),
		mix(hash2(a+vec2(0,1)),hash2(a+1.),f.x),f.y);
}
void fragment(){
	if(rain<.003){discard;}
	vec2 p=point.xz;
	float grain=field(p*vec2(39.,91.))-.5;
	float wet=field(p*vec2(2.88,5.6))+.42*grain;
	vec2 local=fract(p*3.)-.5;
	float age=fract(hash2(floor(p*3.))+phase*17.);
	float ripple=sin((length(local)-age*.44)*62.)*(1.-smoothstep(.0,.43,abs(length(local)-age*.44)*6.))*(1.-age)*age;
	vec4 edge=PROJECTION_MATRIX*VIEW_MATRIX*vec4(point.x,0.,.328,1.);
	float line=.5+.5*edge.y/edge.w;
	vec2 uv=vec2(SCREEN_UV.x, line-(SCREEN_UV.y-line)*3.);
	uv+=vec2(grain*.0034,grain*.038+ripple*.048)*vec2(PROJECTION_MATRIX[0][0]/2.88,abs(PROJECTION_MATRIX[1][1])/5.14);
	vec3 glow=textureLod(street,clamp(uv,vec2(0.),vec2(1.)),1.19).rgb;
	float intensity=length(glow);
	float mask=smoothstep(.08,.56,p.y)*(1.-smoothstep(1.52,1.806,p.y));
	ALBEDO=glow*.9+vec3(.041,.053,.083)*max(0.,ripple);
	ALPHA=rain*mask*(.081+.27*smoothstep(.18,.66,wet))*(.36+.64*smoothstep(.029,.72,intensity));
}
