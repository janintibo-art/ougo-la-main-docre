#ifdef ARBRE
#include "res://shaders/proche.gdshaderinc"
varying vec3 pc;
#endif
uniform float largeur = 0.016;
uniform float vent = 0.0;
instance uniform float empreinte = 0.0;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	if (vent > 0.0) {
		float k = max(VERTEX.y, 0.0) * vent; float t = TIME * 1.6 + o.x * 0.35 + o.z * 0.27;
		VERTEX.x += (sin(t) + 0.4 * sin(t * 2.3 + VERTEX.y)) * k; VERTEX.z += cos(t * 0.8) * k * 0.6;
	}
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
#ifdef ARBRE
	pc = w;
#endif
	float d = distance(w, CAMERA_POSITION_WORLD);
	float e = length(MODEL_MATRIX[0].xyz);
	float irr = 0.75 + 0.5 * sin(w.x * 7.0 + w.y * 9.0 + w.z * 8.0);
	VERTEX += normalize(NORMAL) * largeur * irr * clamp(d * 0.12, 0.35, 3.0) / max(e, 0.01);
}
void fragment() {
#ifdef ARBRE
	if (!IN_SHADOW_PASS && trop_pres(pc, FRAGCOORD.xy, CAMERA_POSITION_WORLD)) discard;
#endif
	ALBEDO = mix(vec3(0.075, 0.022, 0.06), vec3(1.0, 0.24, 0.03), empreinte); }
