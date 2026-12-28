shader_type spatial;
render_mode unshaded, depth_test_disabled, cull_back, blend_mix, shadows_disabled, fog_disabled;
// sphere autour de la tete : ferme toute la vue (noir) ou seulement ses bords (tunnel, contre la nausee).
// VIEW part de chaque oeil : le tunnel est au meme endroit a gauche et a droite
uniform float noir = 0.0;
uniform float tunnel = 0.0;
void fragment() { ALBEDO = vec3(0.010, 0.002, 0.010); ALPHA = max(noir, tunnel * smoothstep(0.40, 0.66, acos(clamp(VIEW.z, -1.0, 1.0)))); }
