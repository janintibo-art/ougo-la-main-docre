#include "res://shaders/commun.gdshaderinc"
#ifdef ARBRE
#include "res://shaders/proche.gdshaderinc"
#endif
uniform float vent = 0.0;
uniform float lueur = 0.0;
uniform float teinte_instance = 0.0;
instance uniform float empreinte = 0.0;
instance uniform float eclat = 0.0;
instance uniform float pale = 0.0;
instance uniform float allume = 0.0; // brille de l'interieur
instance uniform float vif = 0.0;   // garde ses couleurs meme dans le Blanc
instance uniform vec4 couleur : source_color = vec4(1.0);
varying vec3 pm; varying vec3 nm; varying float grain; varying flat vec3 ti; varying flat vec4 etat; varying flat float garde;
#if CURRENT_RENDERER == RENDERER_MOBILE
varying vec4 lampe;
#endif
void vertex() {
	etat = vec4(empreinte, eclat, pale, allume); garde = vif;   // lus une fois par sommet : les relire a chaque pixel coute cher dans un casque
	vec3 o = MODEL_MATRIX[3].xyz;
	if (vent > 0.0) {
		float k = max(VERTEX.y, 0.0) * vent; float t = TIME * 1.6 + o.x * 0.35 + o.z * 0.27;
		VERTEX.x += (sin(t) + 0.4 * sin(t * 2.3 + VERTEX.y)) * k; VERTEX.z += cos(t * 0.8) * k * 0.6;
	}
	pm = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; nm = normalize(mat3(MODEL_MATRIX) * NORMAL);
#if CURRENT_RENDERER == RENDERER_MOBILE
	lampe = lampes(pm, nm);   // par sommet : les objets ont assez de points
#endif
	float a = fract(sin(dot(floor(o.xz * 3.0), vec2(12.9, 78.2))) * 43758.5);
	ti = mix(vec3(1.0), mix(vec3(1.12, 0.86, 0.92), vec3(0.94, 1.08, 1.1), a), teinte_instance) * couleur.rgb;
}
void fragment() {
#ifdef ARBRE
	if (!IN_SHADOW_PASS && trop_pres(pm, FRAGCOORD.xy, CAMERA_POSITION_WORLD)) discard;
#endif
	vec4 tr = triplan(traits, pm, nm, 0.42);
	grain = tr.r;
	vec3 c = COLOR.rgb * ti * mix(0.84, 1.14, tr.b);
	// copie peinte : ocre lumineux et pointilles blancs
	if (etat.x > 0.0) { float bandes = smoothstep(0.55, 0.62, sin((pm.y * 1.0 + tr.g * 0.35) * 16.0 - TIME * 1.5) * 0.5 + 0.5);
	vec3 oc = mix(c, mix(vec3(0.90, 0.13, 0.02), vec3(1.0, 0.42, 0.06), bandes), 0.55);
	c = mix(c, oc, etat.x); }
	c = mix(effacer_pres(c, pm, tr.r), c, max(garde, etat.x));
	c = mix(c, mix(vec3(0.62, 0.60, 0.78), vec3(0.96, 0.94, 0.98), smoothstep(0.0, 0.4, dot(c, vec3(0.3, 0.6, 0.1)))), etat.z);
#ifdef ARBRE
	if (!FRONT_FACING) c *= vec3(0.62, 0.50, 0.55);
#endif
	ALBEDO = mix(c, vec3(1.0), etat.y);
	float r = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0); r *= r * r;
	EMISSION = c * (lueur + etat.w) + vec3(1.0, 0.38, 0.08) * etat.x * (0.05 + r * 0.45) + vec3(1.0, 0.75, 0.55) * smoothstep(0.35, 0.5, r) * 0.05 + vec3(etat.y * 0.6);
#if CURRENT_RENDERER == RENDERER_MOBILE
	EMISSION += ALBEDO * eclairer(lampe, tr.r);
#endif
	ROUGHNESS = 1.0;
}
#ifndef SANS_LUMIERE
#include "res://shaders/lumiere.gdshaderinc"
#endif
