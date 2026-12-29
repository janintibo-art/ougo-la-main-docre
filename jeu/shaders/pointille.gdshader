shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
// Un dessin qui attend sa peinture : le bord en tirets, l'interieur a peine teinte.
uniform float proche = 0.0;
varying vec3 pl;
void vertex() { pl = VERTEX; }
void fragment() {
	float r = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0); float bord = smoothstep(0.42, 0.60, r);
	float tirets = step(0.42, fract((pl.x + pl.y + pl.z) * 2.6 - TIME * 0.25));
	ALBEDO = mix(vec3(0.36, 0.30, 0.86), vec3(0.95, 0.30, 0.06), proche); ALPHA = clamp(bord * tirets * 0.95 + 0.22 + 0.10 * proche, 0.0, 1.0); }
