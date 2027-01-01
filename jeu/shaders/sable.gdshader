shader_type spatial;
render_mode specular_disabled;
// le sable chanteur : dur, il est ride et calme ; quand ca chante, des ronds partent du chanteur. Opaque, leger pour un casque.
#include "res://shaders/commun.gdshaderinc"
uniform float chute = 0.0;                 // 1 : un rideau de sable qui tombe
instance uniform float danse = 0.0;
instance uniform vec4 origine = vec4(0.0);  // xyz : d'ou vient le chant
instance uniform vec4 couleur : source_color = vec4(1.0, 0.80, 0.42, 1.0);
instance uniform vec4 creux : source_color = vec4(0.95, 0.62, 0.36, 1.0);
varying vec3 pm; varying vec3 nm; varying float grain;
void vertex() { pm = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; nm = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	vec4 a = texture(traits, pm.xz * 0.11 + pm.y * 0.03); grain = a.r; float v;
	if (chute > 0.5) { float x = pm.x + pm.z; v = sin(x * 9.0 + a.g * 3.0) * 0.5 + 0.5; v = smoothstep(0.35, 0.65, v * 0.6 + 0.4 * (sin(pm.y * 2.2 + TIME * 9.0 + sin(x * 5.0) * 3.0) * 0.5 + 0.5)); }
	else {
		float dur = sin(pm.z * 5.0 + sin(pm.x * 0.9) * 1.3 + a.g * 3.0) * 0.5 + 0.5;
		float r = distance(pm.xz, origine.xz); float onde = sin(r * 4.2 - TIME * 11.0 + a.b * 1.2) * 0.5 + 0.5;
		v = smoothstep(0.38, 0.62, mix(dur * 0.8, onde, danse));
	}
	vec3 c = mix(creux.rgb, couleur.rgb, v) * mix(0.90, 1.08, a.b);
	c = mix(c, vec3(0.42, 0.93, 0.85), danse * (1.0 - v) * 0.42);
	ALBEDO = effacer(c, pm, bruit_monde(pm), a.r); EMISSION = c * 0.10 * danse; ROUGHNESS = 1.0;
#if CURRENT_RENDERER == RENDERER_MOBILE
	EMISSION += ALBEDO * eclairer(lampes(pm, normalize(nm)), grain);
#endif
}
#include "res://shaders/lumiere.gdshaderinc"
