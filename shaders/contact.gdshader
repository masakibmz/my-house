shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
void fragment(){
	// Subtle footprint beneath the model, supplementing dynamic SSAO.
	vec2 local = (UV - .5)*2.;
	float r = dot(local, local);
	ALBEDO = vec3(.014,.009,.006);
	ALPHA = .58*(1.-smoothstep(.05,.99,r));
}
