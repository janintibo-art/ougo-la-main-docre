shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Un ruban de vent : des plumes opaques glissent tout droit, montent devant l'obstacle, puis se penchent. Tout est calcule ici, le jeu ne donne que le trajet.
instance uniform vec4 trajet = vec4(12.0, 0.0, 0.0, 1.0);   // longueur a plat, montee, penchant, largeur (1 = ruban ordinaire)
instance uniform vec4 couleur : source_color = vec4(0.37, 0.85, 0.82, 1.0);
instance uniform float vise = 0.0;   // 1 : pointilles de la visee
instance uniform float force = 1.0;
varying float clair;
vec2 lieu(float s) { // (devant, haut)
	if (s < trajet.x) return vec2(s, 0.0);
	if (s < trajet.x + trajet.y) return vec2(trajet.x, s - trajet.x);
	return vec2(trajet.x + min(s - trajet.x - trajet.y, trajet.z), trajet.y);
}
void vertex() {
	float total = max(trajet.x + trajet.y + trajet.z, 1.0); float h = COLOR.r;
	float s = fract(UV2.x + TIME * mix(4.2, 1.2, vise) / total) * total;
	float bout = smoothstep(0.0, 0.9, s) * smoothstep(0.0, 0.9, total - s) * force;
	float ici = s + UV.x * mix(1.15, 0.42, vise) * bout;
	vec2 a = lieu(clamp(ici - 0.7, 0.0, total)); vec2 b = lieu(clamp(ici + 0.7, 0.0, total)); vec2 q = (a + b) * 0.5; vec2 u = normalize(b - a + vec2(0.0001, 0.0));
	vec2 n = vec2(-u.y, u.x);
	float leve = mix(0.18 + h * 0.75, h * 1.9 - 0.95, clamp(u.y, 0.0, 1.0)) + sin(ici * 1.6 - TIME * 3.0 + UV2.x * 40.0) * 0.07 * (1.0 - vise);
	float cote = UV2.y * 1.05 * trajet.w + sin(ici * 0.9 + UV2.x * 60.0) * 0.10 * (1.0 - vise);
	float large = UV.y * mix(0.085, 0.10, vise) * (1.0 - pow(abs(UV.x) * 1.9, 3.0)) * bout;
	vec2 p = q + n * leve;
	VERTEX = vec3(cote + large, p.y, p.x); NORMAL = vec3(0.0, n.y, n.x);
	clair = fract(UV2.x * 7.3);
}
void fragment() { ALBEDO = mix(couleur.rgb, vec3(1.0, 0.98, 0.93), step(0.62, clair) * 0.75 * (1.0 - vise)) * (UV.y > 0.0 ? 1.0 : 0.9); }
