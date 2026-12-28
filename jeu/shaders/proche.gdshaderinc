global uniform float arbres_pres; // le feuillage plus proche que ca de la camera s'efface en pointilles
bool trop_pres(vec3 p, vec2 ecran, vec3 oeil) { float d = distance(p, oeil); return d < arbres_pres && fract(52.9829189 * fract(dot(ecran, vec2(0.06711056, 0.00583715)))) > smoothstep(arbres_pres * 0.55, arbres_pres, d); }
