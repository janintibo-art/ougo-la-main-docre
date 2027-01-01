shader_type spatial;
render_mode specular_disabled;
#include "res://shaders/commun.gdshaderinc"
uniform vec3 pre_a : source_color = vec3(1.0, 0.76, 0.36);
uniform vec3 pre_b : source_color = vec3(0.98, 0.58, 0.36);
uniform vec3 pre_c : source_color = vec3(0.45, 0.78, 0.55);
uniform vec3 terre : source_color = vec3(0.98, 0.86, 0.66);
uniform vec3 sable : source_color = vec3(1.0, 0.91, 0.72);
uniform vec3 roche_a : source_color = vec3(0.80, 0.42, 0.42);
uniform vec3 roche_b : source_color = vec3(0.96, 0.62, 0.42);
uniform vec3 roche_c : source_color = vec3(0.55, 0.30, 0.50);
uniform vec3 vase : source_color = vec3(0.3, 0.35, 0.55);
uniform float lagon_h = -100.0;   // au-dessous, on est sous l'eau : sable clair, reflets de lumiere
uniform float raide = 0.0;       // plus c'est haut, plus la neige tient sur les pentes
uniform float vase_h = -100.0;   // au-dessous, c'est de la vase
uniform vec3 glace_a : source_color = vec3(0.62, 0.92, 1.0);
uniform vec3 glace_b : source_color = vec3(0.30, 0.62, 0.95);
varying vec3 pm; varying vec3 nm; varying float grain;
void vertex() { pm = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; nm = NORMAL; }
void fragment() {
	vec4 tr = triplan(traits, pm, nm, 0.23);
#if CURRENT_RENDERER == RENDERER_MOBILE
	float rc = recul(pm);
#define LIRE(u, e) textureLod(traits, (u) * (e), rc + log2(e))
#else
	vec2 dx = dFdx(pm.xz); vec2 dy = dFdy(pm.xz);
#define LIRE(u, e) textureGrad(traits, (u) * (e), dx * (e), dy * (e))
#endif
	grain = tr.r; float pente = nm.y + raide + (tr.b - 0.5) * 0.10; vec3 pre = vec3(0.0); vec3 r = vec3(0.0);
	if (pente > 0.74) { // la prairie seulement ou on la voit, la falaise aussi : c'est le sol qui couvre le plus d'image
	vec4 tg = LIRE(pm.xz, 0.017); vec4 tf = LIRE(pm.xz, 0.11);
	// prairie en touches de couleur
	pre = mix(pre_a, pre_b, smoothstep(0.50, 0.56, tg.g + (tf.r - 0.5) * 0.25));
	pre = mix(pre, pre_c, smoothstep(0.52, 0.58, tg.b + (tf.r - 0.5) * 0.3 + COLOR.b * 0.6 - 0.12));
	pre *= mix(0.90, 1.10, smoothstep(0.42, 0.58, tf.g)) * mix(0.93, 1.07, tr.r);
	pre = mix(pre, mix(vase, vase * 1.45, smoothstep(0.50, 0.55, tf.b + (tg.g - 0.5) * 0.4)) * mix(0.92, 1.08, tr.r), 1.0 - smoothstep(vase_h - 0.12, vase_h + 0.12, pm.y + (tf.r - 0.5) * 0.3));
	// chemins et rives
	pre = mix(pre, terre * mix(0.92, 1.06, tr.b), smoothstep(0.42, 0.58, COLOR.r + (tf.r - 0.5) * 0.5));
	pre = mix(pre, sable * mix(0.95, 1.05, tr.b), smoothstep(0.45, 0.55, COLOR.g + (tf.g - 0.5) * 0.3));
	// glace : grands aplats bleus, felures blanches et reflets en coups de pinceau (l'alpha du masque)
	float gl = smoothstep(0.42, 0.58, 1.0 - COLOR.a + (tf.r - 0.5) * 0.25);
	if (gl > 0.0) {
		vec4 t1 = LIRE(pm.xz, 0.045); vec4 t2 = LIRE(pm.xz * vec2(1.0, 0.117) + pm.zx * 0.067, 0.30);
		vec3 ice = mix(glace_b, glace_a, smoothstep(0.44, 0.52, t1.g + (tf.b - 0.5) * 0.3)); ice = mix(ice, vec3(0.93, 0.99, 1.0), smoothstep(0.60, 0.66, t2.b) * 0.75);
		ice = mix(ice, vec3(1.0), (1.0 - smoothstep(0.006, 0.016, abs(t1.b - tf.g * 0.35 - 0.325))) * 0.8);
		pre = mix(pre, ice * mix(0.94, 1.05, tr.r), gl); pre = mix(pre, vec3(0.97, 0.98, 1.0), smoothstep(0.02, 0.3, gl) * (1.0 - smoothstep(0.7, 0.98, gl)));
	}
	}
	// falaises en strates peintes
	if (pente < 0.80) {
	// de larges couches qui ondulent a peine ; par endroits elles s'effacent dans un grand aplat, pour laisser l'oeil se reposer
	float s = pm.y * 0.50 + sin(pm.x * 0.13 + pm.z * 0.09) * 0.42 + sin(pm.z * 0.21 - pm.x * 0.15 + 1.7) * 0.22 + (tr.g - 0.5) * 0.22; float k = fract(s);
	float net = smoothstep(-0.35, 0.45, sin(pm.x * 0.083 - pm.z * 0.061 + pm.y * 0.16) + sin(pm.z * 0.117 + pm.x * 0.047 - pm.y * 0.11 + 2.0) * 0.8);
	r = mix(roche_a, roche_b, mix(0.45, smoothstep(0.40, 0.50, k) - smoothstep(0.90, 0.98, k), mix(0.30, 1.0, net))); r = mix(r, roche_c, smoothstep(0.07, 0.03, k) * smoothstep(0.35, 0.75, net) * 0.8);
	r *= mix(0.86, 1.12, tr.r);
	}
	vec3 c = mix(r, pre, smoothstep(0.74, 0.80, pente));
	float encre = smoothstep(0.66, 0.73, pente) * (1.0 - smoothstep(0.79, 0.86, pente));
	c = mix(c, vec3(0.20, 0.06, 0.13), encre * 0.8);
	if (pm.y < lagon_h) { // les reflets du soleil dansent sur le fond
		float a = texture(traits, pm.xz * 0.045 + vec2(TIME * 0.010, 0.0)).g; float b = texture(traits, pm.xz * 0.06 - vec2(0.0, TIME * 0.013)).b; float pf = smoothstep(0.0, 5.0, lagon_h - pm.y);
		c = mix(c, c * vec3(0.42, 0.74, 0.90), 0.45 + 0.45 * pf) + vec3(0.22, 0.32, 0.28) * (1.0 - smoothstep(0.012, 0.045, abs(a - b))) * smoothstep(0.5, 0.8, nm.y) * smoothstep(0.0, 0.8, lagon_h - pm.y);
	}
	ALBEDO = effacer_pres(c, pm, tr.r);
#if CURRENT_RENDERER == RENDERER_MOBILE
	EMISSION = ALBEDO * eclairer(lampes(pm, normalize(nm)), grain);
#endif
	ROUGHNESS = 1.0;
}
#ifndef SANS_LUMIERE
#include "res://shaders/lumiere.gdshaderinc"
#endif
