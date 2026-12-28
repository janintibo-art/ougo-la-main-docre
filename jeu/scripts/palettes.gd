class_name Palettes
# Couleurs et lumieres de chaque terre. ciel et sol : reglages donnes tels quels aux shaders.
const TOUT := {
	"jour": {"amb": "#b3a2ea", "amb_e": 0.68, "brume": "#ffc7a0", "brume_de": 40.0, "brume_a": 190.0, "brume_d": 0.55, "soleil": "#fff0cc", "soleil_e": 0.86, "soleil_r": Vector3(-46, -38, 0), "page": "#efe8f2", "ciel": {}, "sol": {}, "eau": []},
	"grotte": {"amb": "#7a62c8", "amb_e": 0.55, "brume": "#2a1548", "brume_de": 22.0, "brume_a": 70.0, "brume_d": 0.9, "soleil": "#c9b8ff", "soleil_e": 0.62, "soleil_r": Vector3(-46, 30, 0), "page": "#efe8f2", "ciel": {"nuit": 1.0},
		"sol": {"pre_a": "#8a6fd8", "pre_b": "#6a58c0", "pre_c": "#3fa3a8", "terre": "#c79ae0", "sable": "#d8b4ee", "roche_a": "#5a3f8c", "roche_b": "#7b58b0", "roche_c": "#35215e"}, "eau": ["#4a6fe0", "#2a2a86"]},
	"marais": {"amb": "#7f8be8", "amb_e": 0.74, "brume": "#4fb9bd", "brume_de": 18.0, "brume_a": 120.0, "brume_d": 0.72, "soleil": "#d6ecff", "soleil_e": 0.66, "soleil_r": Vector3(-44, -38, 0), "page": "#9fb6cf",
		"ciel": {"bas": "#6fe0cf", "milieu": "#3f8fc4", "haut": "#2b2f7e", "astre": "#fff6d0", "astre_b": "#ffd58a", "rayons": "#bff5ee", "nuage": "#a9e8e4", "etoiles": 1.0},
		"sol": {"pre_a": "#49c08a", "pre_b": "#2f9f94", "pre_c": "#8f7ae0", "terre": "#d9b28a", "sable": "#b9c7a0", "roche_a": "#5d4a96", "roche_b": "#8a66b8", "roche_c": "#3a2c70", "vase": "#4a5f8c", "vase_h": -0.55}, "eau": ["#37cfc0", "#17609a"]},
	"foret": {"amb": "#a2b4ea", "amb_e": 0.74, "brume": "#dff0b0", "brume_de": 34.0, "brume_a": 165.0, "brume_d": 0.62, "soleil": "#fff3c4", "soleil_e": 0.90, "soleil_r": Vector3(-50, -38, 0), "page": "#eef0dc",
		"ciel": {"bas": "#fff2ac", "milieu": "#a4e2c0", "haut": "#4aa7c4", "astre": "#fffbe0", "astre_b": "#ffc24a", "rayons": "#ff8a4a", "nuage": "#fffce4"},
		"sol": {"pre_a": "#93d95c", "pre_b": "#56c27c", "pre_c": "#ffd766", "terre": "#f2b780", "sable": "#e8d49a", "roche_a": "#b5563f", "roche_b": "#e6915c", "roche_c": "#6d2c40"}, "eau": ["#5fe6c0", "#1d7f92"]},
	"arbre": {"amb": "#a892c4", "amb_e": 0.70, "brume": "#4a1a34", "brume_de": 24.0, "brume_a": 80.0, "brume_d": 0.85, "soleil": "#ffe8c4", "soleil_e": 0.66, "soleil_r": Vector3(-58, 30, 0), "page": "#efe8f2", "ciel": {"nuit": 1.0},
		"sol": {"pre_a": "#9dbb62", "pre_b": "#5f9f78", "pre_c": "#e0b060", "terre": "#ecc896", "sable": "#d99a78", "roche_a": "#744457", "roche_b": "#b87a5c", "roche_c": "#3c1c38"}, "eau": ["#ff8a5a", "#a02a3c"]},
	"toundra": {"amb": "#8f9cf0", "amb_e": 0.78, "brume": "#ffc9d4", "brume_de": 45.0, "brume_a": 200.0, "brume_d": 0.55, "soleil": "#ffe6c8", "soleil_e": 0.84, "soleil_r": Vector3(-38, -38, 0), "page": "#e6e4f4", "neige": 130, "aurore": true,
		"ciel": {"bas": "#ffc2a8", "milieu": "#b58fe0", "haut": "#2c3a9c", "astre": "#fff4d0", "astre_b": "#ff9a6a", "rayons": "#ff7a5a", "nuage": "#ffd9e4", "etoiles": 0.9},
		"sol": {"pre_a": "#d3e2ff", "pre_b": "#b3c9fb", "pre_c": "#e8d6ff", "terre": "#c4a4dc", "sable": "#a9b8ee", "roche_a": "#5f55a8", "roche_b": "#8d82d0", "roche_c": "#3b3280"}, "eau": ["#3f9fe8", "#23449e"]},
	"glacier": {"amb": "#7f9af0", "amb_e": 0.70, "brume": "#1d3a8a", "brume_de": 24.0, "brume_a": 85.0, "brume_d": 0.85, "soleil": "#d8ecff", "soleil_e": 0.72, "soleil_r": Vector3(-56, 30, 0), "page": "#efe8f2", "neige": 50, "ciel": {"nuit": 1.0},
		"sol": {"pre_a": "#bcd4ff", "pre_b": "#94b4f4", "pre_c": "#d0bcff", "terre": "#b79ad8", "sable": "#93a8ea", "roche_a": "#3f6fd0", "roche_b": "#6fb4f0", "roche_c": "#27409c"}, "eau": ["#2f8fe0", "#1a3488"]},
	"volcan": {"amb": "#c79ae0", "amb_e": 0.74, "brume": "#ffb59a", "brume_de": 45.0, "brume_a": 190.0, "brume_d": 0.55, "soleil": "#ffe9c4", "soleil_e": 0.86, "soleil_r": Vector3(-44, -38, 0), "page": "#f2e4e6",
		"ciel": {"bas": "#ffd49a", "milieu": "#ff9aa2", "haut": "#7a5fc0", "astre": "#fff3cf", "astre_b": "#ffb347", "rayons": "#ffc27a", "nuage": "#ffe6d6"},
		"sol": {"pre_a": "#f0a08c", "pre_b": "#d987a4", "pre_c": "#ffd07a", "terre": "#f5cfa6", "sable": "#c9a0b4", "roche_a": "#5d4a72", "roche_b": "#8a6a94", "roche_c": "#382848"}, "eau": ["#ffb05a", "#ff5f7e"], "trait": ["#ffe9a0", "#7a3b5c"]},
	"panier": {"amb": "#a878b8", "amb_e": 0.70, "brume": "#4a1c40", "brume_de": 24.0, "brume_a": 85.0, "brume_d": 0.85, "soleil": "#ffdcc0", "soleil_e": 0.70, "soleil_r": Vector3(-56, 30, 0), "page": "#efe8f2", "ciel": {"nuit": 1.0},
		"sol": {"pre_a": "#c98a7a", "pre_b": "#a86a90", "pre_c": "#e0a860", "terre": "#e8c0a0", "sable": "#b88aa0", "roche_a": "#5f3f68", "roche_b": "#94617f", "roche_c": "#331a3a"}, "eau": ["#ffa65a", "#ff5578"], "trait": ["#ffe9a0", "#6a2c50"]},
	"desert": {"amb": "#a9a0ee", "amb_e": 0.76, "brume": "#ffd9a8", "brume_de": 45.0, "brume_a": 200.0, "brume_d": 0.52, "soleil": "#fff0c8", "soleil_e": 0.88, "soleil_r": Vector3(-52, -38, 0), "page": "#f6ecdf",
		"ciel": {"bas": "#ffe3a6", "milieu": "#8fdcd8", "haut": "#3f86c9", "astre": "#fffdf0", "astre_b": "#ffe08a", "rayons": "#ffd58a", "nuage": "#fff4de"},
		"sol": {"pre_a": "#ffcf6b", "pre_b": "#fbb35c", "pre_c": "#ffe093", "terre": "#ffe6b8", "sable": "#ffd98a", "roche_a": "#c9604c", "roche_b": "#ec8f5c", "roche_c": "#8a3f56"}, "eau": ["#3fd0c8", "#1f86b8"]},
	"crane": {"amb": "#a878b0", "amb_e": 0.70, "brume": "#3f1f45", "brume_de": 24.0, "brume_a": 85.0, "brume_d": 0.85, "soleil": "#ffe2bc", "soleil_e": 0.70, "soleil_r": Vector3(-56, 30, 0), "page": "#efe8f2", "ciel": {"nuit": 1.0},
		"sol": {"pre_a": "#d9a070", "pre_b": "#b8788a", "pre_c": "#f0c078", "terre": "#f0d2a8", "sable": "#d8a880", "roche_a": "#7a4a68", "roche_b": "#b07a7e", "roche_c": "#3f2040"}, "eau": ["#3fd0c8", "#1f86b8"]},
	"ventre": {"amb": "#5f6fd0", "amb_e": 0.62, "brume": "#123a5c", "brume_de": 20.0, "brume_a": 70.0, "brume_d": 0.9, "soleil": "#b8dcff", "soleil_e": 0.60, "soleil_r": Vector3(-46, 30, 0), "page": "#efe8f2", "ciel": {"nuit": 1.0},
		"sol": {"pre_a": "#3fa79a", "pre_b": "#3a7fb0", "pre_c": "#a06ad0", "terre": "#a9c8c0", "sable": "#8fc7bc", "roche_a": "#2f5a8c", "roche_b": "#4688ac", "roche_c": "#23305e", "vase": "#54619c", "vase_h": -0.55}, "eau": ["#36c6c8", "#1c4a98"]},
}
static func regler(mat: ShaderMaterial, r: Dictionary) -> void:
	for k in r: mat.set_shader_parameter(k, Color(r[k]) if r[k] is String else r[k])
