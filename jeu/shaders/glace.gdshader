shader_type spatial;
render_mode specular_disabled, depth_draw_opaque;
// glace fine et prisons de glace : bleu clair, transparente, qui se fele
#include "res://shaders/commun.gdshaderinc"
instance uniform float fele = 0.0;
instance uniform float voile = 0.80;
varying vec3 pm; varying vec3 nm; varying float grain;
void vertex() { pm = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; nm = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	vec4 tr = triplan(traits, pm, nm, 0.30); vec4 t1 = texture(traits, pm.xz * 0.05 + pm.y * 0.05); grain = tr.r;
	vec3 c = mix(vec3(0.20, 0.58, 0.86), vec3(0.42, 0.84, 0.96), smoothstep(0.42, 0.52, t1.g + (tr.b - 0.5) * 0.3));
	float l = 1.0 - smoothstep(0.004, 0.012 + fele * 0.05, abs(t1.b - tr.g * 0.45 - 0.275)); float l2 = 1.0 - smoothstep(0.003, 0.010 + fele * 0.05, abs(t1.r - tr.b * 0.45 - 0.275));
	c = mix(c, vec3(1.0), max(l * (0.45 + 0.55 * fele), l2 * (0.15 + 0.85 * fele)));
	float r = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0) * (1.0 - abs(nm.y) * 0.85);
	ALBEDO = effacer(mix(c, vec3(0.95, 1.0, 1.0), r * 0.5), pm, bruit_monde(pm), tr.r); ALPHA = clamp(voile + r * 0.2 + max(l, l2) * 0.15, 0.0, 1.0); ROUGHNESS = 1.0;
#if CURRENT_RENDERER == RENDERER_MOBILE
	EMISSION = ALBEDO * eclairer(lampes(pm, normalize(nm)), grain);
#endif
}
#include "res://shaders/lumiere.gdshaderinc"
