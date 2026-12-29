shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Un courant : des traits blancs qui filent dans son sens. UV.x = pas depuis le depart, UV.y = -1 a 1 en travers.
uniform sampler2D traits : filter_linear_mipmap, repeat_enable;
uniform float vite = 4.0; uniform float fond = 0.16;
uniform vec4 couleur : source_color = vec4(0.85, 1.0, 0.97, 1.0);
instance uniform float force = 1.0;
void fragment() {
	float s = UV.x - TIME * vite; float rang = floor((UV.y * 0.5 + 0.5) * 7.0); float g = fract(sin(rang * 12.9 + 4.1) * 437.5);
	float long_ = fract(s * (0.10 + g * 0.05) + g); float milieu = abs(fract((UV.y * 0.5 + 0.5) * 7.0) - 0.5 + sin(UV.x * 0.8 + g * 9.0) * 0.12);
	float trait_ = smoothstep(0.0, 0.10, long_) * smoothstep(0.52, 0.30, long_) * smoothstep(0.15 * (1.0 - long_), 0.05 * (1.0 - long_), milieu);
	ALBEDO = couleur.rgb; ALPHA = (trait_ * 0.95 + fond) * smoothstep(1.0, 0.78, abs(UV.y)) * force;
}
