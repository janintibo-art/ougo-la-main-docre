shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, shadows_disabled, skip_vertex_transform;   // opaque : dessine apres le decor, mais avant l'eau et les panneaux
// casque seul : le meme ciel peint sur un dome, sinon Godot recalcule ses reflets a chaque image
#include "res://shaders/ciel.gdshaderinc"
varying vec3 vers_monde;
void vertex() { vers_monde = VERTEX; VERTEX = mat3(VIEW_MATRIX) * VERTEX; }
void fragment() { ALBEDO = ciel(normalize(vers_monde)); }
