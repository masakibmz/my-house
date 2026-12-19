shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform float phase;
uniform float rain;
uniform float blossom;
float seed(vec2 p){
	return fract(sin(dot(p,vec2(39.12,78.013)))*7578.325);
}
float drizzle(vec2 p,float layer,float cycles,float speed){
	float slant=.196+layer*.049+.021*sin(phase*6.2831853);
	vec2 g=vec2((p.x+p.y*slant)*(.933+.329*layer),p.y*.484)*layer;
	g.y+=seed(vec2(floor(g.x),layer))*9.;
	g.y-=cycles*speed*phase;
	vec2 cell=vec2(floor(g.x),mod(floor(g.y),cycles));
	vec2 local=fract(g)-.5;
	float id=seed(cell);
	float longness=.064+.231*seed(cell+7.);
	float drift=(seed(cell+21.)-.5)*.049;
	local.x-=(id-.5)*.777+drift*local.y;
	float radius=.009+.011*layer+.004*seed(cell+1.);
	float streak=exp(-pow(abs(local.x)/radius,2.)*1.56);
	streak*=1.-smoothstep(.0,longness,abs(local.y));
	return streak*step(.234,id)*(.14+seed(cell+61.)*.86);
}
void fragment(){
	vec2 p=UV*vec2(96.,13.);
	float alpha=0.;
	vec3 color=vec3(.648,.753,.854);
	if(rain>.001){
		float sheets=drizzle(p,1.52,17.,3.)*.193;
		sheets+=drizzle(p,2.65,23.,3.)*.108;
		sheets+=drizzle(p,3.82,30.,3.)*.061;
		alpha=rain*(sheets+.004);
	}
	if(blossom>.001){
		vec2 grid=p*vec2(1.23,1.14);
		grid.y-=phase*9.;
		grid.x+=sin(phase*12.56637+floor(grid.y)*6.2831853/9.)*.48;
		float id=seed(vec2(floor(grid.x),mod(floor(grid.y),9.)));
		vec2 q=fract(grid)-vec2(.25+id*.5,.5);
		q.y+=sin(id*44.+phase*18.84956)*.21;
		float ang=phase*12.56637+id*36.;
		vec2 z=mat2(vec2(cos(ang),sin(ang)),vec2(-sin(ang),cos(ang)))*q;
		if(length(z*vec2(1.,1.9))<.032+id*.024 && id>.36){
			color=vec3(1.,.41+id*.31,.58+id*.26);
			alpha=blossom;
		}
	}
	// Subtle falloff in the lens, behind the HUD in both viewports.
	vec2 c=SCREEN_UV-.5;
	float fade=.189*smoothstep(.1,.58,dot(c,c));
	float total=alpha+fade*(1.-alpha);
	ALBEDO=(color*alpha+vec3(.024,.024,.044)*fade*(1.-alpha))/max(.00001,total);
	ALPHA=total;
}
