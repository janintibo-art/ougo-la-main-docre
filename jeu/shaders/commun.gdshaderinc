global uniform vec4 blanc_a;
global uniform vec4 blanc_b;
global uniform vec4 blanc_c;
global uniform float bord_monde;
#if CURRENT_RENDERER == RENDERER_MOBILE
// Casque seul : la lueur des six lampes les plus proches, calculee ici. Les lampes du moteur coutent 2 a 5 ms, meme quand il n'y en a que deux
global uniform vec4 lampe0; global uniform vec4 lueur0;
global uniform vec4 lampe1; global uniform vec4 lueur1;
global uniform vec4 lampe2; global uniform vec4 lueur2;
global uniform vec4 lampe3; global uniform vec4 lueur3;
global uniform vec4 lampe4; global uniform vec4 lueur4;
global uniform vec4 lampe5; global uniform vec4 lueur5;
vec4 une_lampe(vec4 l, vec4 t, vec3 p, vec3 n) {
	vec3 v = l.xyz - p; float d2 = dot(v, v); float q = d2 * l.w;   // l.w : un sur la portee au carre
	if (q >= 1.0) return vec4(0.0);
	float d = sqrt(d2) + 0.0001; float a = 1.0 - q * q; a *= a / d * t.w;
	a *= smoothstep(0.2, 0.7, dot(n, v) / d * 0.5 + 0.5); return vec4(t.rgb * a, a);
}
vec4 lampes(vec3 p, vec3 n) { // couleur, force
	vec4 s = vec4(0.0);
	s += une_lampe(lampe0, lueur0, p, n);
	s += une_lampe(lampe1, lueur1, p, n);
	s += une_lampe(lampe2, lueur2, p, n);
	s += une_lampe(lampe3, lueur3, p, n);
	s += une_lampe(lampe4, lueur4, p, n);
	s += une_lampe(lampe5, lueur5, p, n);
	return s;
}
vec3 eclairer(vec4 l, float g) { return l.rgb * (0.6 + 0.25 * smoothstep(0.10, 0.16, l.w + (g - 0.5) * 0.08) / max(l.w, 0.08)); }   // le meme halo peint que dans lumiere.gdshaderinc
#endif
#if CURRENT_RENDERER == RENDERER_MOBILE
uniform sampler2D traits : repeat_enable, filter_linear_mipmap;
#else
uniform sampler2D traits : repeat_enable, filter_linear_mipmap_anisotropic;
#endif

float zone_blanche(vec4 z, vec3 p, float n) {
	if (z.w <= 0.0) return 0.0;
	return 1.0 - smoothstep(-0.25, 0.25, distance(p.xz, z.xyz.xz) - z.w - (n - 0.5) * 5.0);
}
// monde efface : papier clair, il ne reste que l'encre
vec3 effacer(vec3 c, vec3 p, float n, float trait_) {
	float b = max(zone_blanche(blanc_a, p, n), zone_blanche(blanc_b, p, n));
	b = max(b, zone_blanche(blanc_c, p, n));
	b = max(b, smoothstep(bord_monde - 1.0, bord_monde + 0.5, max(abs(p.x), abs(p.z)) + (n - 0.5) * 7.0));
	float g = dot(c, vec3(0.3, 0.6, 0.1));
	vec3 papier = mix(vec3(0.60, 0.58, 0.74), vec3(0.86, 0.83, 0.90), smoothstep(0.0, 0.45, g)) * mix(0.86, 1.04, trait_);
	return mix(c, papier, b);
}
float bruit_monde(vec3 p) { return texture(traits, p.xz * 0.021).g; }
bool pres_blanc(vec3 p) { // assez pres d'une page blanche ou du bord du monde pour que effacer() change quelque chose ?
	return max(abs(p.x), abs(p.z)) > bord_monde - 4.6 || (blanc_a.w > 0.0 && distance(p.xz, blanc_a.xz) < blanc_a.w + 2.8) || (blanc_b.w > 0.0 && distance(p.xz, blanc_b.xz) < blanc_b.w + 2.8) || (blanc_c.w > 0.0 && distance(p.xz, blanc_c.xz) < blanc_c.w + 2.8);
}
vec3 effacer_pres(vec3 c, vec3 p, float trait_) { return pres_blanc(p) ? effacer(c, p, textureLod(traits, p.xz * 0.021, 0.0).g, trait_) : c; }   // loin des pages blanches, rien a lire ni a calculer
#if CURRENT_RENDERER == RENDERER_MOBILE
// La version reduite a lire, calculee une fois pour toutes les lectures. textureGrad ferait pareil, mais il coute tres cher a la carte graphique du casque
float recul(vec3 p) { vec3 x = dFdx(p); vec3 y = dFdy(p); return 0.5 * log2(max(dot(x, x), dot(y, y)) + 1e-9) + 8.4; }   // 9 pour une image de 512 points, moins un peu : plus net
#endif
vec4 triplan(sampler2D t, vec3 p, vec3 n, float e) {
#if CURRENT_RENDERER == RENDERER_MOBILE
#ifdef SANS_TEXTURE
	return vec4(0.5);
#endif
	vec3 a = abs(n); vec3 q = p * e;   // casque seul : une lecture au lieu de trois, du cote ou la surface regarde
	return textureLod(t, a.y >= a.x && a.y >= a.z ? q.xz : a.x > a.z ? q.zy : q.xy, recul(p) + log2(e));
#else
	vec3 w = pow(abs(n), vec3(4.0)); w /= (w.x + w.y + w.z);
	return texture(t, p.zy * e) * w.x + texture(t, p.xz * e) * w.y + texture(t, p.xy * e) * w.z;
#endif
}
