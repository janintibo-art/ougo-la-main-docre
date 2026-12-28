// deux aplats, avec des coups de pinceau a la limite de l'ombre
void light() {
	float d = dot(NORMAL, LIGHT) * 0.5 + 0.5;
	if (LIGHT_IS_DIRECTIONAL) {
		float o = min(d, mix(0.30, 1.0, ATTENUATION));
		float b = smoothstep(0.46, 0.54, o + (grain - 0.5) * 0.30);
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * (b * 0.92 + smoothstep(0.80, 0.86, o + (grain - 0.5) * 0.22) * 0.16);
	} else {
		float f = ATTENUATION * smoothstep(0.2, 0.7, d);
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * (f * 0.6 + smoothstep(0.10, 0.16, f + (grain - 0.5) * 0.08) * 0.25);
	}
}
