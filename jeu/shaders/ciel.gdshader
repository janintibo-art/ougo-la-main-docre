shader_type sky;
#include "res://shaders/ciel.gdshaderinc"
void sky() { COLOR = ciel(EYEDIR); }
