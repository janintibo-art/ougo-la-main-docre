shader_type spatial;
render_mode unshaded, depth_test_disabled, blend_mix, shadows_disabled, fog_disabled;
// Le panneau du casque : sa texture est plus fine que l'ecran, et sans versions reduites. Un seul point lu par pixel fait onduler les lettres
// des que la tete bouge. On lit donc plusieurs points repartis dans le pixel, et on fait la moyenne (couleur pesee par l'opacite : pas de lisere sombre).
uniform sampler2D page : source_color, filter_linear, repeat_disable;
uniform int points = 8;   // 8 ou 4
const vec2 P[8] = { vec2(0.0625, -0.1875), vec2(-0.0625, 0.1875), vec2(0.3125, 0.0625), vec2(-0.1875, -0.3125), vec2(-0.3125, 0.3125), vec2(-0.4375, -0.0625), vec2(0.1875, 0.4375), vec2(0.4375, -0.4375) };
const vec2 Q[4] = { vec2(-0.125, -0.375), vec2(0.375, -0.125), vec2(-0.375, 0.125), vec2(0.125, 0.375) };
void fragment() {
	vec2 dx = dFdx(UV); vec2 dy = dFdy(UV); vec4 s = vec4(0.0);
	for (int i = 0; i < points; i++) { vec2 o = points == 4 ? Q[i] : P[i]; vec4 c = textureLod(page, UV + dx * o.x + dy * o.y, 0.0); s += vec4(c.rgb * c.a, c.a); }
	ALBEDO = s.rgb / max(s.a, 0.0001); ALPHA = s.a / float(points);
}
