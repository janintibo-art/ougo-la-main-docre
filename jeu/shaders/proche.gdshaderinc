global uniform float arbres_pres; // le feuillage plus proche que ca de la camera s'efface en pointilles
global uniform vec4 ougo;         // la tete d'Ougo, et le rayon du trou qui s'ouvre dans ce qui le cache
bool trop_pres(vec3 p, vec2 ecran, vec3 oeil) {
	if (ougo.w > 0.0 && p.y < ougo.y - 0.8) return false;   // sous les pieds d'Ougo, rien ne le cache
	float g = fract(52.9829189 * fract(dot(ecran, vec2(0.06711056, 0.00583715)))); float d = distance(p, oeil);
	if (d < arbres_pres && g > smoothstep(arbres_pres * 0.55, arbres_pres, d)) return true;
	if (ougo.w <= 0.0) return false;
	vec3 u = ougo.xyz - oeil; float l = length(u); u /= l; float s = dot(p - oeil, u); float r = length(p - oeil - u * s);
	return s < l - 0.9 * smoothstep(0.75, 1.15, r) && g > smoothstep(ougo.w * 0.7, ougo.w, r);   // tout pres de l'axe, meme l'encre du fond s'efface
}
