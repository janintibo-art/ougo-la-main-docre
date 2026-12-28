class_name Palettes
# Couleurs et lumieres de chaque terre. ciel et sol : reglages donnes tels quels aux shaders.
const TOUT := {
	"jour": {"amb": "#b3a2ea", "amb_e": 0.68, "brume": "#ffc7a0", "brume_de": 40.0, "brume_a": 190.0, "brume_d": 0.55, "soleil": "#fff0cc", "soleil_e": 0.86, "soleil_r": Vector3(-46, -38, 0), "page": "#efe8f2", "ciel": {}, "sol": {}, "eau": []},
	"grotte": {"amb": "#7a62c8", "amb_e": 0.55, "brume": "#2a1548", "brume_de": 22.0, "brume_a": 70.0, "brume_d": 0.9, "soleil": "#c9b8ff", "soleil_e": 0.62, "soleil_r": Vector3(-46, 30, 0), "page": "#efe8f2", "ciel": {"nuit": 1.0},
		"sol": {"pre_a": "#8a6fd8", "pre_b": "#6a58c0", "pre_c": "#3fa3a8", "terre": "#c79ae0", "sable": "#d8b4ee", "roche_a": "#5a3f8c", "roche_b": "#7b58b0", "roche_c": "#35215e"}, "eau": ["#4a6fe0", "#2a2a86"]},
	"marais": {"amb": "#7f8be8", "amb_e": 0.74, "brume": "#4fb9bd", "brume_de": 18.0, "brume_a": 120.0, "brume_d": 0.72, "soleil": "#d6ecff", "soleil_e": 0.66, "soleil_r": Vector3(-44, -38, 0), "page": "#9fb6cf",
		"ciel": {"bas": "#6fe0cf", "milieu": "#3f8fc4", "haut": "#2b2f7e", "astre": "#fff6d0", "astre_b": "#ffd58a", "rayons": "#bff5ee", "nuage": "#a9e8e4", "etoiles": 1.0},
		"sol": {"pre_a": "#49c08a", "pre_b": "#2f9f94", "pre_c": "#8f7ae0", "terre": "#d9b28a", "sable": "#b9c7a0", "roche_a": "#5d4a96", "roche_b": "#8a66b8", "roche_c": "#3a2c70", "vase": "#4a5f8c", "vase_h": -0.55}, "eau": ["#37cfc0", "#17609a"]},
	"ventre": {"amb": "#5f6fd0", "amb_e": 0.62, "brume": "#123a5c", "brume_de": 20.0, "brume_a": 70.0, "brume_d": 0.9, "soleil": "#b8dcff", "soleil_e": 0.60, "soleil_r": Vector3(-46, 30, 0), "page": "#efe8f2", "ciel": {"nuit": 1.0},
		"sol": {"pre_a": "#3fa79a", "pre_b": "#3a7fb0", "pre_c": "#a06ad0", "terre": "#a9c8c0", "sable": "#8fc7bc", "roche_a": "#2f5a8c", "roche_b": "#4688ac", "roche_c": "#23305e", "vase": "#54619c", "vase_h": -0.55}, "eau": ["#36c6c8", "#1c4a98"]},
}
static func regler(mat: ShaderMaterial, r: Dictionary) -> void:
	for k in r: mat.set_shader_parameter(k, Color(r[k]) if r[k] is String else r[k])
