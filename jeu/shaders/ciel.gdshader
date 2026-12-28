shader_type sky;
uniform sampler2D traits : repeat_enable, filter_linear_mipmap;
uniform vec3 bas : source_color = vec3(1.0, 0.80, 0.58);
uniform vec3 milieu : source_color = vec3(1.0, 0.58, 0.55);
uniform vec3 haut : source_color = vec3(0.36, 0.52, 0.86);
uniform float nuit = 0.0;
uniform vec3 astre : source_color = vec3(1.0, 0.95, 0.62);
uniform vec3 astre_b : source_color = vec3(1.0, 0.55, 0.22);
uniform vec3 rayons : source_color = vec3(1.0, 0.42, 0.22);
uniform vec3 nuage : source_color = vec3(1.0, 0.95, 0.88);
uniform float etoiles = 0.0;
void sky() {
	float y = EYEDIR.y; vec2 p = EYEDIR.xz / (abs(y) + 0.35); float n = texture(traits, p * 0.16).g; float t = texture(traits, p * 0.55).r;
	vec3 c = mix(bas, milieu, smoothstep(0.02, 0.32, y + (n - 0.5) * 0.12)); c = mix(c, haut, smoothstep(0.28, 0.85, y + (n - 0.5) * 0.2));
	c *= mix(0.96, 1.04, t);
	float nu = smoothstep(0.55, 0.6, texture(traits, p * 0.10 + vec2(TIME * 0.0012, 0.0)).b + (t - 0.5) * 0.12) * smoothstep(0.0, 0.12, y);
	// etoiles peintes au doigt
	vec2 ge = p * 13.0; vec2 ie = floor(ge); float he = fract(sin(dot(ie, vec2(12.98, 78.23))) * 43758.5); float et = (1.0 - smoothstep(0.05, 0.13, length(fract(ge) - 0.5 - vec2(he - 0.5, fract(he * 7.0) - 0.5) * 0.5))) * step(0.74, he) * smoothstep(0.12, 0.45, y);
	c = mix(c, vec3(1.0, 0.98, 0.82), et * etoiles * (0.65 + 0.35 * sin(TIME * 1.7 + he * 40.0)));
	c = mix(c, nuage, nu * 0.75);
	// soleil peint en cercles et rayons
	vec3 s = normalize(vec3(-0.43, 0.50, 0.55)); float a = acos(clamp(dot(EYEDIR, s), -1.0, 1.0)); vec3 u = normalize(cross(s, vec3(0.0, 1.0, 0.0))); vec3 w = cross(u, s);
	float an = atan(dot(EYEDIR, w), dot(EYEDIR, u)); a += (t - 0.5) * 0.012;
	float disque = 1.0 - smoothstep(0.100, 0.104, a); float anneau = smoothstep(0.122, 0.126, a) - smoothstep(0.136, 0.140, a);
	float rayon = (smoothstep(0.155, 0.16, a) - smoothstep(0.215, 0.225, a)) * smoothstep(0.55, 0.7, sin(an * 14.0) * 0.5 + 0.5);
	float spire = smoothstep(0.35, 0.5, sin(a * 190.0 - an)) * disque;
	c = mix(c, astre, disque); c = mix(c, astre_b, spire * 0.8); c = mix(c, rayons, max(anneau, rayon) * 0.9);
	// voute de la grotte : constellations peintes
	vec2 g = p * 9.0; vec2 f = fract(g) - 0.5; vec2 id = floor(g); float h = fract(sin(dot(id, vec2(12.98, 78.23))) * 43758.5);
	vec3 v = mix(vec3(0.10, 0.05, 0.22), vec3(0.20, 0.09, 0.34), n); v += vec3(0.4, 1.0, 0.9) * (1.0 - smoothstep(0.05, 0.12, length(f - (h - 0.5) * 0.5))) * step(0.72, h);
	COLOR = mix(c, v, nuit);
}
