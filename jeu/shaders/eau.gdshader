shader_type spatial;
render_mode specular_disabled, unshaded, cull_disabled;
#include "res://shaders/commun.gdshaderinc"
uniform sampler2D hauteurs : filter_linear, repeat_disable;
uniform float taille = 160.0;
uniform float niveau = -0.45;
uniform vec3 clair : source_color = vec3(0.24, 0.84, 0.82);
uniform vec3 fonce : source_color = vec3(0.05, 0.50, 0.70);
uniform vec3 trait : source_color = vec3(0.75, 1.0, 0.95);
uniform vec3 bord : source_color = vec3(1.0, 0.99, 0.93);
uniform float lave = 0.0; // epaisse et lente, avec des croutes
varying vec3 pm;
void vertex() { pm = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 uv = (pm.xz - NODE_POSITION_WORLD.xz) / taille + 0.5;
	float prof = niveau - texture(hauteurs, uv).r;
	float vite = mix(1.0, 0.45, lave);
	float n = texture(traits, pm.xz * 0.05 + vec2(TIME * 0.012 * vite, 0.0)).g; float n2 = texture(traits, pm.xz * 0.09 - vec2(0.0, TIME * 0.016 * vite)).b;
	vec3 c = mix(clair, fonce, smoothstep(0.9, 3.0, prof + (n - 0.5) * 1.2));
	// rides dessinees au trait
	float ride = abs(n - n2); c = mix(c, trait, (1.0 - smoothstep(mix(0.008, 0.016, lave), mix(0.02, 0.034, lave), ride)) * mix(0.55, 0.85, lave));
	float v = prof + (n2 - 0.5) * 0.5 + sin(TIME * 1.1 + n * 9.0) * 0.07;
	float ecume = max(1.0 - smoothstep(0.24, 0.30, v), (smoothstep(0.52, 0.56, v) - smoothstep(0.62, 0.67, v)) * 0.8);
	if (lave > 0.5) { // plaques de croute, cernees d'un trait clair
		float cr = texture(traits, pm.xz * 0.032 + vec2(TIME * 0.004, TIME * 0.003)).r + n * 0.35; c = mix(c, c * vec3(0.66, 0.50, 0.62), smoothstep(0.86, 0.90, cr)); c = mix(c, trait, (smoothstep(0.82, 0.86, cr) - smoothstep(0.86, 0.90, cr)) * 0.7); ecume *= 0.9;
	}
	c = mix(c, bord, ecume);
	if (!FRONT_FACING) c = mix(clair, trait, (1.0 - smoothstep(0.02, 0.09, ride)) * 0.8 + 0.25);   // d'en dessous : un plafond de lumiere qui danse
	ALBEDO = effacer(c, pm, bruit_monde(pm), 0.5);
}
