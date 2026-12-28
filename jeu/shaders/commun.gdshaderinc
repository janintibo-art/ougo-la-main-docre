global uniform vec4 blanc_a;
global uniform vec4 blanc_b;
global uniform vec4 blanc_c;
global uniform float bord_monde;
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
vec4 triplan(sampler2D t, vec3 p, vec3 n, float e) {
#if CURRENT_RENDERER == RENDERER_MOBILE
	vec3 a = abs(n); vec3 q = p * e; vec3 gx = dFdx(q); vec3 gy = dFdy(q);   // casque seul : une lecture au lieu de trois, du cote ou la surface regarde
	if (a.y >= a.x && a.y >= a.z) return textureGrad(t, q.xz, gx.xz, gy.xz);
	return a.x > a.z ? textureGrad(t, q.zy, gx.zy, gy.zy) : textureGrad(t, q.xy, gx.xy, gy.xy);
#else
	vec3 w = pow(abs(n), vec3(4.0)); w /= (w.x + w.y + w.z);
	return texture(t, p.zy * e) * w.x + texture(t, p.xz * e) * w.y + texture(t, p.xy * e) * w.z;
#endif
}
