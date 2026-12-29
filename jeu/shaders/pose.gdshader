shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
uniform float ok = 1.0;
void fragment() { float r = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.5); float b = step(0.5, fract((SCREEN_UV.x + SCREEN_UV.y) * 60.0));
	ALBEDO = ok > 1.5 ? vec3(0.10, 0.80, 0.35) : mix(vec3(1.0, 0.05, 0.1), vec3(0.95, 0.25, 0.02), ok); ALPHA = clamp(r * 0.60 + 0.12 + 0.10 * b, 0.0, 0.9); }
