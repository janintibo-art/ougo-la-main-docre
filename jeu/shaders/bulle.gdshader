shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled;
// une peau de savon : presque rien au milieu, un bord clair et irise
varying vec3 pl;
void vertex() { pl = VERTEX; VERTEX += NORMAL * 0.02 * sin(TIME * 2.3 + VERTEX.y * 4.0 + VERTEX.x * 3.0); }
void fragment() {
	float b = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0); float bord = smoothstep(0.62, 0.86, b);
	vec3 iris = 0.5 + 0.5 * cos(vec3(0.0, 2.1, 4.2) + pl.y * 3.0 + TIME * 0.5 + b * 4.0);
	ALBEDO = mix(vec3(0.72, 0.96, 1.0), mix(vec3(1.0), iris, 0.35), bord); ALPHA = 0.08 + 0.62 * bord;
}
